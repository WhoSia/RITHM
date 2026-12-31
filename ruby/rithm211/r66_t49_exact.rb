# frozen_string_literal: true

# RITHM-2.11 R66-T49 combined-fiber exact summary in native Ruby: the gate-law
# moments, the closed-form two-point inversion from (m1, m2, u) and the exact
# summary that reproduces R66_T49_RESULTS.json["exact"] field for field. The
# Python module r66_t49_combined_fiber.py remains the registered receipt source.
require_relative 'r66_t46_exact'
require_relative 'r66_t46_bounds'

module R66T49Exact
  E = R66T46Exact
  WORLD_K = [[Rational(1, 5), Rational(3, 7)], [Rational(11, 20), Rational(4, 7)]].freeze
  WORLDS = { 'H' => E::WORLD_H, 'K' => WORLD_K }.freeze

  module_function

  # Exact (m1, m2, u, v) of a gate law [[q, w], ...].
  def moments(world)
    [world.sum { |q, w| w * q }, world.sum { |q, w| w * q * q },
     world.sum { |q, w| w / q }, world.sum { |q, w| w / (q * q) }]
  end

  # Closed-form two-point law from (m1, m2, u) in exact arithmetic (perfect square).
  def invert_exact(m1, m2, u)
    s_sum = (u * m2 - m1) / (u * m1 - 1)
    prod = m1 * s_sum - m2
    disc = s_sum * s_sum - 4 * prod
    rn = Integer.sqrt(disc.numerator)
    rd = Integer.sqrt(disc.denominator)
    unless rn * rn == disc.numerator && rd * rd == disc.denominator
      raise ArgumentError, 'discriminant is not a rational square'
    end
    r = Rational(rn, rd)
    q1 = (s_sum - r) / 2
    q2 = (s_sum + r) / 2
    w = (q2 - m1) / (q2 - q1)
    [[q1, w], [q2, 1 - w]]
  end

  def exact_summary
    rho_star = R66T46Bounds.rho_star_bracket[0]
    worlds = WORLDS.to_h do |name, world|
      m1, m2, u, v = moments(world)
      lo = (19 * u * u - 80 * u + 100) / 3
      hi = (-2 * u * u + 61 * u - 128) / 3
      grid = (0...20).map { |i| E.stationary_cost(world, 1, Rational(i, 20)) }
      c_full = (0...20).map { |i| [E.rat(Rational(i, 20)), E.rat(grid[i])] }.sort.to_h
      [name, { 'C_full' => c_full, 'fiber_lower' => E.rat(lo), 'fiber_upper' => E.rat(hi),
               'inverted' => invert_exact(m1, m2, u).map { |q, w| [E.rat(q), E.rat(w)] },
               'law' => world.map { |q, w| [E.rat(q), E.rat(w)] }, 'm1' => E.rat(m1),
               'm2' => E.rat(m2),
               'release_right_on_grid' => (0...20).select { |i| grid[i] < E::BASELINE },
               'u' => E.rat(u), 'v' => E.rat(v) }]
    end
    { 'rho_star_H' => rho_star.to_f, 'worlds' => worlds }
  end
end
