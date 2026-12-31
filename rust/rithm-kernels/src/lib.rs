//! Std-only cdylib kernel for the RITHM P23 receipt-admissibility court.
//!
//! `rithm_p23_asof` mirrors the pure-Python `asof(source, receipts, t)` in
//! `tools/traffic_sources/p23_receipt_latency_court.py`: the Python bridge packs
//! the frozen dataclass fields into `ObsRow`/`RecRow` arrays, computes each
//! `Observation.digest` through `rithm_p23_digest`, caches that snapshot for a
//! given (source, receipts) pair and calls the kernel once per decision time.
//! Setting `RITHM_KERNELS=0` keeps the original Python path.

pub mod mt19937;
pub mod sha256;
pub mod ssm;
pub mod t50;
pub mod t51;

use std::collections::HashMap;
use std::fmt::Write as _;
use std::slice;

/// One `p23_receipt_latency_court.Observation` packed by the Python bridge.
#[repr(C)]
pub struct ObsRow {
    pub oid: *const u8,
    pub oid_len: i64,
    pub link: *const u8,
    pub link_len: i64,
    pub direction: *const u8,
    pub direction_len: i64,
    pub end_us: i64,
    pub version: i64,
    pub count: i64,
    pub digest: *const u8,
    pub digest_len: i64,
}

/// One `p23_receipt_latency_court.Receipt` packed by the Python bridge.
#[repr(C)]
pub struct RecRow {
    pub oid: *const u8,
    pub oid_len: i64,
    pub version: i64,
    pub received_us: i64,
    pub digest: *const u8,
    pub digest_len: i64,
    pub attested: u8,
    pub origin: u8,
    pub cache_origin: u8,
}

unsafe fn bytes<'a>(ptr: *const u8, len: i64) -> &'a [u8] {
    if ptr.is_null() || len <= 0 {
        &[]
    } else {
        slice::from_raw_parts(ptr, len as usize)
    }
}

unsafe fn rows<'a, T>(ptr: *const T, len: i64) -> &'a [T] {
    if ptr.is_null() || len <= 0 {
        &[]
    } else {
        slice::from_raw_parts(ptr, len as usize)
    }
}

fn civil_from_days(days: i64) -> (i64, u32, u32) {
    let z = days + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z.rem_euclid(146_097);
    let yoe = (doe - doe / 1_460 + doe / 36_524 - doe / 146_096) / 365;
    let y = yoe + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    (y + i64::from(m <= 2), m as u32, d as u32)
}

/// `datetime.isoformat()` of the UTC instant `us` (microseconds since 1970).
fn isoformat_utc(us: i64) -> String {
    let days = us.div_euclid(86_400_000_000);
    let rem = us.rem_euclid(86_400_000_000);
    let micros = rem % 1_000_000;
    let secs = rem / 1_000_000;
    let (year, month, day) = civil_from_days(days);
    let mut s = String::with_capacity(32);
    write!(
        s,
        "{:04}-{:02}-{:02}T{:02}:{:02}:{:02}",
        year,
        month,
        day,
        secs / 3600,
        (secs % 3600) / 60,
        secs % 60
    )
    .unwrap();
    if micros != 0 {
        write!(s, ".{:06}", micros).unwrap();
    }
    s.push_str("+00:00");
    s
}

/// Python `repr()` of an ASCII `str`; returns false for non-ASCII input.
fn push_str_repr(out: &mut Vec<u8>, s: &[u8]) -> bool {
    let has_single = s.contains(&b'\'');
    let has_double = s.contains(&b'"');
    let quote = if has_single && !has_double { b'"' } else { b'\'' };
    out.push(quote);
    for &c in s {
        if c == quote {
            out.push(b'\\');
            out.push(quote);
        } else if c == b'\\' {
            out.extend_from_slice(b"\\\\");
        } else if c == b'\t' {
            out.extend_from_slice(b"\\t");
        } else if c == b'\n' {
            out.extend_from_slice(b"\\n");
        } else if c == b'\r' {
            out.extend_from_slice(b"\\r");
        } else if (0x20..=0x7e).contains(&c) {
            out.push(c);
        } else if c < 0x20 || c == 0x7f {
            const HEX: &[u8; 16] = b"0123456789abcdef";
            out.extend_from_slice(b"\\x");
            out.push(HEX[(c >> 4) as usize]);
            out.push(HEX[(c & 15) as usize]);
        } else {
            return false;
        }
    }
    out.push(quote);
    true
}

/// Exact `hashlib.sha256(repr((oid, link, direction, utc(end).isoformat(), version, count)).encode()).hexdigest()`.
/// Returns `None` for non-ASCII strings, which the Python bridge routes to the Python fallback.
pub fn observation_digest(
    oid: &[u8],
    link: &[u8],
    direction: &[u8],
    end_us: i64,
    version: i64,
    count: i64,
) -> Option<String> {
    let mut msg = Vec::with_capacity(96);
    msg.push(b'(');
    if !push_str_repr(&mut msg, oid) {
        return None;
    }
    msg.extend_from_slice(b", ");
    if !push_str_repr(&mut msg, link) {
        return None;
    }
    msg.extend_from_slice(b", ");
    if !push_str_repr(&mut msg, direction) {
        return None;
    }
    msg.extend_from_slice(b", ");
    let iso = isoformat_utc(end_us);
    if !push_str_repr(&mut msg, iso.as_bytes()) {
        return None;
    }
    msg.extend_from_slice(b", ");
    msg.extend_from_slice(version.to_string().as_bytes());
    msg.extend_from_slice(b", ");
    msg.extend_from_slice(count.to_string().as_bytes());
    msg.push(b')');
    Some(sha256::hex(&msg))
}

