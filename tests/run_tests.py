# Runs every test file through the parser and says if each one did what it should.
#
# Usage (from the project folder):  python tests/run_tests.py [path/to/python_parser].
#
# Every test file should parse with no errors, except bad_indentation_test.py
# That one is split into its sections (a section starts at a # comment line after a blank line, the first one is the header)
# and every section has to give an error on its own, so one section cant hide behind the error from another.

import os
import re
import shutil
import subprocess
import sys
import tempfile

testsDir = os.path.dirname(os.path.abspath(__file__))
projectDir = os.path.dirname(testsDir)

BAD_FILE = "bad_indentation_test.py"


def findParser():
    if len(sys.argv) > 1:
        return sys.argv[1]
    for name in ["python_parser", "python_parser.exe"]:
        path = os.path.join(projectDir, "build", name)
        if os.path.exists(path):
            return path
    print("Could not find build/python_parser, build first or pass the path as an argument")
    sys.exit(2)


def runParser(parser, path):
    result = subprocess.run([parser, path], capture_output=True, text=True)
    firstError = ""
    if result.stderr.strip():
        firstError = result.stderr.strip().splitlines()[0]
    return result.returncode, firstError


def main():
    parser = findParser()
    failures = 0

    # Every file that should parse clean.
    for name in sorted(os.listdir(testsDir)):
        if not name.endswith(".py") or name == BAD_FILE or name == "run_tests.py":
            continue
        code, error = runParser(parser, os.path.join(testsDir, name))
        if code == 0:
            print("PASS  " + name)
        else:
            failures += 1
            print("FAIL  " + name + "  (expected no errors)  " + error)

    # Each section of the bad file has to give an error.
    badPath = os.path.join(testsDir, BAD_FILE)
    with open(badPath) as f:
        sections = re.split(r"\n\n(?=#)", f.read())

    tmp = tempfile.mkdtemp()
    try:
        for i, section in enumerate(sections[1:], 1):
            title = section.splitlines()[0]
            path = os.path.join(tmp, "section" + str(i) + ".py")
            with open(path, "w") as f:
                f.write(section)
            code, error = runParser(parser, path)
            if code == 1:
                print("PASS  " + BAD_FILE + "  " + title + "  ->  " + error)
            else:
                failures += 1
                print("FAIL  " + BAD_FILE + "  " + title + "  (expected an error)")
    finally:
        shutil.rmtree(tmp)

    print()
    if failures == 0:
        print("All tests did what they should.")
        return 0
    print(str(failures) + " test(s) failed.")
    return 1


sys.exit(main())
