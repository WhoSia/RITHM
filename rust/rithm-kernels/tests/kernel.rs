//! Parity tests for the rithm-kernels cdylib: digest strings and asof selection
//! match the Python reference values computed with hashlib / p23_receipt_latency_court.

use rithm_kernels::{
    observation_digest, rithm_abi_version, rithm_obs_row_size, rithm_p23_asof, rithm_p23_digest,
    rithm_rec_row_size, ObsRow, RecRow,
};

fn us(y: i64, mo: u32, d: u32, h: i64, mi: i64, s: i64, micro: i64) -> i64 {
    // Days from civil (Hinnant) to keep the fixture independent of Python.
    let y2 = if mo <= 2 { y - 1 } else { y };
    let era = y2.div_euclid(400);
    let yoe = y2 - era * 400;
    let mp = if mo > 2 { mo - 3 } else { mo + 9 } as i64;
    let doy = (153 * mp + 2) / 5 + d as i64 - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    let days = era * 146_097 + doe - 719_468;
    ((days * 24 + h) * 3600 + mi * 60 + s) * 1_000_000 + micro
}

fn digest(oid: &[u8], link: &[u8], dir: &[u8], end_us: i64, version: i64, count: i64) -> Vec<u8> {
    let mut out = [0u8; 64];
    let rc = unsafe {
        rithm_p23_digest(
        oid.as_ptr(),
        oid.len() as i64,
        link.as_ptr(),
        link.len() as i64,
        dir.as_ptr(),
        dir.len() as i64,
        end_us,
        version,
        count,
        out.as_mut_ptr(),
        )
    };
    assert_eq!(rc, 0);
    out.to_vec()
}

#[test]
fn abi_version_and_row_sizes() {
    assert_eq!(rithm_abi_version(), 1);
    assert_eq!(rithm_obs_row_size(), std::mem::size_of::<ObsRow>());
    assert_eq!(rithm_rec_row_size(), std::mem::size_of::<RecRow>());
}

#[test]
fn digest_matches_python_reference_vectors() {
    // Expected hex strings were produced by Python:
    // hashlib.sha256(repr((oid, link, dir, utc(end).isoformat(), version, count)).encode()).hexdigest()
    let cases: [(&str, &str, &str, i64, i64, i64, &str); 5] = [
        (
            "A-0-0",
            "A",
            "inbound",
            us(2025, 10, 1, 0, 5, 0, 0),
            1,
            10,
            "f09042ba3226c78254c0e9ccde93517c7ea91726a5471fd0dddfc2a44f63270f",
        ),
        (
            "A-0-1",
            "A",
            "inbound",
            us(2025, 10, 1, 0, 10, 0, 123_000),
            2,
            0,
            "f0830c15ad9bedb8b22a8c8dd2fa510c72a2a17de03dd5ce1bc2df069fcb5828",
        ),
        (
            "q'uote",
            "li\"nk",
            "dir\\slash",
            us(2025, 10, 1, 0, 5, 0, 0),
            7,
            123_456_789,
            "6fe2bb5b1317662ca7c829dbc6e4c369b6f079898f94c6f35cb43981e796b40a",
        ),
        (
            "both'\"",
            "tab\there",
            "nl\ncr\r\u{1}\u{7f}",
            us(1960, 2, 29, 23, 59, 59, 999_999),
            3,
            4,
            "a1b04d5b262cef165e2c783302f93e6850871b138f9712bb618711f798f470be",
        ),
        (
            "\0nul",
            "a",
            "b",
            us(2025, 1, 1, 0, 0, 0, 0),
            1,
            1,
            "bcbe060ac488953027ea7e909284c17062174de29a4ece4340ee15b06bd9a901",
        ),
    ];
    for (oid, link, dir, end, version, count, want) in cases {
        let got = observation_digest(oid.as_bytes(), link.as_bytes(), dir.as_bytes(), end, version, count)
            .expect("ASCII digest");
        assert_eq!(got, want, "digest mismatch for {oid:?}");
    }
}

#[test]
fn non_ascii_digest_is_unsupported() {
    assert!(observation_digest("에".as_bytes(), b"A", b"inbound", 0, 1, 1).is_none());
}

struct Fixture {
    oid: Vec<Vec<u8>>,
    link: Vec<Vec<u8>>,
    dir: Vec<Vec<u8>>,
    dig: Vec<Vec<u8>>,
    obs: Vec<ObsRow>,
    roid: Vec<Vec<u8>>,
    rdig: Vec<Vec<u8>>,
    rec: Vec<RecRow>,
}

impl Fixture {
    fn new(observations: &[(&str, &str, &str, i64, i64, i64)]) -> Self {
        let mut f = Fixture {
            oid: vec![],
            link: vec![],
            dir: vec![],
            dig: vec![],
            obs: vec![],
            roid: vec![],
            rdig: vec![],
            rec: vec![],
        };
        for &(oid, link, dir, end_us, version, count) in observations {
            let d = digest(oid.as_bytes(), link.as_bytes(), dir.as_bytes(), end_us, version, count);
            f.oid.push(oid.as_bytes().to_vec());
            f.link.push(link.as_bytes().to_vec());
            f.dir.push(dir.as_bytes().to_vec());
            f.dig.push(d);
            let i = f.oid.len() - 1;
            let o = ObsRow {
                oid: f.oid[i].as_ptr(),
                oid_len: f.oid[i].len() as i64,
                link: f.link[i].as_ptr(),
                link_len: f.link[i].len() as i64,
                direction: f.dir[i].as_ptr(),
                direction_len: f.dir[i].len() as i64,
                end_us,
                version,
                count,
                digest: f.dig[i].as_ptr(),
                digest_len: 64,
            };
            f.obs.push(o);
        }
        f
    }

