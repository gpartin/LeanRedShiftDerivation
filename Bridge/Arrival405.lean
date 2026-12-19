import Mathlib.Analysis.SpecialFunctions.Trigonometric.Arctan
import Reading405
import Release405

/-! Two samples of the released signal at the source and at first arrival.
This compares local phase increments, without assuming a fitted carrier. -/
namespace Carrier405
open LeanEinstein Stage1Native Stage1Native.SharedAction V2
noncomputable section
set_option maxHeartbeats 1600000

private abbrev f := released 1
private def a := turn 1
private def δ : ℂ := (1+24/361)/361
private def S : ℂ := 2-387/361+Complex.I
private def R : ℂ := 2-(386+(12/361)^2)/361 + (1-δ*star a)*S

private theorem init (j : ℤ) :
    f 1 j = ⟨a*19,turn 362,if j=0 then 1 else 0⟩ := by
  simp [f,released,history,seed,train,A,B,a]

private theorem unitA : a*star a = 1 := by
  rw [mul_comm,Complex.star_def,← Complex.normSq_eq_conj_mul_self, Complex.ofReal_eq_one]
  exact (harmonic_phase_step_laws h 1 (by norm_num [h,centeredPhaseRateSq])).1

private theorem src : (f 2 0).z = S ∧ (f 2 0).r = (a^2-δ*a)*19 := by
  have old : f 0 0 = ⟨19,1,-Complex.I⟩ := by simp [f,released,history,previous,train]
  have n : Complex.normSq (f 1 0).r = 361 := (sizes (u:=0) (by simp) 1 0).1
  have m : Complex.normSq (f 1 0).p = 1 := (sizes (u:=0) (by simp) 1 0).2.1
  have z : Complex.normSq (f 1 0).z = 1 := by simp [init]
  have t : total (f 1 0) = 363 := by norm_num [total,material,n,m,z]
  have l : load (f 1 0) = 2 := by norm_num [load,material,n,m,z]
  have u : a^2 = (2-1/361)*a-1 := by
    have e := (harmonic_phase_step_laws h 1 (by norm_num [h,centeredPhaseRateSq])).2
    norm_num [h] at e
    norm_num [a,turn,h]
    linear_combination e
  change (step h (f 0) (f 1) 0).z = S ∧ (step h (f 0) (f 1) 0).r = _
  simp only [step,t,l]
  simp only [old,areaP,areaZ,spring,bond,init]
  norm_num [h,S,δ,map_mul]
  constructor
  · have ae : a * (starRingEnd ℂ) a = 1 := unitA
    linear_combination (-24/361) * ae
  · linear_combination -19 * u

private def P := turn 362
private def Q := P - (12/361)^2/361 + 12/361*((1-δ*star a)*(1-star P/361)-1)

private theorem unitP : P * star P = 1 := by
  rw [mul_comm,Complex.star_def,← Complex.normSq_eq_conj_mul_self,Complex.ofReal_eq_one]
  exact (harmonic_phase_step_laws h 362 (by norm_num [h,centeredPhaseRateSq])).1

private theorem clock_src : (f 2 0).p = P^2-P/361 := by
  have old : (f 0 0).p = 1 := by simp [f,released,history,previous,train]
  have t : total (f 1 0) = 363 := by
    have n : Complex.normSq (f 1 0).r = 361 := (sizes (u:=0) (by simp) 1 0).1
    have m : Complex.normSq (f 1 0).p = 1 := (sizes (u:=0) (by simp) 1 0).2.1
    have z : Complex.normSq (f 1 0).z = 1 := by simp [init]
    norm_num [total,material,n,m,z]
  have u := advance (k:=362) (by norm_num [h,centeredPhaseRateSq]) 0 1
  change (step h (f 0) (f 1) 0).p = _
  simp only [step,t,old]
  norm_num [init,areaP,bond,h,P] at u ⊢
  linear_combination -u

