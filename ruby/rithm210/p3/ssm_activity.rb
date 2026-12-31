# frozen_string_literal: true
# P3-R7 source-faithful generative SSM; separate state-conditioned diagnostics.
require_relative 'ssm_generative'
require 'json'
module Rithm210GenerativeSSMActivity
  MODEL_KEYS=%w[ssm5_1 ssm5_2 ssm5_3 ssm1_9_1 ssm1_9_2 ssm1_9_3].freeze
  module_function
  def kernel_run(replicates,seed)
    cells=RithmKernelsRb.ssm_run_activity(replicates:replicates,seed:seed)
    return nil unless cells
    stats=MODEL_KEYS.each_with_index.to_h do |name,i|
      epochs=%i[early late].each_with_index.to_h do |epoch,e|
        at4,no_switch,next_loss,gross,cancel=cells[i][e]
        raise 'no support' if at4==0
        [epoch,{at4:at4,no_switch:no_switch,
          no_switch_rate:no_switch.to_f/at4,
          next_loss:next_loss.to_f/at4,
          mean_gross:gross.to_f/at4,
          cancellation_rate:cancel.to_f/at4}]
      end
      [name,epochs]
    end
    {replicates:replicates,seed:seed,
      scope:'free-running simulated groups, conditioned on simulated n_t=4',results:stats}
  end
  def run(replicates:10_000,seed:20261104)
    raise ArgumentError,'replicates' unless replicates.positive?
    fast=kernel_run(replicates,seed)
    return fast if fast
    rng=Random.new(seed)
    stats={}
    %i[ssm5 ssm1_9].each do |model|
      (1..3).each do |treatment|
        cells={early:{at4:0,no_switch:0,next_loss:0,gross:0,cancel:0},late:{at4:0,no_switch:0,next_loss:0,gross:0,cancel:0}}
        replicates.times do
          record=Rithm210GenerativeSSM.simulate_one(
            treatment:treatment,model:model,rng:rng,activity:true)[:activity]
          cells.each do |ep,a|
            record[ep].each{|k,v|a[k]+=v}
          end
        end
        stats["#{model}_#{treatment}"]=cells.transform_values do |c|
          raise 'no support' if c[:at4]==0
          {at4:c[:at4],no_switch:c[:no_switch],
            no_switch_rate:c[:no_switch].to_f/c[:at4],
            next_loss:c[:next_loss].to_f/c[:at4],
            mean_gross:c[:gross].to_f/c[:at4],
            cancellation_rate:c[:cancel].to_f/c[:at4]}
        end
      end
    end
    {replicates:replicates,seed:seed,
      scope:'free-running simulated groups, conditioned on simulated n_t=4',results:stats}
  end
end
puts JSON.pretty_generate(Rithm210GenerativeSSMActivity.run(
  replicates:Integer(ARGV.fetch(0,'10000')),
  seed:Integer(ARGV.fetch(1,'20261104')))) if $PROGRAM_NAME==__FILE__
