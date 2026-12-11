#!/usr/bin/env python3
"""Run every test on the RTL simulator, compare each commit log with the ISS
reference log, and print a summary table. Exit code 0 only if all tests pass
and every log matches."""
import argparse
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--vvp", required=True)
    ap.add_argument("--tests", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--timeout", default="500000")
    ap.add_argument("--vvpbin", default="vvp")
    a = ap.parse_args()

    names = [l.strip() for l in open(os.path.join(a.tests, "tests.txt")) if l.strip()]
    failures = 0
    print("%-28s %-10s %-10s %s" % ("test", "result", "trace", "cycles / note"))
    print("-" * 72)
    for name in names:
        log = os.path.join(a.out, name + ".rtl.log")
        p = subprocess.run(
            [a.vvpbin, "-n", a.vvp, "+hex=" + os.path.join(a.tests, name + ".hex"),
             "+trace=" + log, "+timeout=" + a.timeout],
            capture_output=True, text=True)
        out = p.stdout.strip().splitlines()
        status = next((l for l in out if l.startswith(("PASS", "FAIL", "TIMEOUT"))), "NO RESULT")
        asserts = [l for l in out if l.startswith("ASSERTION")]
        result = status.split()[0]
        d = subprocess.run(
            [sys.executable, os.path.join(HERE, "tracediff.py"),
             os.path.join(a.tests, name + ".iss.log"), log,
             "--dump", os.path.join(a.tests, name + ".dump")],
            capture_output=True, text=True)
        trace = "match" if d.returncode == 0 else "MISMATCH"
        note = status[len(result):].strip()
        if asserts:
            note += "  [%d assertion(s)]" % len(asserts)
        ok = result == "PASS" and d.returncode == 0 and not asserts
        failures += not ok
        print("%-28s %-10s %-10s %s" % (name, result, trace, note))
        if not ok and d.returncode != 0:
            print("\n".join("    " + l for l in d.stdout.splitlines()[:30]))
    print("-" * 72)
    print("%d/%d tests passed with matching traces" % (len(names) - failures, len(names)))
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