private theorem adj_both : (f 3 1).z / (f 2 1).z = R ∧ (f 3 1).p / (f 2 1).p = Q := by
  have j : f 2 1 = ⟨a^2*19,turn 362^2,gain⟩ := by
    have e := (front 1 1 1 (by norm_num)).2
    norm_num [train,A,B] at e
    exact e
  have k : (f 2 2).z = 0 := (exact_arrival (w:=1) one_ne_zero 2 (by decide)).1 2 le_rfl
  have t : total (f 2 1) = 362+(12/361)^2 := by
    have n : Complex.normSq (f 2 1).r = 361 := by
      rw [show f 2 1 = _ from (front 1 1 1 (by norm_num)).2]
      exact (sizes (u:=0) (by simp) 2 1).1
    have m : Complex.normSq (f 2 1).p = 1 := by
      rw [show f 2 1 = _ from (front 1 1 1 (by norm_num)).2]
      exact (sizes (u:=0) (by simp) 2 1).2.1
    have g : Complex.normSq (f 2 1).z = (12/361)^2 := by
      rw [j]
      norm_num [gain,h,Complex.normSq_apply]
    norm_num [total,material,n,m,g]
  have u : star a = a⁻¹ := eq_inv_of_mul_eq_one_right unitA
  have v : a ≠ 0 := left_ne_zero_of_mul_eq_one unitA
  constructor
  · change (step h (f 1) (f 2) 1).z / (f 2 1).z = R
    simp only [step,t]
    simp only [areaZ,bond,show (1:ℤ)+1=2 by rfl,sub_self,j,k,src.1,src.2,init]
    norm_num [h,gain,R,map_mul,map_pow,u]
    field_simp
    ring
  · have right : f 2 2 = ⟨a^2*19,turn 362^2,0⟩ := by
      have e := (front 1 1 2 (by norm_num)).2
      norm_num [train,A,B] at e
      exact e
    have up : star P = P⁻¹ := eq_inv_of_mul_eq_one_right unitP
    have vp : P ≠ 0 := left_ne_zero_of_mul_eq_one unitP
    have rot := advance (k:=362) (by norm_num [h,centeredPhaseRateSq]) 1 1
    norm_num [h,← show P = turn 362 from rfl] at rot
    change (step h (f 1) (f 2) 1).p / (f 2 1).p = Q
    simp only [step,t]
    simp only [areaP,bond,show (1:ℤ)+1=2 by rfl,sub_self,j,right,clock_src,src.2,init]
    norm_num [h,Q,map_mul,map_pow,u,up,← show P = turn 362 from rfl]
    rw [div_eq_iff (pow_ne_zero 2 vp)]
    field_simp
    ring_nf at rot ⊢
    grind

private theorem firstQuadrant {x : ℂ} (hx : 0 < x.re) :
    x.arg = Real.arctan (x.im / x.re) := by
  have e := abs_lt.mp (Complex.abs_arg_lt_pi_div_two_iff.mpr (Or.inl hx))
  rw [← Complex.tan_arg,Real.arctan_tan e.1 e.2]

private theorem mag {x : ℂ} (e : x * star x = 1) : ‖x‖ = 1 := by
  rw [mul_comm,Complex.star_def,← Complex.normSq_eq_conj_mul_self,Complex.ofReal_eq_one] at e
  rw [← Complex.sq_norm] at e
  nlinarith [norm_nonneg x]

private theorem clock_bound : ‖Q-P‖ ≤ 1/2000 := by
  have u := mag unitA
  have v := mag unitP
  rw [show Q-P = 12/361 * (δ*star a*(star P/361) - δ*star a - star P/361) -
      (12/361)^2/361 by unfold Q; ring]
  refine (norm_sub_le ..).trans ?_
  rw [norm_mul]
  refine (add_le_add_left (mul_le_mul_of_nonneg_left ((norm_sub_le ..).trans
    (add_le_add_left (norm_sub_le ..) _)) (norm_nonneg _)) _).trans ?_
  rw [show δ = (385/130321:ℂ) by unfold δ; norm_num]
  norm_num [norm_div,norm_mul,norm_pow,norm_star,u,v]

theorem first_interval :
    0 < readZ (released 1) 2 1 ∧ readZ (released 1) 2 1 < readZ (released 1) 1 0 := by
  have u := mag unitA
  have p := abs_le.mp ((Complex.abs_re_le_norm a).trans_eq u)
  have q := abs_le.mp ((Complex.abs_im_le_norm a).trans_eq u)
  have sr : 0 < S.re := by norm_num [S]
  have bounds : 0 < R.im ∧ 0 < R.re ∧ R.im*S.re < S.im*R.re := by
    norm_num [R,S,δ,Complex.star_def,Complex.mul_re,Complex.mul_im]
    constructor
    · linarith
    constructor <;> linarith
  have e : readZ f 1 0 = S.arg := by simp [readZ,phaseRate,src.1,init]
  have d : readZ f 2 1 = R.arg := congrArg Complex.arg adj_both.1
  change 0 < readZ f 2 1 ∧ readZ f 2 1 < readZ f 1 0
  rw [d,e]
  refine ⟨arg_pos bounds.1,?_⟩
  rw [firstQuadrant bounds.2.1,firstQuadrant sr]
  exact Real.arctan_strictMono ((div_lt_div_iff₀ bounds.2.1 sr).mpr bounds.2.2)

