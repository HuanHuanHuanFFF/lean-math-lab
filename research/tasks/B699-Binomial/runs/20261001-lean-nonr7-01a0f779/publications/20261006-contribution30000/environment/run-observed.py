"""Run one owned command and sample its Windows process tree and physical memory.

Windows Job Objects cap committed memory for the owned process tree. A sampled
RSS watchdog is separate: it can briefly overshoot between samples. Only the
job created by this launcher is terminated/closed; unrelated processes are not.
"""
from __future__ import annotations

import ctypes
from ctypes import wintypes
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import time
import re
import shutil

kernel = ctypes.WinDLL("kernel32", use_last_error=True)
psapi = ctypes.WinDLL("psapi", use_last_error=True)


class ProcessEntry(ctypes.Structure):
    _fields_ = [("dwSize", wintypes.DWORD), ("cntUsage", wintypes.DWORD),
                ("th32ProcessID", wintypes.DWORD), ("th32DefaultHeapID", ctypes.c_size_t),
                ("th32ModuleID", wintypes.DWORD), ("cntThreads", wintypes.DWORD),
                ("th32ParentProcessID", wintypes.DWORD), ("pcPriClassBase", wintypes.LONG),
                ("dwFlags", wintypes.DWORD), ("szExeFile", wintypes.WCHAR * 260)]


class MemoryCounters(ctypes.Structure):
    _fields_ = [("cb", wintypes.DWORD), ("PageFaultCount", wintypes.DWORD)] + [
        (name, ctypes.c_size_t) for name in (
            "PeakWorkingSetSize", "WorkingSetSize", "QuotaPeakPagedPoolUsage",
            "QuotaPagedPoolUsage", "QuotaPeakNonPagedPoolUsage", "QuotaNonPagedPoolUsage",
            "PagefileUsage", "PeakPagefileUsage", "PrivateUsage")]


class MemoryStatus(ctypes.Structure):
    _fields_ = [("dwLength", wintypes.DWORD), ("dwMemoryLoad", wintypes.DWORD)] + [
        (name, ctypes.c_ulonglong) for name in (
            "ullTotalPhys", "ullAvailPhys", "ullTotalPageFile", "ullAvailPageFile",
            "ullTotalVirtual", "ullAvailVirtual", "ullAvailExtendedVirtual")]


kernel.CreateToolhelp32Snapshot.restype = wintypes.HANDLE
kernel.Process32FirstW.argtypes = [wintypes.HANDLE, ctypes.POINTER(ProcessEntry)]
kernel.Process32NextW.argtypes = [wintypes.HANDLE, ctypes.POINTER(ProcessEntry)]
kernel.OpenProcess.restype = wintypes.HANDLE
kernel.OpenProcess.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
kernel.CloseHandle.argtypes = [wintypes.HANDLE]
psapi.GetProcessMemoryInfo.argtypes = [wintypes.HANDLE, ctypes.POINTER(MemoryCounters), wintypes.DWORD]


class BasicLimits(ctypes.Structure):
    _fields_ = [("PerProcessUserTimeLimit", ctypes.c_longlong),
                ("PerJobUserTimeLimit", ctypes.c_longlong), ("LimitFlags", wintypes.DWORD),
                ("MinimumWorkingSetSize", ctypes.c_size_t), ("MaximumWorkingSetSize", ctypes.c_size_t),
                ("ActiveProcessLimit", wintypes.DWORD), ("Affinity", ctypes.c_size_t),
                ("PriorityClass", wintypes.DWORD), ("SchedulingClass", wintypes.DWORD)]


class ExtendedLimits(ctypes.Structure):
    _fields_ = [("BasicLimitInformation", BasicLimits), ("IoInfo", ctypes.c_ulonglong * 6),
                ("ProcessMemoryLimit", ctypes.c_size_t), ("JobMemoryLimit", ctypes.c_size_t),
                ("PeakProcessMemoryUsed", ctypes.c_size_t), ("PeakJobMemoryUsed", ctypes.c_size_t)]


class ThreadEntry(ctypes.Structure):
    _fields_ = [("dwSize", wintypes.DWORD), ("cntUsage", wintypes.DWORD),
                ("th32ThreadID", wintypes.DWORD), ("th32OwnerProcessID", wintypes.DWORD),
                ("tpBasePri", wintypes.LONG), ("tpDeltaPri", wintypes.LONG), ("dwFlags", wintypes.DWORD)]


kernel.CreateJobObjectW.restype = wintypes.HANDLE
kernel.CreateJobObjectW.argtypes = [ctypes.c_void_p, wintypes.LPCWSTR]
kernel.SetInformationJobObject.argtypes = [wintypes.HANDLE, ctypes.c_int, ctypes.c_void_p, wintypes.DWORD]
kernel.QueryInformationJobObject.argtypes = [wintypes.HANDLE, ctypes.c_int, ctypes.c_void_p,
                                            wintypes.DWORD, ctypes.POINTER(wintypes.DWORD)]
