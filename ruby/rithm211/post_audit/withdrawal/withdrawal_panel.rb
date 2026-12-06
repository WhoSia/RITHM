# frozen_string_literal: true
# Outcome-blind schema + assignment-unit analysis for temporary intervention withdrawal.
# Inputs must already be lawfully admitted, mapped to this schema, and fixed before inspection.
require 'csv'
require 'json'
module WithdrawalPanel
  module_function
  def mean(xs)
    raise ArgumentError, 'empty mean' if xs.empty?
    xs.sum.to_r / xs.size
  end
  def analyze(rows, roster:, pre:, during:, post:, assignment_verified: false)
    periods = [pre, during, post].map(&:to_a)
    raise ArgumentError, 'ordered disjoint nonempty windows required' unless periods.all? { |p| !p.empty? } && periods.each_cons(2).all? { |a,b| a.max < b.min }
    actors = rows.group_by { |r| r.fetch(:actor) }
    raise ArgumentError, 'no actors' if actors.empty?
    raise ArgumentError, 'roster mismatch: missing or unexpected actor' unless roster.uniq.size == roster.size && actors.keys.sort == roster.sort
    units = {}
    actors.each do |id, rs|
      raise ArgumentError, 'duplicate actor-period' unless rs.map { |r| r.fetch(:period) }.uniq.size == rs.size
      raise ArgumentError, 'assignment changes within actor' unless rs.map { |r| [r.fetch(:unit), r.fetch(:arm)] }.uniq.size == 1
      unit, arm = rs.first.values_at(:unit,:arm)
      raise ArgumentError, 'unknown arm' unless %w[temporary never].include?(arm)
      raise ArgumentError, 'mixed arms in assignment unit' if units[unit] && units[unit][:arm] != arm
      index = rs.to_h { |r| [r.fetch(:period),r] }
      # Require a defined pre-treatment reference for every member of frozen cohort.
      baseline = periods[0].map { |t| index.fetch(t).fetch(:route) }
      raise ArgumentError, 'missing baseline route' if baseline.any? { |r| r.nil? || r.empty? }
      counts = baseline.tally
      top = counts.values.max
      raise ArgumentError, 'ambiguous baseline modal route: freeze tie rule before analysis' if counts.values.count(top) != 1
      modal = counts.key(top)
      intervals = periods.map.with_index do |ps,k|
        observed = ps.filter_map do |t|
          row = index[t]
          next unless row
          active = row.fetch(:active)
          raise ArgumentError, 'intervention timeline mismatch' unless active == (arm == 'temporary' && k == 1 ? 1 : 0)
          route = row.fetch(:route)
          next if route.nil? || route.empty?
          route == modal ? 0 : 1
        end
        [observed.sum.to_r/ps.size, (observed.sum+ps.size-observed.size).to_r/ps.size]
      end
      unit_row = units[unit] ||= {arm: arm, people: []}
      unit_row[:people] << intervals
    end
    by_arm = units.values.group_by { |u| u[:arm] }
    raise ArgumentError, 'need both arms' unless by_arm.keys.sort == %w[never temporary]
    # Equal assignment-unit weighting; full cohort retained, missing route values bounded in [0,1].
    changes = by_arm.transform_values do |us|
      (1..2).map do |k|
        v = us.map do |u|
          lo = mean(u[:people].map { |p| p[k][0]-p[0][1] })
          hi = mean(u[:people].map { |p| p[k][1]-p[0][0] })
          [lo,hi]
        end
        [mean(v.map(&:first)),mean(v.map(&:last))]
      end
    end
    contrasts = (0..1).map { |k| [changes['temporary'][k][0]-changes['never'][k][1],changes['temporary'][k][1]-changes['never'][k][0]] }
    {actors: actors.size, assignment_units: by_arm.transform_values(&:size), window_periods: periods,
     during_did_bounds: contrasts[0].map(&:to_f), post_did_bounds: contrasts[1].map(&:to_f),
     interpretation: assignment_verified ? 'assignment-based contrast; uncertainty and design authority still required' : 'descriptive contrast only; assignment not verified',
     scope: 'deviation from pre-period modal route, not latent reconsideration, welfare, or path identity beyond source resolution'}
  end
end
