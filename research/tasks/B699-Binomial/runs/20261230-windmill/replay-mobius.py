#!/usr/bin/env python3
"""Offline replay, apart from optional upstream download / mathlib binary cache.
Run in the locked mathlib checkout under 'lake env'; see the accompanying note.
Never executes files from the downloaded archive; extracts .lean sources only.
"""
import argparse, concurrent.futures, hashlib, io, os, pathlib, re, subprocess, tarfile, urllib.request
from tempfile import TemporaryDirectory

MATLIB = "0df444a360eaa60ab8c11dca51a86af692955474"
NATIVE = "6f5097d228fb09b4efa6f109ace6523107104753"
SHA256 = "dc4e0fc891e44935427a77c205df5d4ec65dc6a3bb67304e70fe5847b239988b"
TARGET = "CircuitAttains"
LOCAL = pathlib.Path(__file__).resolve().parent
PAT = re.compile(r"^(?:public\s+)?(?:meta\s+)?import\s+([A-Za-z0-9_'.]+)", re.M)

def checked(cmd, **kw):
    return subprocess.run(cmd, check=True, text=True, **kw)

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--archive", type=pathlib.Path, help="pinned codeload .tar.gz for offline replay")
    p.add_argument("--cache", action="store_true", help="fetch upstream official mathlib .oleans")
    p.add_argument("--jobs", type=int, default=2)
    a = p.parse_args()
    head = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
    if head != MATLIB or not pathlib.Path("Mathlib").is_dir():
        raise SystemExit(f"Run in mathlib checkout at {MATLIB} (found {head})")
    version = subprocess.check_output(["lean", "--version"], text=True).strip()
    if "version 4.33.1," not in version:
        raise SystemExit(f"wrong Lean: {version}")
    print(version, flush=True)
    raw = a.archive.read_bytes() if a.archive else urllib.request.urlopen(
        "https://codeload.github.com/apnelson1/Matroid/tar.gz/"+NATIVE, timeout=60).read()
    if hashlib.sha256(raw).hexdigest() != SHA256:
        raise SystemExit("Native source archive digest mismatch")
    with TemporaryDirectory(prefix="windmill-lattice-") as t:
        tmp = pathlib.Path(t)
        native = tmp/"upstream"; out = tmp/"olean"; out.mkdir()
        with tarfile.open(fileobj=io.BytesIO(raw),mode="r:gz") as tar:
            prefix = "Matroid-"+NATIVE+"/"
            for member in tar:
                if not member.isfile() or not member.name.startswith(prefix+"Matroid/"):
                    continue
                rel = member.name[len(prefix):]
                if not re.fullmatch(r"[A-Za-z0-9_'/]+\.lean", rel):
                    continue
                dst=native/rel; dst.parent.mkdir(parents=True,exist_ok=True)
                dst.write_bytes(tar.extractfile(member).read())
        deps = {}; inputs={}; lib=set()
        def visit(mod):
            if mod in deps: return
            is_nat = mod.startswith("Matroid.")
            root = native if is_nat else LOCAL
            path = root / (mod.replace(".","/")+".lean")
            src=path.read_text()
            mods=set(PAT.findall(src))
            lib.update(m for m in mods if m.startswith("Mathlib."))
            dep={m for m in mods if m.startswith("Matroid.") or (LOCAL/(m+".lean")).is_file()}
            deps[mod]=dep
            inputs[mod]=(root,path)
            for d in dep: visit(d)
        visit(TARGET)
        if a.cache:
            checked(["lake","exe","cache","get",*sorted(lib)])
        env=dict(os.environ)
        env["LEAN_PATH"]=str(out)+os.pathsep+env.get("LEAN_PATH","")
        def build(mod):
            root,src=inputs[mod]
            dest=out/(mod.replace(".","/")+".olean")
            dest.parent.mkdir(parents=True,exist_ok=True)
            result = subprocess.run(["lean","-DautoImplicit=false","-Dbackward.privateInPublic=true",
                               "--root="+str(root),"-o",str(dest),str(src)],
                               text=True,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
            if result.returncode:
                raise RuntimeError(mod+"\n"+result.stdout)
            return result.stdout
        done=set(); audits=0
        with concurrent.futures.ThreadPoolExecutor(max_workers=max(1,a.jobs)) as pool:
            while len(done)<len(deps):
                layer=sorted(m for m,d in deps.items() if m not in done and d<=done)
                if not layer: raise RuntimeError("cyclic import graph")
                queued={pool.submit(build,m):m for m in layer}
                for fut in concurrent.futures.as_completed(queued):
                    m=queued[fut]; log=fut.result()
                    if not m.startswith("Matroid."):
                        # Discard all upstream prebuilds. Check the transitive axiom lists
                        # printed by the kernel for the original target and its local lemmas.
                        lines=[v for v in log.splitlines() if "depends on axioms" in v]
                        if m == TARGET and not any("sharp_rank_bound" in v for v in lines):
                            raise RuntimeError("final theorem audit not found")
                        for v in lines:
                            names=set(v.rsplit("[",1)[-1].rstrip("]").split(", "))
                            if not names <= {"propext","Quot.sound","Classical.choice"}:
                                raise RuntimeError("unexpected axiom: "+v)
                        if "warning:" in log: raise RuntimeError(log)
                        print(log,end="",flush=True); audits+=len(lines)
                    done.add(m)
        print(f"OK: {len(done)} modules, including {sum(m.startswith('Matroid.') for m in done)} "
              f"external modules compiled from source; {audits} local transitive axiom audits.")
if __name__ == "__main__": main()