import C19Core.Extensions.Incident

/-! V40.5 only. Exact axial subspace with two transverse material components.
The symbol below collects all directed C19 weights. -/
namespace Carrier405
open LeanEinstein Stage1Native Stage1Native.SharedAction
noncomputable section
set_option maxHeartbeats 2000000

structure Cell where
  r : ℂ
  p : ℂ
  z : ℂ

abbrev Slice := ℤ → Cell

def lift (s : Slice) : State CubicSite where
  psi i := ![0, (s (i 0)).p, (s (i 0)).z]
  chi i := ![(s (i 0)).r, 0, 0]

def bond (f : ℤ → ℂ) (x : ℤ) := 6 * (2*f x - f (x+1) - f (x-1))
def material (a : Cell) := Complex.normSq a.p + Complex.normSq a.z
def total (a : Cell) := Complex.normSq a.r + material a
def load (a : Cell) := material a + 3*(Complex.normSq a.r-361)^5/19^8

def spring (s : Slice) (x : ℤ) := bond (fun j => (s j).r) x
def areaP (s : Slice) (x : ℤ) := bond (fun j => (s j).r * (s j).p) x
def areaZ (s : Slice) (x : ℤ) := bond (fun j => (s j).r * (s j).z) x

def step (h : ℝ) (o s : Slice) (x : ℤ) : Cell where
  r := 2*(s x).r - (o x).r - (h:ℂ)^2 * ((load (s x):ℂ)*(s x).r +
    2*spring s x + 2/361*(areaP s x * star (s x).p + areaZ s x * star (s x).z))
  p := 2*(s x).p - (o x).p - (h:ℂ)^2 * ((total (s x):ℂ)*(s x).p +
    2/361 * areaP s x * star (s x).r)
  z := 2*(s x).z - (o x).z - (h:ℂ)^2 * ((total (s x):ℂ)*(s x).z +
    2/361 * areaZ s x * star (s x).r)

theorem axial (f : ℤ → ℂ) (i : CubicSite) :
    scalarC19Laplacian infiniteGeometry (fun j => f (j 0)) i = bond f (i 0) := by
  norm_num [scalarC19Laplacian,infiniteGeometry,c19Coord,c19Weight,Fin.sum_univ_succ,bond,sub_eq_add_neg]
  ring

private theorem balance (p z r P Z R : ℂ) (A B C H : ℝ) (u v : C3) :
    c3RealPair ![0, -(H:ℂ)*((A+B:ℝ)*p + 2/361*P*star r),
      -(H:ℂ)*((A+B:ℝ)*z + 2/361*Z*star r)] u +
    c3RealPair ![-(H:ℂ)*(((B+C:ℝ):ℂ)*r + 2*R + 2/361*(P*star p + Z*star z)),0,0] v +
    H * ((A+B)*c3RealPair ![0,p,z] u + B*c3RealPair ![r,0,0] v +
      2/361*c3RealPair ![P,Z,0] (c3Add (wedge v ![0,p,z]) (wedge ![r,0,0] u)) +
      2*c3RealPair ![R,0,0] v + C*c3RealPair ![r,0,0] v) = 0 := by
  simp [c3RealPair,Fin.sum_univ_three,wedge,c3Add,Complex.mul_re,Complex.mul_im]
  ring

theorem native_step (h : ℝ) (o s : Slice) :
    EulerStepForSitePotential (Stage1.incidentPotential infiniteGeometry) 1 h
      (lift o) (lift s) (lift (step h o s)) := by
  intro i u v
  let q := lift s
  let x := i 0
  have hd := v37_site_slope 19 q i u v
  dsimp only at hd
  have well := (((density_line_hasDerivAt (q.chi i) v).sub_const (19^2)).pow 6).div_const (4*19^8)
  have line : c3Line (q.chi i) v 0 = q.chi i := by funext j; simp [c3Line,c3Add,c3ScaleReal]
  rw [line] at well
  simp_rw [← Stage1.incident_is_native]
  refine ⟨_, hd.fun_add well, ?_⟩
  have W : (fun l => scalarC19Laplacian infiniteGeometry
      (fun j => wedge (q.chi j) (q.psi j) l) i) = ![areaP s x,areaZ s x,0] := by
    funext j
    fin_cases j
    · simpa [q,lift,wedge,areaP,x] using axial (fun j => (s j).r * (s j).p) i
    · simpa [q,lift,wedge,areaZ,x] using axial (fun j => (s j).r * (s j).z) i
    · simp [q,lift,wedge,scalarC19Laplacian]
  have R : (fun l => scalarC19Laplacian infiniteGeometry (fun j => q.chi j l) i) =
      ![spring s x,0,0] := by
    funext j
    fin_cases j
    · exact axial (fun j => (s j).r) i
    all_goals simp [q,lift,scalarC19Laplacian]
  have pr : density (q.psi i) = material (s x) := by simp [q,lift,density,Fin.sum_univ_three,material,x]
  have cr : density (q.chi i) = Complex.normSq (s x).r := by simp [q,lift,density,Fin.sum_univ_three,x]
  rw [spring_empty_force_pair,W,R,pr,cr,one_mul]
  let a := s x
  let b := 3*(Complex.normSq a.r-361)^5/19^8
  have ps : (fun j => (lift (step h o s)).psi i j - 2*(lift s).psi i j + (lift o).psi i j) =
      ![0, -((h^2:ℝ):ℂ)*((total a:ℂ)*a.p + 2/361*areaP s x*star a.r),
        -((h^2:ℝ):ℂ)*((total a:ℂ)*a.z + 2/361*areaZ s x*star a.r)] := by
    funext j; fin_cases j <;> simp [lift,step,a,x] <;> ring
  have cs : (fun j => (lift (step h o s)).chi i j - 2*(lift s).chi i j + (lift o).chi i j) =
      ![-((h^2:ℝ):ℂ)*((load a:ℂ)*a.r + 2*spring s x +
        2/361*(areaP s x*star a.p + areaZ s x*star a.z)),0,0] := by
    funext j; fin_cases j <;> simp [lift,step,a,x]; ring
  rw [ps,cs]
  have e := balance a.p a.z a.r (areaP s x) (areaZ s x) (spring s x)
    (Complex.normSq a.r) (material a) b (h^2) u v
  change _ + _ + _ = 0
  dsimp only [q,lift,total,load,a,b,x] at *
  norm_num at e ⊢
  linear_combination e

def history (h : ℝ) (o s : Slice) : ℕ → Slice
  | 0 => o
  | 1 => s
  | n+2 => step h (history h o s n) (history h o s (n+1))

theorem free (h : ℝ) (o s : Slice) :
    Stage1.FreelyEvolves h (fun n => lift (history h o s n)) := by
  intro n
  exact native_step h _ _

end
end Carrier405
