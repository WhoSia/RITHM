# frozen_string_literal: true

# RITHM-2.11 R66-T55 distribution-free variance inputs for the rho_hat
# estimate of a cell: the empirical variance (ddof = 1, T54 s_rho^2), the
# Popoviciu range bound (range/2)^2, the multiplier-bootstrap 95% variance
# quantile (B = 1000, Exp(1) multipliers, fixed seed), the Hoeffding radius
# of a bounded d-sample mean, the shape moments and the positive-part
# James-Stein / empirical-Bayes shrinkage factors toward rho0 = 0:
# c = max(0, 1 - (d - 2) v / S2) and c(x) = max(0, 1 - v / x^2).
module R66T55Shrink
  BOOT_B = 1000
  BOOT_Q = 0.95
  BOOT_SEED = 20_261_255
  DELTA = 0.05

  module_function

  def mean(xs)
    xs.sum / xs.length
  end

  def sd(xs)
    m = mean(xs)
    Math.sqrt(xs.sum { |x| (x - m)**2 } / (xs.length - 1))
  end

  # Skewness and excess kurtosis with the population denominator.
  def shape(xs)
    m = mean(xs)
    s = Math.sqrt(xs.sum { |x| (x - m)**2 } / xs.length)
    sk = xs.sum { |x| ((x - m) / s)**3 } / xs.length
    ku = xs.sum { |x| ((x - m) / s)**4 } / xs.length - 3.0
    [sk, ku]
  end

  # Popoviciu: a variable supported on [min, max] has variance <= (max - min)^2/4.
  def range_variance(min, max)
    ((max - min) / 2.0)**2
  end

  # Hoeffding radius of a d-sample mean of a range-r variable at level delta.
  def hoeffding_radius(r, d, delta = DELTA)
    r * Math.sqrt(Math.log(2.0 / delta) / (2.0 * d))
  end

  # 95% quantile of the multiplier-bootstrap weighted variance of xs: B = 1000
  # draws, multipliers w_i = -log(1 - u_i) (Exp(1)), weighted variance
  # sum w_i (x_i - xbar_w)^2 / sum w_i, fresh Random.new(seed) per cell.
  def multiplier_variance_quantile(xs, b = BOOT_B, q = BOOT_Q, seed = BOOT_SEED)
    d = xs.length
    rng = Random.new(seed)
    stats = Array.new(b) do
      w = Array.new(d) do
        u = 1.0 - rng.rand
        u > 0.0 ? -Math.log(u) : 0.0
      end
      sw = w.sum
      mw = 0.0
      d.times { |i| mw += w[i] * xs[i] }
      mw /= sw
      v = 0.0
      d.times { |i| v += w[i] * (xs[i] - mw)**2 }
      v / sw
    end
    stats.sort!
    stats[((q * (b - 1)).floor)]
  end

  # Positive-part James-Stein factor toward 0 for d coordinates, variance v,
  # sum of squares s2: (1 - (d - 2) v / s2)_+.
  def js_factor(d, v, s2)
    return 0.0 unless d > 2 && s2.positive?
    [1.0 - (d - 2) * v / s2, 0.0].max
  end

  # Per-row positive-part empirical-Bayes factor toward 0 for one estimate x.
  def eb_factor(x, v)
    return 0.0 unless x.finite? && x.abs.positive?
    [1.0 - v / (x * x), 0.0].max
  end
end