kernel.AssignProcessToJobObject.argtypes = [wintypes.HANDLE, wintypes.HANDLE]
kernel.TerminateJobObject.argtypes = [wintypes.HANDLE, wintypes.UINT]
kernel.Thread32First.argtypes = [wintypes.HANDLE, ctypes.POINTER(ThreadEntry)]
kernel.Thread32Next.argtypes = [wintypes.HANDLE, ctypes.POINTER(ThreadEntry)]
kernel.OpenThread.restype = wintypes.HANDLE
kernel.OpenThread.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
kernel.ResumeThread.argtypes = [wintypes.HANDLE]
kernel.ResumeThread.restype = wintypes.DWORD


def resume_owned_process(pid: int) -> None:
    snapshot = kernel.CreateToolhelp32Snapshot(4, 0)
    entry = ThreadEntry()
    entry.dwSize = ctypes.sizeof(entry)
    ok = kernel.Thread32First(snapshot, ctypes.byref(entry))
    resumed = 0
    try:
        while ok:
            if entry.th32OwnerProcessID == pid:
                handle = kernel.OpenThread(2, False, entry.th32ThreadID)
                if not handle:
                    raise ctypes.WinError(ctypes.get_last_error())
                try:
                    if kernel.ResumeThread(handle) == 0xFFFFFFFF:
                        raise ctypes.WinError(ctypes.get_last_error())
                    resumed += 1
                finally:
                    kernel.CloseHandle(handle)
            ok = kernel.Thread32Next(snapshot, ctypes.byref(entry))
    finally:
        kernel.CloseHandle(snapshot)
    if resumed != 1:
        raise RuntimeError(f"expected one suspended initial thread; found {resumed}")


def memory_option(command: list[str]) -> int | None:
    value = None
    for index, argument in enumerate(command):
        match = re.fullmatch(r"(?:--memory=|-M)([1-9][0-9]*)", argument)
        if match:
            value = int(match.group(1))
        elif argument in ("--memory", "-M") and index + 1 < len(command):
            if re.fullmatch(r"[1-9][0-9]*", command[index + 1]):
                value = int(command[index + 1])
    return value


def sample(root: int) -> tuple[list[dict], int | None]:
    snapshot = kernel.CreateToolhelp32Snapshot(2, 0)
    entries = []
    entry = ProcessEntry()
    entry.dwSize = ctypes.sizeof(entry)
    ok = kernel.Process32FirstW(snapshot, ctypes.byref(entry))
    while ok:
        entries.append((entry.th32ProcessID, entry.th32ParentProcessID, entry.szExeFile))
        ok = kernel.Process32NextW(snapshot, ctypes.byref(entry))
    kernel.CloseHandle(snapshot)
    ids = {root}
    while True:
        new = ids | {pid for pid, parent, _ in entries if parent in ids}
        if new == ids:
            break
        ids = new
    processes = []
    for pid, _, name in entries:
        if pid not in ids:
            continue
        handle = kernel.OpenProcess(0x0400 | 0x0010, False, pid)
        if not handle:
            processes.append({"pid": pid, "name": name, "memoryQuery": "unavailable"})
            continue
        memory = MemoryCounters()
        memory.cb = ctypes.sizeof(memory)
        success = psapi.GetProcessMemoryInfo(handle, ctypes.byref(memory), memory.cb)
        kernel.CloseHandle(handle)
        processes.append({"pid": pid, "name": name,
                          "workingSetBytes": memory.WorkingSetSize if success else None,
                          "peakWorkingSetBytes": memory.PeakWorkingSetSize if success else None})
    status = MemoryStatus()
    status.dwLength = ctypes.sizeof(status)
    success = kernel.GlobalMemoryStatusEx(ctypes.byref(status))
    return processes, status.ullAvailPhys if success else None


