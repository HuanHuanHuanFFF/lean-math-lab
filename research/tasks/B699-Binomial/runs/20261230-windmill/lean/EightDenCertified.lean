import EightResidues
import EightBound

namespace Windmill699

/-- A hypothetical failure at i=8 with j∣n has n/j at most 11,163,600;
all residue hypotheses have been checked by the kernel. -/
theorem eight_reciprocal_den_certified {n j b : ℕ} (hj : 8<j) (hh : j≤n/2)
    (hn : n=b*j) (hbad : ¬Good n 8 j) : b≤11163600 := by
  have h2 : 2≤b := by
    by_contra! h
    interval_cases b <;> simp_all <;> omega
  exact reciprocal_eight_den hj (by omega) h2 hn hbad cover_eight_table

#print axioms eight_reciprocal_den_certified

end Windmill699
