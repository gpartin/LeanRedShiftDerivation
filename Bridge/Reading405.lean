import Train405
import Mathlib.Analysis.SpecialFunctions.Complex.Arg

namespace Carrier405
open LeanEinstein Stage1Native Stage1Native.SharedAction V2 RedshiftLWFormal
noncomputable section
set_option maxHeartbeats 1000000

def phaseRate (a b : ℂ) := Complex.arg (b/a)
def readZ (s : ℕ → Slice) (n : ℕ) (x : ℤ) :=
  phaseRate (s n x).z (s (n+1) x).z
def readP (s : ℕ → Slice) (n : ℕ) (x : ℤ) :=
  phaseRate (s n x).p (s (n+1) x).p

theorem phase_origin (a b c : ℂ) (hc : c ≠ 0) :
    phaseRate (c*a) (c*b) = phaseRate a b := by
  rw [phaseRate,phaseRate,mul_div_mul_left _ _ hc]

theorem arg_pos {a : ℂ} (h : 0 < a.im) : 0 < a.arg :=
  lt_of_le_of_ne (Complex.arg_nonneg_iff.mpr h.le)
    (fun e => h.ne (Complex.arg_eq_zero_iff.mp e.symm).2.symm)

theorem measured {u : ℂ} (lo : 0 < Complex.normSq u) (hi : Complex.normSq u ≤ 1)
    (n : ℕ) (x : ℤ) :
    readZ (train u) n x = (turn (C (Complex.normSq u))).arg ∧
    readP (train u) n x = (turn (B (Complex.normSq u))).arg ∧
    0 < readZ (train u) n x ∧ 0 < readP (train u) n x := by
  obtain ⟨_,hb,hc⟩ := stable lo.le hi
  have nz : (train u n x).z ≠ 0 := Complex.normSq_pos.mp (by rw [(sizes hi n x).2.2]; exact lo)
  have np : (train u n x).p ≠ 0 := Complex.normSq_pos.mp (by rw [(sizes hi n x).2.1]; norm_num)
  have rz : (train u (n+1) x).z = turn (C (Complex.normSq u)) * (train u n x).z := by
    simp only [train,pow_succ',mul_assoc]
  have rp : (train u (n+1) x).p = turn (B (Complex.normSq u)) * (train u n x).p :=
    pow_succ' _ _
  unfold readZ readP phaseRate
  rw [rz,rp,mul_div_cancel_right₀ _ nz,mul_div_cancel_right₀ _ np]
  have pos (k : ℝ) (hk : 0 < centeredPhaseRateSq h k) : 0 < (turn k).arg :=
    arg_pos (mul_pos (show 0 < h by norm_num [h]) (Real.sqrt_pos.mpr hk))
  exact ⟨rfl,rfl,pos _ hc,pos _ hb⟩

def endpoints {u : ℂ} (lo : 0 < Complex.normSq u) (hi : Complex.normSq u ≤ 1)
    (m n : ℕ) (x y : ℤ) : RedshiftLWEndpointObservation :=
  ⟨readZ (train u) m x,readZ (train u) n y,readP (train u) m x,readP (train u) n y,
   (measured lo hi m x).2.2.1,(measured lo hi n y).2.2.1,
   (measured lo hi m x).2.2.2,(measured lo hi n y).2.2.2⟩

/-- Equal signal rates are a conclusion on this prepared train. Only the
dimensionless ratio theorem is imported from the older redshift proof. -/
theorem stationary_control {u : ℂ} (lo : 0 < Complex.normSq u) (hi : Complex.normSq u ≤ 1)
    (m n : ℕ) (x y : ℤ) :
    Stage1.FreelyEvolves h (fun l => lift (train u l)) ∧
    RedshiftLWStationarySignal (endpoints lo hi m n x y) ∧
    redshiftLWOperationalReceiverEmitterRatio (endpoints lo hi m n x y) = 1 := by
  have eq : RedshiftLWStationarySignal (endpoints lo hi m n x y) :=
    (measured lo hi m x).1.trans (measured lo hi n y).1.symm
  refine ⟨train_free hi,eq,?_⟩
  rw [redshiftLW_operational_receiver_emitter_ratio _ eq]
  change readP (train u) m x / readP (train u) n y = 1
  rw [(measured lo hi m x).2.1.trans (measured lo hi n y).2.1.symm]
  exact div_self (measured lo hi n y).2.2.2.ne'

/-- Signed neighbor product in the material channel. This is not an energy flux. -/
theorem oriented {u : ℂ} (hi : Complex.normSq u ≤ 1) (n : ℕ) (x : ℤ) :
    (star (train u n x).z * (train u n (x+1)).z).im = Complex.normSq u := by
  have f : (train u n (x+1)).z = (train u n x).z * Complex.I := by
    simp [train,phase,zpow_add₀ Complex.I_ne_zero,mul_assoc]
  rw [f,← mul_assoc,Complex.star_def,← Complex.normSq_eq_conj_mul_self,(sizes hi n x).2.2]
  simp

end
end Carrier405