def main() -> None:
    cwd, logfile, receiptfile = map(Path, sys.argv[1:4])
    command = sys.argv[4:]
    managed_mb = memory_option(command)
    is_lean = Path(command[0]).name.lower() in {"lean", "lean.exe"} or (
        Path(command[0]).name.lower() in {"lake", "lake.exe"} and "lean" in command)
    requested_mb = int(os.environ.get("B699_JOB_MEMORY_MB", managed_mb or 0))
    rss_mb = int(os.environ.get("B699_RSS_LIMIT_MB", requested_mb))
    sources = []
    for value in command:
        if not value.endswith('.lean'):
            continue
        source = Path(value)
        if not source.is_absolute():
            source = cwd / source
        if source.is_file():
            sources.append({"path": str(source.resolve()), "bytes": source.stat().st_size,
                            "sha256Before": hashlib.sha256(source.read_bytes()).hexdigest()})
    logfile.parent.mkdir(parents=True, exist_ok=True)
    receiptfile.parent.mkdir(parents=True, exist_ok=True)
    observed_at = datetime.now(timezone.utc).isoformat()
    start = time.monotonic()
    _, available_before = sample(-1)
    precheck = {"availablePhysicalBytes": available_before,
                "freeDiskBytes": shutil.disk_usage(cwd).free,
                "cpuEnvironmentCount": os.environ.get("NUMBER_OF_PROCESSORS"),
                "cpuQuota": "not measured on Windows; not inferred from host core count"}
    peak = 0
    minimum_available = None
    peak_sample = []
    samples = 0
    process = None
    job = None
    enforcement = "unavailable"
    reason = None
    job_peak = 0
    exit_code = 125
    limits = ExtendedLimits()
    try:
        if requested_mb <= 0 or rss_mb <= 0:
            raise RuntimeError("explicit positive B699_JOB_MEMORY_MB or actual Lean -M/--memory is required")
        if is_lean and (managed_mb is None or managed_mb > requested_mb):
            raise RuntimeError("Lean requires its actual -M/--memory argument, no larger than the job cap")
        reserve_mb = int(os.environ.get("B699_RESERVE_MEMORY_MB", "256"))
        if available_before is None or available_before < (rss_mb + reserve_mb) * 1024 * 1024:
            raise RuntimeError("physical-memory precheck lacks requested RSS budget plus reserve")
        job = kernel.CreateJobObjectW(None, None)
        if not job:
            raise ctypes.WinError(ctypes.get_last_error())
        limits.BasicLimitInformation.LimitFlags = 0x0200 | 0x2000
        limits.JobMemoryLimit = requested_mb * 1024 * 1024
        if not kernel.SetInformationJobObject(job, 9, ctypes.byref(limits), ctypes.sizeof(limits)):
            raise ctypes.WinError(ctypes.get_last_error())
        with logfile.open("wb") as stream:
            process = subprocess.Popen(command, cwd=cwd, stdout=stream, stderr=subprocess.STDOUT,
                                       env=os.environ.copy(),
                                       creationflags=subprocess.CREATE_NO_WINDOW | 0x00000004)
            if not kernel.AssignProcessToJobObject(job, wintypes.HANDLE(int(process._handle))):
                raise ctypes.WinError(ctypes.get_last_error())
            enforcement = "windows-job-object"
            resume_owned_process(process.pid)
            while process.poll() is None:
                processes, available = sample(process.pid)
                total = sum(p.get("workingSetBytes") or 0 for p in processes)
                if total > peak:
                    peak, peak_sample = total, processes
                if available is not None:
                    minimum_available = available if minimum_available is None else min(minimum_available, available)
                samples += 1
                if total > rss_mb * 1024 * 1024:
                    reason = "sampled process-tree RSS limit exceeded"
                elif available is not None and available < reserve_mb * 1024 * 1024:
                    reason = "available physical memory fell below reserve"
                if reason:
                    kernel.TerminateJobObject(job, 125)
                    break
                time.sleep(0.1)
            process.wait(timeout=5)
            exit_code = 125 if reason else process.returncode
    except Exception as error:
        reason = f"resource-guard-failed-closed: {error}"
        if process is not None and process.poll() is None:
            if job and enforcement == "windows-job-object":
                kernel.TerminateJobObject(job, 125)
            else:
                # This is only the freshly created suspended child, before any
                # source executes. It is never an external worker's PID.
                process.kill()
            process.wait(timeout=5)
        logfile.write_text(reason + "\n", encoding="utf-8")
    finally:
        if job:
            info = ExtendedLimits()
            if kernel.QueryInformationJobObject(job, 9, ctypes.byref(info), ctypes.sizeof(info), None):
                job_peak = info.PeakJobMemoryUsed
            # KILL_ON_JOB_CLOSE covers any still-running owned descendants.
            kernel.CloseHandle(job)
    for source in sources:
        source["sha256After"] = hashlib.sha256(Path(source["path"]).read_bytes()).hexdigest()
    unchanged = all(source["sha256Before"] == source["sha256After"] for source in sources)
    receipt = {"observedAt": observed_at, "command": command, "cwd": str(cwd.resolve()),
               "exitCode": exit_code, "elapsedSeconds": time.monotonic() - start,
               "sampleIntervalSeconds": 0.1, "samples": samples,
               "peakObservedProcessTreeWorkingSetBytes": peak,
               "peakSample": peak_sample, "minimumAvailablePhysicalBytes": minimum_available,
               "precheck": precheck, "actualLeanMemoryOptionMiB": managed_mb,
               "hardMemoryEnforcement": enforcement,
               "jobMemoryLimitBytes": requested_mb * 1024 * 1024,
               "peakJobCommittedBytes": job_peak,
               "rssWatchdogLimitBytes": rss_mb * 1024 * 1024,
               "rssLimitIsSampledNotHard": True, "guardReason": reason,
               "cleanupScope": "only this launcher's job and its created descendants",
               "log": str(logfile.resolve()), "sources": sources, "sourceUnchanged": unchanged}
    receiptfile.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({key: receipt[key] for key in (
        "exitCode", "elapsedSeconds", "peakObservedProcessTreeWorkingSetBytes",
        "minimumAvailablePhysicalBytes")}))
    sys.exit(exit_code if unchanged else 125)


if __name__ == "__main__":
    main()
