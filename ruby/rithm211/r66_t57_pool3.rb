# frozen_string_literal: true

# RITHM-2.11 R66-T57 pooled three-moment boundary t_pool3: the T50 E2 boundary
# projection invert_boundary fitted to the cell-level means of m1, m2 and u
# over the gate-open rows, and its T52 release threshold. Status mirrors the
# T56 pool: 'undefined' when there is no gate-open row; 'no_crossing' when the
# law fits but the threshold is nil; 'ok' when t_pool3 is finite.
require_relative 'r66_t50_invert'
require_relative 'r66_t56_rows'

module R66T57Pool3
  module_function

  def mean(rs, key)
    rs.sum { |r| r[key] } / rs.length
  end

  def fit(recs)
    open = recs.select { |r| r[:open] }
    if open.empty?
      return { 'status' => 'undefined', 'm1_mean' => nil, 'm2_mean' => nil, 'u_mean' => nil,
               'q1' => nil, 'q2' => nil, 't_pool3' => nil }
    end
    m1 = mean(open, :m1)
    m2 = mean(open, :m2)
    u = mean(open, :u)
    law = R66T50Invert.invert_boundary(m1, m2, u)
    t = R66T56Rows.threshold([law[0], law[1]])
    { 'status' => t ? 'ok' : 'no_crossing', 'm1_mean' => m1, 'm2_mean' => m2, 'u_mean' => u,
      'q1' => law[0][0], 'q2' => law[0].length > 1 ? law[0][1] : nil, 't_pool3' => t }
  end
end
