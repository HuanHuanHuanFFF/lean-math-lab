#!/usr/bin/env python3
"""Clean source replay of the named 2027-01-02 modules and private-in-run imports.
Usage: from root of a matching mathlib checkout, lake env python3 PATH/TO/this.py
[--sources run-directory] [--lean /pinned/bin/lean] [--targets ...].
No existing project-local .olean is used. Prebuilt locked Mathlib is needed."""
from argparse import ArgumentParser
from pathlib import Path
import os,re,shutil,subprocess,tempfile
TARGETS="""AffinePascalCarry BinarySectorPeak CircuitBlowup BinaryPascalShell BoundedCarryExcursion BulkWindow CubicAuxiliaryJets CubicOppositeSextic CubicExactBinaryEnd CubicBinaryAnnulus CubicUnitSuffix CubicMinusUnit CubicFourthContact CubicTwoUnitJets CubicFifthContact CubicUnitPhase CubicUnitPhasePass CubicBoundedGaps CubicSmoothFlags CubicCentralOriginal CubicCentralSextic CubicDyadicShelves CubicPhaseShelf CubicJetHexagon CubicOrderCap CubicRationalCorridors DyadicPascalTube FixedRowMixture HammingBallCubic HammingQuartic LagSemigroup LagSpectrumInverse MixedRadixCrown PascalCarryMass PascalColorWindows PascalDensityIsland PascalDensityIslandTransfer PascalDensitySpectrum PascalPositiveKernel PascalGlobalCovariance PascalJointLaw PascalRareFiber PascalTraceFiber PascalMidTrace PascalTraceCubes PascalMinimumLaw PascalRankGap PascalMergedHoles PascalExtremeTrace PascalTraceBoundary PascalPathLaw PascalLocalDepthMix PascalRationalRay PascalRayPressure PascalRayVariance PascalReflection PascalRowLaw PascalShellGrid PascalSlidingBoxes PascalWindowCoupling PascalThreeFiveAtoms PascalThreeRowCrown PointwisePascalTransfer QuinaryEnvelope PositiveCostCut ScaledPascalWindows SparsePascalSurvival TakagiPinnedMargins TakagiThreeCertificate ThirdDepthRetention ThirdRareDigits""".split()
STANDARD={"propext","Quot.sound","Classical.choice"}
def main():
    ap=ArgumentParser();ap.add_argument("--sources",type=Path,default=Path(__file__).resolve().parent.parent)
    ap.add_argument("--lean",default=shutil.which("lean") or "lean");ap.add_argument("--targets",nargs="*",default=TARGETS)
    a=ap.parse_args();src=a.sources.resolve()
    # Fail closed on unexpected source dependencies instead of using prior project products.
    print(subprocess.check_output([a.lean,"--version"],text=True).strip(),flush=True)
    inherited=[Path(s).resolve() for s in os.environ.get("LEAN_PATH","").split(os.pathsep) if s]
    lib=[p for p in inherited if p.is_dir() and (p/("Mathlib")).is_dir() or
         p.is_dir() and p.name=="lean" and ".lake" in p.parts and "packages" in p.parts]
    if not any((p/"Mathlib").is_dir() for p in lib):raise SystemExit("Missing locked built Mathlib on LEAN_PATH.")
    def loc(n):
        choices=[p for p in (src/(n+".lean"),src/"lean"/(n+".lean")) if p.is_file()]
        if len(choices)!=1:raise RuntimeError("missing or ambiguous local source "+n)
        return choices[0]
    seen=set();active=set();counts=[0,0,0]
    with tempfile.TemporaryDirectory(prefix="windmill-clean-") as temp:
        out=Path(temp);env=dict(os.environ,LEAN_PATH=os.pathsep.join(map(str,[out,*lib])))
        def visit(n):
            if n in seen:return
            if n in active:raise RuntimeError("cyclic local import "+n)
            active.add(n);p=loc(n);s=p.read_text()
            for im in re.findall(r"(?m)^(?:public\s+)?import\s+(\S+)",s):
                if not im.startswith(("Mathlib.","Lean.","Std.","Init.")):
                    loc(im)
                    visit(im)
            dst=out/p.name;shutil.copyfile(p,dst)
            opts=["-Dlinter.unusedVariables=false"] if p.parent==src/"lean" else []  # Old imports contain unused binder names; do not suppress proof/sorry warnings.
            proc=subprocess.run([a.lean,*opts,"--root="+str(out),"-o",str(out/(n+".olean")),str(dst)],
                                env=env,cwd=out,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
            if proc.returncode or re.search(r"(?m)\b(error|warning):",proc.stdout):raise RuntimeError(n+"\n"+proc.stdout)
            audits=re.findall(r"depends on axioms:\s*\[([^\]]*)\]",proc.stdout)
            free=proc.stdout.count("does not depend on any axioms")
            for row in audits:
                ax={z.strip() for z in row.split(",") if z.strip()}
                if ax-STANDARD:raise RuntimeError("unexpected axiom "+str(ax))
                counts[2]+=int(ax==STANDARD)
            expected=len(re.findall(r"(?m)^#print axioms\b",s))
            if len(audits)+free!=expected:raise RuntimeError(f"unrecognized audit output {n}: "+proc.stdout)
            counts[0]+=1;counts[1]+=expected
            print(n,expected,flush=True);active.remove(n);seen.add(n)
        for n in a.targets:visit(n)
    print("Compiled modules:",counts[0],"#print axioms:",counts[1],"all three standard:",counts[2],flush=True)
if __name__=="__main__":main()
