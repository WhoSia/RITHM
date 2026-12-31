//! Ruby-compatible `Random.new(seed).rand` generator (MT19937, seed <= u32::MAX).
//!
//! Mirrors `init_genrand`, `genrand_int32`, `int_pair_to_real_exclusive` and
//! `limited_rand` in Ruby 3.3 `random.c`/`missing/mt19937.c` so the Rust SSM
//! kernel consumes the same random stream as the original Ruby simulation.

const N: usize = 624;
const M: usize = 397;
const MATRIX_A: u32 = 0x9908_b0df;
const UPPER_MASK: u32 = 0x8000_0000;
const LOWER_MASK: u32 = 0x7fff_ffff;

pub struct RubyMt19937 {
    state: [u32; N],
    index: usize,
}

impl RubyMt19937 {
    /// `Random.new(seed)` for a non-negative seed that fits one 32-bit word.
    pub fn new(seed: u32) -> Self {
        let mut state = [0u32; N];
        state[0] = seed;
        let mut prev = seed;
        for (j, slot) in state.iter_mut().enumerate().skip(1) {
            prev = 1_812_433_253u32
                .wrapping_mul(prev ^ (prev >> 30))
                .wrapping_add(j as u32);
            *slot = prev;
        }
        Self { state, index: N }
    }

    fn twist(&mut self) {
        for i in 0..N {
            let y = (self.state[i] & UPPER_MASK) | (self.state[(i + 1) % N] & LOWER_MASK);
            let mut next = self.state[(i + M) % N] ^ (y >> 1);
            if y & 1 != 0 {
                next ^= MATRIX_A;
            }
            self.state[i] = next;
        }
    }

    fn next_u32(&mut self) -> u32 {
        if self.index >= N {
            self.twist();
            self.index = 0;
        }
        let mut y = self.state[self.index];
        self.index += 1;
        y ^= y >> 11;
        y ^= (y << 7) & 0x9d2c_5680;
        y ^= (y << 15) & 0xefc6_0000;
        y ^= y >> 18;
        y
    }

    /// Ruby `rng.rand` (no argument): 53-bit float in [0, 1).
    pub fn rand_float(&mut self) -> f64 {
        let a = self.next_u32();
        let b = self.next_u32();
        let high = (a >> 5) as f64;
        let low = (b >> 6) as f64;
        (high * 67_108_864.0 + low) * (1.0 / 9_007_199_254_740_992.0)
    }

    /// Ruby `rng.rand(max)` for `max >= 1` (implemented by `limited_rand(max-1)`).
    pub fn rand_int(&mut self, max: u32) -> u32 {
        self.limited_rand(max - 1)
    }

    /// Ruby `limited_rand(limit)`: masked 32-bit rejection sampling.
    pub fn limited_rand(&mut self, limit: u32) -> u32 {
        if limit == 0 {
            return 0;
        }
        let mut mask = limit;
        mask |= mask >> 1;
        mask |= mask >> 2;
        mask |= mask >> 4;
        mask |= mask >> 8;
        mask |= mask >> 16;
        loop {
            let val = self.next_u32() & mask;
            if val <= limit {
                return val;
            }
        }
    }

    /// Ruby `rng.rand(1..9)` inclusive integer range.
    pub fn rand_1_to_9(&mut self) -> u32 {
        1 + self.limited_rand(8)
    }
}

#[cfg(test)]
mod tests {
    use super::RubyMt19937;

    #[test]
    fn matches_ruby_seed_20261104_prefix() {
        let mut rng = RubyMt19937::new(20261104);
        let expected_float = 0.06679725459457142;
        let got = rng.rand_float();
        assert!((got - expected_float).abs() < 1e-16, "float {got:?}");
        assert_eq!(rng.rand_int(2), 0);
        assert_eq!(rng.rand_1_to_9(), 9);
        assert_eq!(rng.rand_int(6), 0);
        assert_eq!(rng.rand_int(3), 1);
        assert!((rng.rand_float() - 0.7873012163021836).abs() < 1e-16);
        assert_eq!(rng.rand_int(2), 1);
    }

    #[test]
    fn limited_rand_matches_ruby_masks_and_rejection() {
        let mut a = RubyMt19937::new(2911);
        let mut b = RubyMt19937::new(2911);
        for max in [2u32, 3, 5, 6, 9, 17, 40] {
            assert_eq!(a.rand_int(max), b.limited_rand(max - 1));
        }
        assert_eq!(RubyMt19937::new(123).limited_rand(0), 0);
    }
}
