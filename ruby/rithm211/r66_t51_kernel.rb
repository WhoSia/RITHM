# frozen_string_literal: true

# Fiddle bridge to the std-only rithm-kernels cdylib for the R66-T51 reset-budget
# sweep (`rithm_t51_cell`, T51 reset budgets only). `RITHM_KERNELS=0` disables
# the kernel; a missing library, invalid arguments or an unlisted budget return
# nil so callers fall back to the pure-Ruby r66_t50_sim.rb simulator.
require 'fiddle'
require_relative 'r66_t50_kernel'
require_relative 'r66_t51_design'

module R66T51Kernel
  ABI_VERSION = 1
  MAX_REPS = 1_000_000

  module_function

  def library_path
    R66T50Kernel.library_path
  end

  def load_library
    return nil if ENV['RITHM_KERNELS'] == '0'
    path = library_path
    return @lib if defined?(@path) && @path == path && @lib
    @path = path
    @lib = nil
    return nil unless File.file?(path)
    lib = Fiddle.dlopen(path)
    abi = Fiddle::Function.new(lib['rithm_abi_version'], [], Fiddle::TYPE_INT)
    return nil unless abi.call == ABI_VERSION && lib['rithm_t51_cell']
    @lib = lib
  rescue Fiddle::DLError, StandardError
    @lib = nil
  end

  def available?
    !load_library.nil?
  end

  def valid_args?(world, groups, periods, rho, reps, reset_n, seed)
    R66T51Design::RESET_BUDGETS.include?(reset_n) &&
      reps.is_a?(Integer) && reps.positive? && reps <= MAX_REPS &&
      groups.is_a?(Integer) && groups.positive? &&
      periods.is_a?(Integer) && periods >= 2 &&
      rho.is_a?(Numeric) && rho >= 0.0 && rho < 1.0 &&
      seed.is_a?(Integer) && seed >= 0 && seed <= 0xffff_ffff && world.size == 2
  end

  # Returns per-replicate [m1_hat, m2_hat, rho_hat, u_hat] or nil.
  def simulate_cell(world:, groups:, periods:, rho:, reps:, reset_n:, seed:)
    return nil unless valid_args?(world, groups, periods, rho, reps, reset_n, seed)
    lib = load_library or return nil
    fn = Fiddle::Function.new(
      lib['rithm_t51_cell'],
      [Fiddle::TYPE_INT, Fiddle::TYPE_LONG_LONG, Fiddle::TYPE_LONG_LONG, Fiddle::TYPE_DOUBLE,
       Fiddle::TYPE_DOUBLE, Fiddle::TYPE_DOUBLE, Fiddle::TYPE_DOUBLE, Fiddle::TYPE_LONG_LONG,
       Fiddle::TYPE_LONG_LONG, Fiddle::TYPE_VOIDP],
      Fiddle::TYPE_INT
    )
    q1 = world[0][0].to_f
    q2 = world[1][0].to_f
    w1 = world[0][1].to_f
    buf = Fiddle::Pointer.malloc(reps * 4 * 8)
    rc = fn.call(seed, groups, periods, q1, q2, w1, rho, reps, reset_n, buf)
    return nil unless rc.zero?
    vals = buf[0, reps * 4 * 8].unpack('d*')
    Array.new(reps) { |i| vals[i * 4, 4] }
  end
end
