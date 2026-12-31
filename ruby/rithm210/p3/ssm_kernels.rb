# frozen_string_literal: true

# Fiddle bridge to the std-only rithm-kernels cdylib for the RITHM-2.10 SSM
# generative simulation. `RITHM_KERNELS=0` disables the kernel; a missing or
# incompatible library, non-positive replicates or a seed outside u32 return nil
# so callers use the original pure-Ruby implementation.
require 'fiddle'

module RithmKernelsRb
  ABI_VERSION = 1
  STATS_LEN = 72
  ACTIVITY_LEN = 60
  MAX_REPLICATES = 1_000_000_000

  module_function

  def library_path
    override = ENV['RITHM_KERNELS_LIB']
    return override if override && !override.empty?

    name = if RUBY_PLATFORM.include?('darwin')
             'librithm_kernels.dylib'
           elsif RUBY_PLATFORM.match?(/mswin|mingw/)
             'rithm_kernels.dll'
           else
             'librithm_kernels.so'
           end
    root = File.expand_path('../../..', __dir__)
    candidates = %w[release debug].map { |profile| File.join(root, 'rust', 'rithm-kernels', 'target', profile, name) }
    candidates.find { |candidate| File.file?(candidate) } || candidates.first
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
    return nil unless abi.call == ABI_VERSION

    @lib = lib
  rescue Fiddle::DLError, StandardError
    @lib = nil
  end

  def available?
    !load_library.nil?
  end

  def valid_args?(replicates, seed)
    replicates.is_a?(Integer) && replicates.positive? && replicates <= MAX_REPLICATES &&
      seed.is_a?(Integer) && seed >= 0 && seed <= 0xffff_ffff
  end

  def function(lib, name, args)
    Fiddle::Function.new(lib[name], args, Fiddle::TYPE_INT)
  end

  # Returns 6 cells (ssm5_1..ssm5_3, ssm1_9_1..ssm1_9_3), each an array of
  # 6 metrics [cost_early, cost_late, a_early, a_late, cost_all, a_all] with
  # [mean, sd]; nil when the kernel cannot run.
  def ssm_run_stats(replicates:, seed:)
    return nil unless valid_args?(replicates, seed)
    lib = load_library or return nil
    call = function(lib, 'rithm_ssm_run_stats',
                    [Fiddle::TYPE_LONG_LONG, Fiddle::TYPE_INT, Fiddle::TYPE_VOIDP])
    buf = Fiddle::Pointer.malloc(STATS_LEN * 8)
    return nil unless call.call(replicates, seed, buf).zero?

    vals = buf[0, STATS_LEN * 8].unpack('d*')
    Array.new(6) do |i|
      Array.new(6) do |m|
        base = (i * 6 + m) * 2
        [vals[base], vals[base + 1]]
      end
    end
  end

  # Returns 6 cells, each [early_counts, late_counts] with fields
  # [at4, no_switch, next_loss, gross, cancel]; nil when the kernel cannot run.
  def ssm_run_activity(replicates:, seed:)
    return nil unless valid_args?(replicates, seed)
    lib = load_library or return nil
    call = function(lib, 'rithm_ssm_run_activity',
                    [Fiddle::TYPE_LONG_LONG, Fiddle::TYPE_INT, Fiddle::TYPE_VOIDP])
    buf = Fiddle::Pointer.malloc(ACTIVITY_LEN * 8)
    return nil unless call.call(replicates, seed, buf).zero?

    vals = buf[0, ACTIVITY_LEN * 8].unpack('q*')
    Array.new(6) do |i|
      [0, 1].map { |e| vals[(i * 2 + e) * 5, 5] }
    end
  end
end
