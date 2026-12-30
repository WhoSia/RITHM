"""ctypes bridge to the std-only rithm-kernels cdylib (P23 receipt court).

The kernel is an exact native equivalent of
``p23_receipt_latency_court.asof`` for well-formed ASCII inputs: it rebuilds
each Observation.digest (SHA-256 of the Python repr tuple), validates every
Receipt and returns the visible source indices in the Python dict order.

Environment:
  RITHM_KERNELS=0           disable the kernel (original pure-Python path);
  RITHM_KERNELS_LIB=<path>  explicit path to librithm_kernels.so/.dylib/.dll.

Any input the kernel cannot reproduce exactly (non-ASCII strings, naive
datetimes, non-int versions, missing attributes, no built library) returns
None so the caller falls back to the original Python implementation.
"""
import ctypes
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

_EPOCH = datetime(1970, 1, 1, tzinfo=timezone.utc)
_LIMIT = (1 << 63) - 1
_ABI_VERSION = 1


class _ObsRow(ctypes.Structure):
    _fields_ = [
        ("oid", ctypes.c_char_p), ("oid_len", ctypes.c_int64),
        ("link", ctypes.c_char_p), ("link_len", ctypes.c_int64),
        ("direction", ctypes.c_char_p), ("direction_len", ctypes.c_int64),
        ("end_us", ctypes.c_int64), ("version", ctypes.c_int64),
        ("count", ctypes.c_int64),
        ("digest", ctypes.c_char_p), ("digest_len", ctypes.c_int64),
    ]


class _RecRow(ctypes.Structure):
    _fields_ = [
        ("oid", ctypes.c_char_p), ("oid_len", ctypes.c_int64),
        ("version", ctypes.c_int64), ("received_us", ctypes.c_int64),
        ("digest", ctypes.c_char_p), ("digest_len", ctypes.c_int64),
        ("attested", ctypes.c_uint8), ("origin", ctypes.c_uint8),
        ("cache_origin", ctypes.c_uint8),
    ]


class _Snapshot:
    __slots__ = ("source", "receipts", "obs_arr", "rec_arr", "obs_ptr", "rec_ptr",
                 "keys", "out", "refs")


_cache = None
_lib = None
_lib_key = None


def _default_library_path():
    root = Path(__file__).resolve().parents[2] / "rust" / "rithm-kernels" / "target"
    if sys.platform == "win32":
        name = "rithm_kernels.dll"
    elif sys.platform == "darwin":
        name = "librithm_kernels.dylib"
    else:
        name = "librithm_kernels.so"
    for profile in ("release", "debug"):
        candidate = root / profile / name
        if candidate.exists():
            return candidate
    return root / "release" / name


_DEFAULT_LIB_PATH = str(_default_library_path())


def _library_path():
    return os.environ.get("RITHM_KERNELS_LIB") or _DEFAULT_LIB_PATH


def _load():
    global _lib, _lib_key
    if os.environ.get("RITHM_KERNELS", "1") == "0":
        return None
    path = _library_path()
    if _lib_key == path:
        return _lib
    _lib_key = path
    _lib = None
    if not os.path.exists(path):
        return None
    try:
        lib = ctypes.CDLL(path)
        lib.rithm_abi_version.restype = ctypes.c_int32
        lib.rithm_obs_row_size.restype = ctypes.c_size_t
        lib.rithm_rec_row_size.restype = ctypes.c_size_t
        lib.rithm_p23_digest.restype = ctypes.c_int32
        lib.rithm_p23_digest.argtypes = [
            ctypes.c_char_p, ctypes.c_int64, ctypes.c_char_p, ctypes.c_int64,
            ctypes.c_char_p, ctypes.c_int64,
            ctypes.c_int64, ctypes.c_int64, ctypes.c_int64, ctypes.c_char_p,
        ]
        lib.rithm_p23_asof.restype = ctypes.c_int32
        lib.rithm_p23_asof.argtypes = [
            ctypes.POINTER(_ObsRow), ctypes.c_int64,
            ctypes.POINTER(_RecRow), ctypes.c_int64,
            ctypes.c_int64, ctypes.POINTER(ctypes.c_int32),
        ]
        if lib.rithm_abi_version() != _ABI_VERSION:
            return None
        if lib.rithm_obs_row_size() != ctypes.sizeof(_ObsRow):
            return None
        if lib.rithm_rec_row_size() != ctypes.sizeof(_RecRow):
            return None
        _lib = lib
    except (OSError, AttributeError):
        _lib = None
    return _lib


def kernel_available():
    """True when the cdylib is built, enabled and ABI-compatible."""
    return _load() is not None


def reset_cache():
    """Drop the packed snapshot cache (tests and long-lived processes)."""
    global _cache
    _cache = None


