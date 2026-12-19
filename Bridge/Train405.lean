import Axial405
import RedshiftLWFormal.Core.RedshiftLW008OperationalRedshift

namespace Carrier405
open LeanEinstein Stage1Native Stage1Native.SharedAction V2
noncomputable section
set_option maxHeartbeats 1200000

def h : ℝ := 1/19
def turn (K : ℝ) := harmonicPhaseStep h K
def A (d : ℝ) := 1+d+24/361*d
def B (d : ℝ) := 362+d
def C (d : ℝ) := B d+24

theorem stable {d : ℝ} (lo : 0 ≤ d) (hi : d ≤ 1) :
    0 < centeredPhaseRateSq h (A d) ∧ 0 < centeredPhaseRateSq h (B d) ∧
      0 < centeredPhaseRateSq h (C d) := by
  unfold centeredPhaseRateSq
  simp only [h,C,B,A]
  refine ⟨mul_pos ?_ ?_,mul_pos ?_ ?_,mul_pos ?_ ?_⟩ <;> linarith

theorem norm_turn {k : ℝ} (hk : 0 < centeredPhaseRateSq h k) (n : ℕ) :
    Complex.normSq (turn k ^ n) = 1 := by
  rw [map_pow,turn,(harmonic_phase_step_laws _ _ hk.le).1,one_pow]

theorem advance {k : ℝ} (hk : 0 < centeredPhaseRateSq h k) (n : ℕ) (a : ℂ) :
    turn k ^ (n+2)*a = 2*(turn k ^ (n+1)*a) - turn k ^ n*a -
        (h:ℂ)^2 * (k*(turn k ^ (n+1)*a)) := by
  simp only [turn,pow_add,pow_one,(harmonic_phase_step_laws h k hk.le).2]
  push_cast
  ring

def phase (x : ℤ) := Complex.I ^ x
theorem unit_phase (x : ℤ) : Complex.normSq (phase x) = 1 := by
  simp [phase,map_zpow₀]

theorem neighbours (x : ℤ) : phase (x+1) + phase (x-1) = 0 := by
  simp [phase,zpow_add₀ Complex.I_ne_zero,zpow_sub₀ Complex.I_ne_zero,div_eq_mul_inv]

/-- The amplitude labels initial data. It does not occur in step. -/
def train (u : ℂ) (n : ℕ) (x : ℤ) : Cell :=
  let d := Complex.normSq u
  ⟨turn (A d)^n*19, turn (B d)^n, turn (C d)^n*(u*phase x)⟩

theorem sizes {u : ℂ} (hu : Complex.normSq u ≤ 1) (n : ℕ) (x : ℤ) :
    Complex.normSq (train u n x).r = 361 ∧ Complex.normSq (train u n x).p = 1 ∧
    Complex.normSq (train u n x).z = Complex.normSq u := by
  obtain ⟨ha,hb,hc⟩ := stable (Complex.normSq_nonneg _) hu
  simp [train,map_mul,norm_turn ha,norm_turn hb,norm_turn hc,unit_phase]
  norm_num [Complex.normSq_apply]

private theorem loads {u : ℂ} (hu : Complex.normSq u ≤ 1) (n : ℕ) (x : ℤ) :
    let s := train u n
    let a := s x
    let d := Complex.normSq u
    (load a:ℂ)*a.r + 2*spring s x +
      2/361*(areaP s x*star a.p + areaZ s x*star a.z) = (A d:ℂ)*a.r ∧
    (total a:ℂ)*a.p + 2/361*areaP s x*star a.r = (B d:ℂ)*a.p ∧
    (total a:ℂ)*a.z + 2/361*areaZ s x*star a.r = (C d:ℂ)*a.z := by
  intro s a d
  have zz : areaZ s x = 12*a.r*a.z := by
    have w := neighbours x
    simp only [areaZ,bond,s,a,train]
    linear_combination -6*(turn (A d)^n*19)*turn (C d)^n*u * w
  have sp : spring s x = 0 := by simp only [spring,bond,s,train]; ring
  have ap : areaP s x = 0 := by simp only [areaP,bond,s,train]; ring
  obtain ⟨hr,hp,hz⟩ := sizes hu n x
  change Complex.normSq a.r = 361 at hr
  change Complex.normSq a.p = 1 at hp
  change Complex.normSq a.z = d at hz
  have rr : star a.r*a.r = 361 := by
    rw [Complex.star_def,← Complex.normSq_eq_conj_mul_self,hr]; norm_num
  have z : star a.z*a.z = (d:ℂ) := by
    rw [Complex.star_def,← Complex.normSq_eq_conj_mul_self,hz]
  simp only [load,total,material,hr,hp,hz,sp,ap,zz,C,A,B,d]
  push_cast
  refine ⟨?_,by ring,?_⟩
  · linear_combination 24/361*a.r * z
  · linear_combination 24/361*a.z * rr

theorem train_step {u : ℂ} (hu : Complex.normSq u ≤ 1) (n : ℕ) :
    train u (n+2) = step h (train u n) (train u (n+1)) := by
  funext x
  obtain ⟨ha,hb,hc⟩ := stable (Complex.normSq_nonneg _) hu
  obtain ⟨l,m,r⟩ := loads hu (n+1) x
  unfold step
  rw [l,m,r]
  dsimp only [train]
  congr 1
  · exact advance ha n 19
  · simpa only [mul_one] using advance hb n 1
  · exact advance hc n (u*phase x)

theorem train_free {u : ℂ} (hu : Complex.normSq u ≤ 1) :
    Stage1.FreelyEvolves h (fun n => lift (train u n)) := by
  intro n
  dsimp only
  rw [train_step hu n]
  exact native_step _ _ _

end
end Carrier405