#[no_mangle]
pub extern "C" fn rithm_abi_version() -> i32 {
    1
}

#[no_mangle]
pub extern "C" fn rithm_obs_row_size() -> usize {
    std::mem::size_of::<ObsRow>()
}

#[no_mangle]
pub extern "C" fn rithm_rec_row_size() -> usize {
    std::mem::size_of::<RecRow>()
}

/// Writes the 64-byte lowercase hex digest of one observation to `out`.
/// Returns 0 on success, -3 for non-ASCII fields or a null output pointer.
///
/// # Safety
/// `oid`, `link`, `direction` must point to `*_len` readable bytes and `out`
/// must point to 64 writable bytes unless it is null.
#[no_mangle]
pub unsafe extern "C" fn rithm_p23_digest(
    oid: *const u8,
    oid_len: i64,
    link: *const u8,
    link_len: i64,
    direction: *const u8,
    direction_len: i64,
    end_us: i64,
    version: i64,
    count: i64,
    out: *mut u8,
) -> i32 {
    if out.is_null() {
        return -3;
    }
    let oid = unsafe { bytes(oid, oid_len) };
    let link = unsafe { bytes(link, link_len) };
    let direction = unsafe { bytes(direction, direction_len) };
    match observation_digest(oid, link, direction, end_us, version, count) {
        Some(hex) => {
            unsafe { slice::from_raw_parts_mut(out, 64) }.copy_from_slice(hex.as_bytes());
            0
        }
        None => -3,
    }
}

/// Kernel equivalent of `asof(source, receipts, t)`.
///
/// Writes the selected observation indices, in the dict insertion order of the
/// Python `asof`, to `out_idx` (capacity `n_rec`) and returns the count.
/// Error codes reproduce the Python ValueError cases:
///   -1 duplicate source version;
///   -2 missing, corrupted, prematurely received source;
///   -3 null output pointer.
///
/// # Safety
/// `obs` must point to `n_obs` valid `ObsRow`s and `rec` to `n_rec` valid
/// `RecRow`s whose string/digest pointers stay readable for the call; `out_idx`
/// must point to at least `n_rec` writable `i32`s unless it is null.
#[no_mangle]
pub unsafe extern "C" fn rithm_p23_asof(
    obs: *const ObsRow,
    n_obs: i64,
    rec: *const RecRow,
    n_rec: i64,
    decision_us: i64,
    out_idx: *mut i32,
) -> i32 {
    let obs_rows: &[ObsRow] = unsafe { rows(obs, n_obs) };
    let rec_rows: &[RecRow] = unsafe { rows(rec, n_rec) };
    let mut byid: HashMap<(&[u8], i64), usize> = HashMap::with_capacity(obs_rows.len());
    for (i, o) in obs_rows.iter().enumerate() {
        let oid = unsafe { bytes(o.oid, o.oid_len) };
        if byid.insert((oid, o.version), i).is_some() {
            return -1;
        }
    }
    type VisibleKey<'a> = (&'a [u8], &'a [u8], i64);
    type VisibleVal = (usize, i64, i64);
    let mut visible: HashMap<VisibleKey<'_>, VisibleVal> = HashMap::with_capacity(rec_rows.len());
    let mut order: Vec<VisibleKey<'_>> = Vec::with_capacity(rec_rows.len());
    for r in rec_rows.iter() {
        let oid = unsafe { bytes(r.oid, r.oid_len) };
        let Some(&idx) = byid.get(&(oid, r.version)) else {
            return -2;
        };
        let o = &obs_rows[idx];
        let od = unsafe { bytes(o.digest, o.digest_len) };
        let rd = unsafe { bytes(r.digest, r.digest_len) };
        if od != rd || r.received_us < o.end_us {
            return -2;
        }
        if !(r.attested != 0 && r.origin != 0 && r.cache_origin != 0 && r.received_us <= decision_us)
        {
            continue;
        }
        let link = unsafe { bytes(o.link, o.link_len) };
        let dir = unsafe { bytes(o.direction, o.direction_len) };
        let key = (link, dir, o.end_us);
        match visible.get(&key).copied() {
            None => {
                visible.insert(key, (idx, o.version, r.received_us));
                order.push(key);
            }
            Some((_, pv, pr)) => {
                if (o.version, r.received_us) > (pv, pr) {
                    visible.insert(key, (idx, o.version, r.received_us));
                }
            }
        }
    }
    if order.is_empty() {
        return 0;
    }
    if out_idx.is_null() {
        return -3;
    }
    let out = unsafe { slice::from_raw_parts_mut(out_idx, order.len()) };
    for (i, key) in order.iter().enumerate() {
        out[i] = visible[key].0 as i32;
    }
    order.len() as i32
}
