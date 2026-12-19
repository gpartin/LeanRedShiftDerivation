import Train405

/-! A released transverse disturbance on an already running material background.
Time and layer indices locate the causal boundary only. -/
namespace Carrier405
open LeanEinstein Stage1Native Stage1Native.SharedAction
noncomputable section
set_option maxHeartbeats 1000000

def seed (w : ℂ) (x : ℤ) : Cell :=
  {train 0 1 x with z := if x = 0 then w else 0}
def previous (v : ℂ) (x : ℤ) : Cell :=
  {train 0 0 x with z := if x = 0 then v else 0}
def released (w : ℂ) := history h (previous (-Complex.I)) (seed w)
def gain : ℂ := 12*(h:ℂ)^2

theorem released_free (w : ℂ) : Stage1.FreelyEvolves h (fun n => lift (released w n)) :=
  free _ _ _

private theorem quiet (n : ℕ) (x : ℤ) : (train 0 n x).z = 0 := by simp [train]

private theorem strike (o s : Slice) (n : ℕ) (x : ℤ)
    (ho : o x = train 0 n x) (hc : s x = train 0 (n+1) x)
    (hp : s (x+1) = train 0 (n+1) (x+1))
    (rr : (s (x-1)).r = (train 0 (n+1) (x-1)).r)
    (pp : (s (x-1)).p = (train 0 (n+1) (x-1)).p) :
    step h o s x = {train 0 (n+2) x with z := gain*(s (x-1)).z} := by
  have y : (train 0 (n+1) (x-1)).r = (train 0 (n+1) x).r := rfl
  have r : (train 0 (n+1) x).r * star (train 0 (n+1) x).r = 361 := by
    rw [mul_comm,Complex.star_def,← Complex.normSq_eq_conj_mul_self,
      (sizes (u:=0) (by simp) (n+1) x).1]
    norm_num
  rw [train_step (u:=0) (by simp) n]
  simp only [step,spring,areaP,areaZ,bond,ho,hc,hp,pp,rr,quiet,y,star_zero,mul_zero]
  congr 1
  unfold gain
  linear_combination (12/361*(h:ℂ)^2 * (s (x-1)).z) * r

/-- Exact induction, with no bound on the interior after the front passes. -/
theorem front (w : ℂ) (n : ℕ) :
    ∀ x : ℤ, (n:ℤ) ≤ x →
      ((n:ℤ) < x → released w n x = train 0 n x) ∧
      released w (n+1) x =
        {train 0 (n+1) x with z := if x = (n:ℤ) then gain^n*w else 0} := by
  induction n with
  | zero =>
    intro x _
    constructor
    · intro hx
      simp [released,history,previous,show x ≠ 0 by omega,train]
    · simp [released,history,seed]
  | succ n ih =>
    intro x hx
    have same (j : ℤ) (hj : (n:ℤ) < j) : released w (n+1) j = train 0 (n+1) j := by
      rw [(ih j hj.le).2,ite_eq_right hj.ne']
      exact congrArg (fun z => {train 0 (n+1) j with z := z}) (quiet (n+1) j).symm
    have eq := same x (by omega)
    have left := (ih (x-1) (by omega)).2
    refine ⟨fun _ => eq,?_⟩
    change step h (released w n) (released w (n+1)) x = _
    rw [strike _ _ n x ((ih x (by omega)).1 (by omega)) eq (same _ (by omega))
      (by rw [left]) (by rw [left]),left]
    by_cases e : x = ((n+1:ℕ):ℤ)
    · simp only [ite_eq_left e,ite_eq_left (show x-1 = (n:ℤ) by omega),pow_succ',mul_assoc]
    · simp only [ite_eq_right e,ite_eq_right (show x-1 ≠ (n:ℤ) by omega),mul_zero]

theorem exact_arrival {w : ℂ} (ne : w ≠ 0) (d : ℕ) (hd : 0 < d) :
    (∀ n ≤ d, (released w n d).z = 0) ∧
    (released w (d+1) d).z = gain^d*w ∧ (released w (d+1) d).z ≠ 0 ∧
    (released w (d+1) d).p = (train 0 (d+1) d).p := by
  have f := (front w d d le_rfl).2
  rw [f,ite_eq_left rfl]
  refine ⟨?_,rfl,mul_ne_zero (pow_ne_zero _ (by norm_num [gain,h])) ne,rfl⟩
  intro n hn
  cases n with
  | zero => simp [released,history,previous,hd.ne']
  | succ n => rw [(front w n d (by omega)).2,ite_eq_right (by omega)]

theorem front_decay (w : ℂ) :
    Filter.Tendsto (fun d : ℕ => (released w (d+1) d).z) Filter.atTop (nhds 0) := by
  have hg : ‖gain‖ < 1 := by norm_num [gain,h,norm_mul,norm_pow]
  have f (d : ℕ) : (released w (d+1) d).z = gain^d*w := by rw [(front w d d le_rfl).2,ite_eq_left rfl]
  simp_rw [f]
  simpa using (tendsto_pow_atTop_nhds_zero_of_norm_lt_one hg).mul_const w

end
end Carrier405
