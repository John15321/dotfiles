#!/usr/bin/env python3
"""Count code lines (no blanks, no comments) at one or more git revisions.

Usage: count-code-lines.py [--ext .go] [--comment //] REV [REV...]
Splits production and test files (*_test.go, test_*.py, *.test.ts, tests/).
"""
import argparse
import re
import subprocess


def is_test(path):
    name = path.rsplit("/", 1)[-1]
    return ("_test." in name or name.startswith("test_") or ".test." in name
            or ".spec." in name or "/tests/" in "/" + path)


def code_lines(text, comment):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S) if comment == "//" else text
    return sum(1 for line in text.splitlines()
               if line.strip() and not line.strip().startswith(comment))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--ext", default=".go")
    parser.add_argument("--comment", default="//")
    parser.add_argument("revs", nargs="+")
    args = parser.parse_args()
    print(f"{'revision':<24}{'production':>12}{'tests':>10}")
    for rev in args.revs:
        files = subprocess.run(["git", "ls-tree", "-r", "--name-only", rev],
                               capture_output=True, text=True, check=True).stdout.split()
        totals = {False: 0, True: 0}
        for path in (f for f in files if f.endswith(args.ext)):
            text = subprocess.run(["git", "show", f"{rev}:{path}"],
                                  capture_output=True, text=True, check=True).stdout
            totals[is_test(path)] += code_lines(text, args.comment)
        print(f"{rev:<24}{totals[False]:>12}{totals[True]:>10}")


if __name__ == "__main__":
    main()
