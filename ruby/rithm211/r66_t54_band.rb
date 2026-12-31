# frozen_string_literal: true

# RITHM-2.11 R66-T54 honest finite-sample band for the T53 truncated-moment
# reset-SD estimator s_hat^2 = [(mu - nu)/2 + max(nu - mu^2, 0)] / (n s^2).
# s_hat is a plug-in of the row's E2 law, so its error has three sources: the
# n reset draws (4th-moment delta SE), the estimated law moments (m1, m2, u)
# and the kink of max(., 0) at nu = mu^2. max(., 0) is 1-Lipschitz, so for
# any law L with moments (mu, nu) and a perturbed law L' with (mu', nu'):
#   |g(L') - g(L)| <= |mu' - mu|/2 + |nu' - nu|/2 + |(nu' - mu'^2) - (nu - mu^2)|
# where g(L) = (mu - nu)/2 + max(nu - mu^2, 0). The Lipschitz box band applies
# that bound to the 8 corners of (m1 +- d1, m2 +- d2, u +- s_hat). The normal
# sample-SD formula s_hat/sqrt(2(n-1)) and the reset-only delta SE are kept as
# comparison groups only (the normal formula is the wrong model here).
require_relative 'r66_t50_invert'

module R66T54Band
  S_F = R66T50Invert::S_F

  module_function

  def terms(law)
    mu = 0.0
    nu = 0.0
    law[0].each_with_index do |q, i|
      p = S_F / q
      mu += law[1][i] * p
      nu += law[1][i] * p * p
    end
    [mu, nu]
  end

  def g_of(mu, nu)
    0.5 * (mu - nu) + [nu - mu * mu, 0.0].max
  end

  # T53 plug-in reset SD s_hat of the law at reset budget n.
  def s_hat(law, n)
    mu, nu = terms(law)
    Math.sqrt(g_of(mu, nu) / (n * S_F * S_F))
  end

  # Normal sample-SD formula (comparison group; one reset X = sw/(2 s)).
  def normal_se(s, n)
    s / Math.sqrt(2.0 * (n - 1))
  end

  # Reset-only 4th-moment delta SE of s_hat for n draws X = sw/(2 s),
  # sw ~ Binomial(2, s/q), q ~ w: E[X] = mu/s, E[X^2] = (mu + nu)/(2 s^2),
  # E[X^3] = ((mu - nu)/4 + nu)/s^3, E[X^4] = ((mu - nu)/8 + nu)/s^4.
  def reset_se(law, n)
    mu, nu = terms(law)
    s = S_F
    ex = mu / s
    ex2 = (mu + nu) / (2.0 * s * s)
    ex3 = ((mu - nu) / 4.0 + nu) / s**3
    ex4 = ((mu - nu) / 8.0 + nu) / s**4
    var = ex2 - ex * ex
    return 0.0 unless var.positive?
    m4 = ex4 - 4.0 * ex * ex3 + 6.0 * ex * ex * ex2 - 3.0 * ex**4
    Math.sqrt([m4 - var * var, 0.0].max / n) / (2.0 * Math.sqrt(var) * Math.sqrt(n))
  end

  # 1-Lipschitz box band [lo, hi] of s_hat around (m1, m2, u) with half-extents
  # d1, d2, s_hat. Returns [lo, hi, w, s] with w = (hi - lo)/2.
  def lip_band(m1, m2, u, n, d1, d2)
    mu, nu = terms(R66T50Invert.invert_boundary(m1, m2, u))
    g = g_of(mu, nu)
    s = Math.sqrt(g / (n * S_F * S_F))
    dg = 0.0
    [-1, 1].each do |a|
      [-1, 1].each do |b|
        [-1, 1].each do |c|
          muc, nuc = terms(R66T50Invert.invert_boundary(m1 + a * d1, m2 + b * d2, u + c * s))
          bound = 0.5 * (muc - mu).abs + 0.5 * (nuc - nu).abs +
                  ((nuc - muc * muc) - (nu - mu * mu)).abs
          dg = bound if bound > dg
        end
      end
    end
    lo = Math.sqrt([g - dg, 0.0].max / (n * S_F * S_F))
    hi = Math.sqrt((g + dg) / (n * S_F * S_F))
    [lo, hi, 0.5 * (hi - lo), s]
  end
end
