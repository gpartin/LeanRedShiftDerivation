import C19Core.Stationarity
import RedshiftLWFormal.Core.RedshiftLW002NativeClock

namespace ClockBridge
noncomputable section
open RedshiftLWFormal

def uniform (L : ℕ) (r : ℝ) : RedshiftLWChi L := fun _ => ![(r:ℂ),0,0]

def historical (r v : ℝ) := redshiftLWB / 2 * v^2 - (r^2 - redshiftLWChi0^2)^2 / 4

/-- Restrict the historical full action only after specifying the clock family. -/
theorem radial_action (L : ℕ) [NeZero L] (r v : ℝ) :
    redshiftLWRootLagrangian 0 (uniform L r) 0 (uniform L v) =
      Fintype.card (RedshiftLWSite L) * historical r v := by
  have hw (i : RedshiftLWSite L) : redshiftLWComposite (uniform L r) 0 i = 0 := by
    funext j
    fin_cases j <;> simp [redshiftLWComposite,redshiftLWWedge]
  have area : redshiftLWAreaPotential (uniform L r) 0 = 0 := by
    unfold redshiftLWAreaPotential
    apply Finset.sum_eq_zero
    intro i _
    generalize redshiftLWDirectedC19 = ds
    induction ds with
    | nil => simp
    | cons b bs ih =>
      simp only [List.map_cons,List.sum_cons,hw]
      simp [redshiftLWC3NormSq,redshiftLWC3Sub]
  rw [redshiftLWRootLagrangian,redshiftLWRootPotential,area]
  simp [historical,redshiftLWRootKinetic,redshiftLWLocalPotential,redshiftLWRho,
    redshiftLWC3NormSq,uniform,Fin.sum_univ_three,Complex.normSq_apply]
  ring

def two (h p q r : ℝ) :=
  h * historical p ((q-p)/h) + h * historical q ((r-q)/h)

/-- Per-site discrete variation within the common-radius family. -/
theorem radial_update (h p q r : ℝ) (hh : h ≠ 0) :
    HasDerivAt (fun u => two h p u r) 0 q ↔
      r = 2*q - p + h^2 * redshiftLWClockForce q := by
  have hB : redshiftLWB = 1197 := B_from_geometry_value
  have h1 := (((hasDerivAt_id' q).sub_const p).div_const h).pow 2
  have h2 := (((hasDerivAt_id' q).const_sub r).div_const h).pow 2
  have h3 := (((hasDerivAt_id' q).pow 2).sub_const (redshiftLWChi0^2)).pow 2
  have hd := (((h1.const_mul (redshiftLWB / 2)).sub_const
    ((p^2-redshiftLWChi0^2)^2/4)).const_mul h).fun_add
      (((h2.const_mul (redshiftLWB / 2)).fun_sub (h3.div_const 4)).const_mul h)
  constructor
  · intro z
    have eq := hd.unique z
    unfold redshiftLWClockForce
    rw [hB] at eq ⊢
    norm_num [Pi.pow_apply] at eq
    field_simp at eq
    linarith
  · intro eq
    convert hd using 1
    · rfl
    rw [eq,redshiftLWClockForce,hB]
    norm_num [Pi.pow_apply]
    field_simp
    ring

/-- Uniform radial well in the unit-inertia v40.5 action. -/
def force (r : ℝ) := -(3*r*(r^2-19^2)^5 / 19^8)

theorem native_slope (r : ℝ) :
    HasDerivAt (fun x => LeanEinstein.V37Substrate.radialWell (x^2)) (-force r) r := by
  have hd := ((((hasDerivAt_id' r).pow 2).sub_const (19^2)).pow 6).div_const (4*19^8)
  convert hd using 1
  · rfl
  norm_num [force,Pi.pow_apply]
  ring

theorem flat :
    HasDerivAt force 0 19 ∧ 0 < redshiftLWClockLinearFrequencySquared := by
  refine ⟨?_,redshiftLW_stage02_native_clock.2⟩
  have h := ((((hasDerivAt_id' (19:ℝ)).const_mul 3).mul
    ((((hasDerivAt_id' (19:ℝ)).pow 2).sub_const (19^2)).pow 5)).div_const (19^8)).neg
  convert h using 1
  · rfl
  norm_num [Pi.pow_apply]

end
end ClockBridge
