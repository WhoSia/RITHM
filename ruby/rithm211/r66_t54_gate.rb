# frozen_string_literal: true

# RITHM-2.11 R66-T54 gate decisions: the three-zone banded s_hat gate
# (precise -> E5 law, abstain -> E3, noisy -> E2) and the selection-aware
# interior-branch rules (E8 threshold shrink toward E3, E9 one-SE abstain).
module R66T54Gate
  C_GATE = 0.15

  module_function

  def zone(s, w, kl, kh)
    return :precise if s + kh * w <= C_GATE
    return :noisy if s - kl * w > C_GATE
    :abstain
  end

  # T53 binary gate: open iff s_hat <= c = 0.15.
  def t53_open?(s)
    s <= C_GATE
  end

  # E8: the E5 decision boundary t5 shrunk toward the E3 boundary t3 by beta.
  def shrink_t(t5, t3, beta)
    t5 + beta * (t3 - t5)
  end

  # E9: one-SE abstain band around the anchor threshold t5.
  def one_se_abstain?(rho_hat, t5, tau, s_rho)
    (rho_hat - t5).abs <= tau * s_rho
  end
end