/-- Dimensionless signal cycles per local material cycle. Both phases
are sampled on the very same free solution. -/
theorem local_comparison :
    0 < readP (released 1) 1 0 ∧ 0 < readP (released 1) 2 1 ∧
    0 < readZ (released 1) 2 1 / readP (released 1) 2 1 ∧
    readZ (released 1) 2 1 / readP (released 1) 2 1 < 1/2 ∧
    1/2 < readZ (released 1) 1 0 / readP (released 1) 1 0 := by
  have p : P.re = 180/361 := by norm_num [P,turn,harmonicPhaseStep,h]
  have pi : 866/1000 < P.im := by
    have e := mag unitP
    have n := Complex.sq_norm P
    rw [e,Complex.normSq_apply,p] at n
    have m : 0 ≤ P.im := by
      change 0 ≤ h * Real.sqrt _
      exact mul_nonneg (by norm_num [h]) (Real.sqrt_nonneg _)
    nlinarith
  have qr := abs_le.mp ((Complex.abs_re_le_norm (Q-P)).trans clock_bound)
  have qi := abs_le.mp ((Complex.abs_im_le_norm (Q-P)).trans clock_bound)
  rw [Complex.sub_re] at qr
  rw [Complex.sub_im] at qi
  have t : Real.sqrt 3 < 1733/1000 := by nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 3)]
  have r : 0 < Q.re := by linarith
  have clock : Real.pi/3 < Q.arg := by
    rw [firstQuadrant r,← Real.arctan_sqrt_three]
    apply Real.arctan_strictMono
    rw [lt_div_iff₀ r]
    linarith [mul_lt_mul_of_pos_right t r]
  have u := mag unitA
  have ar := abs_le.mp ((Complex.abs_re_le_norm a).trans_eq u)
  have ai := abs_le.mp ((Complex.abs_im_le_norm a).trans_eq u)
  have bounds : 0 < R.im ∧ R.im < 101/100 ∧ 18/10 < R.re := by
    norm_num [R,S,δ,Complex.star_def,Complex.mul_re,Complex.mul_im]
    refine ⟨?_,?_,?_⟩ <;> linarith
  have sig : R.arg < Real.pi/6 := by
    have hr : 0 < R.re := by linarith [bounds.2.2]
    rw [firstQuadrant hr,← Real.arctan_inv_sqrt_three]
    apply Real.arctan_strictMono
    rw [← one_div,div_lt_div_iff₀ hr (by positivity)]
    linarith [mul_lt_mul_of_pos_left t bounds.1,bounds.2.1,bounds.2.2]
  have initSig : Real.pi/4 < S.arg := by
    have sr : 0 < S.re := by norm_num [S]
    rw [firstQuadrant sr,← Real.arctan_one]
    apply Real.arctan_strictMono
    rw [lt_div_iff₀ sr]
    norm_num [S]
  have initClock : 0 < (P-1/361).arg ∧ (P-1/361).arg < Real.pi/2 := by
    refine ⟨arg_pos ?_,Complex.arg_lt_pi_div_two_iff.mpr (Or.inl ?_)⟩ <;>
      norm_num [p]; linarith
  have e : readZ f 1 0 = S.arg := by simp [readZ,phaseRate,src.1,init]
  have d : readZ f 2 1 = R.arg := congrArg Complex.arg adj_both.1
  have l : readP f 2 1 = Q.arg := congrArg Complex.arg adj_both.2
  have k : readP f 1 0 = (P-1/361).arg := by
    apply congrArg Complex.arg
    rw [clock_src,init]
    change (P^2-P/361)/P = _
    rw [div_eq_iff (left_ne_zero_of_mul_eq_one unitP)]
    ring
  have pos : 0 < Q.arg := by linarith [Real.pi_pos]
  unfold f at e d l k
  rw [e,d,l,k]
  refine ⟨initClock.1,pos,div_pos (arg_pos bounds.1) pos,?_,?_⟩
  · rw [div_lt_iff₀ pos]; linarith
  · rw [lt_div_iff₀ initClock.1]; linarith [initClock.2]

end
end Carrier405
