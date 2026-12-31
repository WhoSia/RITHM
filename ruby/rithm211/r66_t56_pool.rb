# frozen_string_literal: true

# RITHM-2.11 R66-T56 design-level pooled boundary: the (m1, u) anchor law
# fitted to the cell-level means of m1 and u over the gate-open rows, and its
# T52 release threshold t_pool. pool_status: 'undefined' when there is no
# gate-open row; 'no_law' when the anchor law is infeasible; 'no_crossing'
# when the law fits but the threshold is nil; 'ok' when t_pool is finite.
require_relative 'r66_t52_anchor'
require_relative 'r66_t56_rows'

module R66T56Pool
  module_function

  def fit(recs)
    open = recs.select { |r| r[:open] }
    if open.empty?
      return { 'status' => 'undefined', 'm1_mean' => nil, 'u_mean' => nil, 't_pool' => nil }
    end
    m1 = open.sum { |r| r[:m1] } / open.length
    u = open.sum { |r| r[:u] } / open.length
    a = R66T52Anchor.boundary_from_m1_u(m1, u)
    return { 'status' => 'no_law', 'm1_mean' => m1, 'u_mean' => u, 't_pool' => nil } if a.nil?
    t = R66T56Rows.threshold([a[0], a[1]])
    { 'status' => t ? 'ok' : 'no_crossing', 'm1_mean' => m1, 'u_mean' => u, 't_pool' => t }
  end
end