    fn receipt(&mut self, obs_idx: usize, received_us: i64, attested: u8, origin: u8, cache_origin: u8) {
        let oid = self.oid[obs_idx].clone();
        let d = self.dig[obs_idx].clone();
        let version = self.obs[obs_idx].version;
        self.roid.push(oid);
        self.rdig.push(d);
        let i = self.roid.len() - 1;
        let r = RecRow {
            oid: self.roid[i].as_ptr(),
            oid_len: self.roid[i].len() as i64,
            version,
            received_us,
            digest: self.rdig[i].as_ptr(),
            digest_len: 64,
            attested,
            origin,
            cache_origin,
        };
        self.rec.push(r);
    }

    fn asof(&self, decision_us: i64) -> Result<Vec<i32>, i32> {
        let mut out = vec![-99i32; self.rec.len().max(1)];
        let rc = unsafe {
            rithm_p23_asof(
                self.obs.as_ptr(),
                self.obs.len() as i64,
                self.rec.as_ptr(),
                self.rec.len() as i64,
                decision_us,
                out.as_mut_ptr(),
            )
        };
        if rc < 0 {
            Err(rc)
        } else {
            out.truncate(rc as usize);
            Ok(out)
        }
    }
}

#[test]
fn asof_selects_latest_version_and_hides_non_origin() {
    let t0 = us(2025, 10, 1, 0, 5, 0, 0);
    let t1 = us(2025, 10, 1, 0, 10, 0, 0);
    // (oid, link, direction, end_us, version, count)
    let mut f = Fixture::new(&[
        ("a1", "A", "inbound", t0, 1, 5),
        ("a1", "A", "inbound", t0, 2, 7),
        ("b1", "A", "inbound", t1, 1, 9),
        ("c1", "B", "inbound", t1, 1, 3),
    ]);
    f.receipt(0, t0 + 60_000_000, 1, 1, 1);
    f.receipt(1, t0 + 120_000_000, 1, 1, 1);
    f.receipt(2, t1 + 60_000_000, 1, 1, 1);
    f.receipt(3, t1 + 60_000_000, 1, 1, 1);
    // At t0+90s only the 60s receipt (version 1) has arrived.
    assert_eq!(f.asof(t0 + 90_000_000).unwrap(), vec![0]);
    // At t0+400s every receipt is visible; version 2 replaces version 1 in place.
    assert_eq!(f.asof(t0 + 400_000_000).unwrap(), vec![1, 2, 3]);
    // Non-origin cache receipt is validation-only, never visible.
    let mut g = Fixture::new(&[("a1", "A", "inbound", t0, 1, 5)]);
    g.receipt(0, t0 + 60_000_000, 1, 1, 0);
    assert_eq!(g.asof(t0 + 60_000_000).unwrap(), Vec::<i32>::new());
    // Unattested or non-origin receipt likewise hidden.
    let mut h = Fixture::new(&[("a1", "A", "inbound", t0, 1, 5)]);
    h.receipt(0, t0 + 60_000_000, 0, 1, 1);
    assert_eq!(h.asof(t0 + 60_000_000).unwrap(), Vec::<i32>::new());
}

#[test]
fn asof_error_codes_match_python_value_errors() {
    let t0 = us(2025, 10, 1, 0, 5, 0, 0);
    // Duplicate (oid, version) in source -> -1.
    let mut f = Fixture::new(&[
        ("a1", "A", "inbound", t0, 1, 5),
        ("a1", "A", "inbound", t0, 1, 5),
    ]);
    f.receipt(0, t0 + 60_000_000, 1, 1, 1);
    assert_eq!(f.asof(t0 + 60_000_000), Err(-1));

    // Receipt for a missing source version -> -2.
    let mut g = Fixture::new(&[("a1", "A", "inbound", t0, 1, 5)]);
    g.rec = vec![RecRow {
        oid: b"zz".as_ptr(),
        oid_len: 2,
        version: 1,
        received_us: t0 + 60_000_000,
        digest: g.dig[0].as_ptr(),
        digest_len: 64,
        attested: 1,
        origin: 1,
        cache_origin: 1,
    }];
    assert_eq!(g.asof(t0 + 60_000_000), Err(-2));

    // Corrupted digest -> -2.
    let mut c = Fixture::new(&[("a1", "A", "inbound", t0, 1, 5)]);
    c.receipt(0, t0 + 60_000_000, 1, 1, 1);
    c.rdig[0][0] = b'z';
    assert_eq!(c.asof(t0 + 60_000_000), Err(-2));

    // Premature receipt (received before observation end) -> -2.
    let mut p = Fixture::new(&[("a1", "A", "inbound", t0, 1, 5)]);
    p.receipt(0, t0 - 1, 1, 1, 1);
    assert_eq!(p.asof(t0), Err(-2));
}

#[test]
fn asof_empty_inputs() {
    let rc = unsafe {
        rithm_p23_asof(std::ptr::null(), 0, std::ptr::null(), 0, 0, std::ptr::null_mut())
    };
    assert_eq!(rc, 0);
}
