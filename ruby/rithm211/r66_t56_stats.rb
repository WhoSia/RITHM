# frozen_string_literal: true

# RITHM-2.11 R66-T56 small sample statistics for the joint-noise diagnostics:
# finite check, mean, sample SD (ddof = 1) and Pearson correlation, all nil
# when undefined (fewer than two values, zero variance or non-finite result).
module R66T56Stats
  module_function

  def finite(v)
    v.is_a?(Float) && v.finite?
  end

  def mean(xs)
    xs.sum / xs.length
  end

  def sd(xs)
    return nil if xs.length < 2
    m = mean(xs)
    Math.sqrt(xs.sum { |x| (x - m)**2 } / (xs.length - 1))
  end

  def corr(a, b)
    return nil if a.length < 2 || a.length != b.length
    ma = mean(a)
    mb = mean(b)
    cov = a.zip(b).sum { |x, y| (x - ma) * (y - mb) }
    den = Math.sqrt(a.sum { |x| (x - ma)**2 } * b.sum { |y| (y - mb)**2 })
    return nil unless den.positive?
    v = cov / den
    finite(v) ? v : nil
  end
end