def _aware_us(value):
    """Exact UTC microseconds since the epoch, or None for a non-aware datetime."""
    if not isinstance(value, datetime) or value.tzinfo is None or value.utcoffset() is None:
        return None
    delta = value.astimezone(timezone.utc) - _EPOCH
    return (delta.days * 86400 + delta.seconds) * 1_000_000 + delta.microseconds


def _ascii_bytes(value):
    if not isinstance(value, str) or not value.isascii():
        return None
    return value.encode("ascii")


def _bounded_int(value):
    return type(value) is int and -_LIMIT <= value <= _LIMIT


def observation_digest(oid, link, direction, end, version, count):
    """Kernel Observation.digest hex string, or None when not applicable."""
    lib = _load()
    if lib is None:
        return None
    ob, lb, db = _ascii_bytes(oid), _ascii_bytes(link), _ascii_bytes(direction)
    end_us = _aware_us(end)
    if ob is None or lb is None or db is None or end_us is None:
        return None
    if not (_bounded_int(version) and _bounded_int(count)):
        return None
    out = ctypes.create_string_buffer(64)
    rc = lib.rithm_p23_digest(ob, len(ob), lb, len(lb), db, len(db),
                              end_us, version, count, out)
    if rc != 0:
        return None
    return out.raw[:64].decode("ascii")


def _pack(lib, src, rec):
    snap = _Snapshot()
    snap.source = src
    snap.receipts = rec
    snap.refs = refs = []
    snap.keys = keys = []
    snap.obs_arr = obs_arr = (_ObsRow * len(src))()
    for i, s in enumerate(src):
        try:
            oid, link, direction = s.oid, s.link, s.direction
            end, version, count = s.end, s.version, s.count
        except AttributeError:
            return None
        ob, lb, db = _ascii_bytes(oid), _ascii_bytes(link), _ascii_bytes(direction)
        end_us = _aware_us(end)
        if ob is None or lb is None or db is None or end_us is None:
            return None
        if not (_bounded_int(version) and _bounded_int(count)):
            return None
        buf = ctypes.create_string_buffer(64)
        rc = lib.rithm_p23_digest(ob, len(ob), lb, len(lb), db, len(db),
                                  end_us, version, count, buf)
        if rc != 0:
            return None
        digest = bytes(buf.raw[:64])
        refs.extend((ob, lb, db, digest))
        row = obs_arr[i]
        row.oid, row.oid_len = ob, len(ob)
        row.link, row.link_len = lb, len(lb)
        row.direction, row.direction_len = db, len(db)
        row.end_us, row.version, row.count = end_us, version, count
        row.digest, row.digest_len = digest, 64
        keys.append((link, direction, end.astimezone(timezone.utc)))
    snap.obs_ptr = ctypes.cast(obs_arr, ctypes.POINTER(_ObsRow))
    snap.rec_arr = rec_arr = (_RecRow * len(rec))()
    for i, r in enumerate(rec):
        try:
            oid, version, received = r.oid, r.version, r.received
            digest, cache = r.digest, r.cache
            attested, origin = r.attested, r.origin
        except AttributeError:
            return None
        ob = _ascii_bytes(oid)
        dgb = _ascii_bytes(digest)
        received_us = _aware_us(received)
        if ob is None or dgb is None or received_us is None:
            return None
        if not _bounded_int(version) or not isinstance(cache, str):
            return None
        refs.extend((ob, dgb))
        row = rec_arr[i]
        row.oid, row.oid_len = ob, len(ob)
        row.version, row.received_us = version, received_us
        row.digest, row.digest_len = dgb, len(dgb)
        row.attested = 1 if attested else 0
        row.origin = 1 if origin else 0
        row.cache_origin = 1 if cache == "origin" else 0
    snap.rec_ptr = ctypes.cast(rec_arr, ctypes.POINTER(_RecRow))
    snap.out = (ctypes.c_int32 * max(len(rec), 1))()
    return snap


def asof_kernel(source, receipts, t):
    """Kernel asof(source, receipts, t); returns dict or None when inapplicable."""
    lib = _load()
    if lib is None:
        return None
    decision_us = _aware_us(t)
    if decision_us is None:
        return None
    try:
        src = tuple(source)
        rec = tuple(receipts)
    except TypeError:
        return None
    global _cache
    snap = _cache
    if snap is None or snap.source != src or snap.receipts != rec:
        snap = _pack(lib, src, rec)
        if snap is None:
            return None
        _cache = snap
    elif snap.source is not src or snap.receipts is not rec:
        # Value-identical new tuples: keep the packed rows but refresh the
        # identity references so later calls compare with the identity shortcut.
        snap.source, snap.receipts = src, rec
    rc = lib.rithm_p23_asof(
        snap.obs_ptr, len(src), snap.rec_ptr, len(rec), decision_us, snap.out)
    if rc == -1:
        raise ValueError("duplicate source version")
    if rc == -2:
        raise ValueError("missing, corrupted, prematurely received source")
    if rc < 0:
        return None
    keys = snap.keys
    return {keys[i]: src[i] for i in snap.out[:rc]}
