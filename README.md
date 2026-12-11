# CS 4450 Python Parser

This is a very good python parser. - Bradley
I would even say it's the best one ever made. - Michael

A parser for a subset of Python 3, written as an ANTLR 4 grammar with a C++ driver.
It reads a `.py` file, builds a parse tree, prints it, and reports any syntax errors.

## Demo
<!-- TODO: make a really awesome video -->
Video: Nada

## Team
| Member | Work |
|---|---|
| Bradley Thornton | Data types, lists, parser setup (CMake, C++ driver, tree printing), indentation (`IndentLexer`), comments, README |
| Michael Bergen | Arithmetic operators and unary minus, conditions (comparisons, `and`/`or`/`not`), `break`/`continue`/`pass` and the check for `break`/`continue` outside a loop, nesting tests, Deliverable 2 and 3 test files, test runner (`run_tests.py`) |
| Cole Bircher | Assignment operators, if/elif/else statements, indentation tests, `while`/`for` loops, function calls (`range`), loop tests |

## Supported Features

### Deliverable 1
- Arithmetic operators: `+ - * / %`, with normal precedence (`*` `/` `%` before `+` `-`), parentheses, and unary minus (`-x`, `5 - -2`)
- Assignment operators: `= += -= *= /=`
- Data types: integers, floats (`1.5`, `5.`, `.5`), strings (single, double, and triple quoted), `True`/`False`, variable names
- Lists, including empty, nested, and trailing comma lists (`[1, [2, 3],]`)

### Deliverable 2
- `if` / `elif` / `else` blocks, with any number of `elif`s and an optional `else`
- Comparison operators: `< <= > >= == !=`, including chained comparisons like `a < b < c`
- Logical operators: `and`, `or`, `not`
- Python's precedence is followed: `or` is lowest, then `and`, then `not`, then comparisons, then arithmetic. So `not a < b or c` means `(not (a < b)) or c`

### Deliverable 3
- `while` loops: `while condition:` followed by a block, with an optional `else:` block (Python runs it when the loop ends without a `break`)
- `for` loops: `for name in iterable:` followed by a block, with optional `else:` block. After `in` can come a list (`[1, 2, 3]`), a variable name, a string, or a function call such as `range(...)`
- Function calls: `name(arguments)`, where the arguments are values separated by commas. This is mainly for `range(10)`, `range(1, 10)` and `range(10, 0, -2)`, but calls work anywhere a value can go (`n = len(items) + 1`) and thir own line (`print(x)`)
- `break`, `continue`, and `pass` statements. Using `break` or `continue` outside a loop is reported as an error (`'break' outside loop`), the same as in Python. The `else` block of a loop doesn't count as inside the loop
- Nested structures: any block can hold any statement, including other blocks, to any depth
- Comments:
  - `#` comments on their own line or after code
  - Triple quoted strings (`"""..."""` or `'''...'''`) on their own line, which Python programmers use as multi line comments. These show up in the tree as a `docstring` statement
  - A `#` inside a string is part of the string, not a comment

## How It Works

**Grammar.** Main file is `grammar/PseudoPython.g4`. ANTLR turns into a C++ lexer and parser when project is built. The expression rules are from lowest to highest precedence (`condition` -> `orExpression` -> `andExpression` -> `notExpression` -> `comparison` -> `expression` -> `term` -> `unary` -> `factor`), so the shape of the tree matches the order in which things are evaluated.

**Indentation.** Python uses indentation to indicate blocks, but the grammar does not consider spaces and tabs, so the parser can't see them. `src/IndentLexer.cpp` sits between the lexer and the parser to handle this. A stack of indent levels tracks the blocks it's inside. When a line is indented more than the current block, it adds an `INDENT` token, and when a line is indented less, it adds one `DEDENT` token. Kind of like `{` and `}` in other languages, so a block in our grammar is just:

```
block : NEWLINE INDENT statement+ DEDENT ;
```

`IndentLexer` also:
- Drops blank lines and comment only lines, so they don't end a statement or change the indent
- Adds a `NEWLINE` at the end of the file if the last line doesn't have one
- Closes any blocks still open at the end of the file
- Reports an error if a line dedents to a level that doesn't match any open block

**Comments.** `#` comments are ignored by the lexer. The newline after a comment isn't part of it, so `x = 1  # note` still ends the statement normally. Triple quoted strings are lexed as a `STRING` (they can go over multiple lines) and a string alone on a line is allowed as a statement, as it is in Python.

## Requirements

### Environment
Built and tested on Windows 11 with MinGW (MSYS2 UCRT64). It should also work on Linux or macOS with g++ or clang, using `-G "Unix Makefiles"` instead of `-G "MinGW Makefiles"`.

### Tools and versions
| Tool | Version required | Version tested | Used for |
|---|---|---|---|
| Java (JDK or JRE) | 11 or newer | OpenJDK 21.0.4 | running the ANTLR tool to generate parser |
| CMake | 3.16 or newer | 4.1.1 | build setup |
| C++ compiler | C++17 support | g++ 14.1.0 (MSYS2 UCRT64) | compiling the parser |
| Make | any | GNU Make 4.4.1 (`mingw32-make`) | running the build |
| ANTLR tool and C++ runtime | exactly 4.13.2 | 4.13.2 | grammar to C++ code, and the library the parser links to |

No need to install ANTLR. CMake downloads 4.13.2 jar and C++ runtime during the first build, so all that is needed is an internet connection.

### Setup (Windows)
1. Install Java 11 or newer (for example [Eclipse Temurin](https://adoptium.net/)) and check that `java -version` works in terminal.
2. Install [CMake](https://cmake.org/download/) and check that `cmake --version` works.
3. Install [MSYS2](https://www.msys2.org/), open the "MSYS2 UCRT64" terminal, and install the compiler and make:
   ```
   pacman -S mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-make
   ```
4. Add `C:\msys64\ucrt64\bin` to your Windows `PATH` so `g++` and `mingw32-make` work from any terminal.
5. Clone this repository:
   ```
   git clone https://github.com/bradleymt/CS-4450-Parser-Project.git
   cd CS-4450-Parser-Project
   ```

## Building
From the project folder:

```
cmake -S . -B build -G "MinGW Makefiles"
cmake --build build
```

First build downloads ANTLR 4.13.2 jar and C++ runtime. If `grammar/PseudoPython.g4` gets changed, run `cmake --build build` again to rerun ANTLR.

If you already have the ANTLR jar you can use:
`cmake -S . -B build -G "MinGW Makefiles" -DANTLR_JAR=C:/path/to/antlr-4.13.2-complete.jar`
(has to be 4.13.2 to match runtime)

## Running

```
build/python_parser tests/project_deliverable_3.py
```

It prints the parse tree two ways:
- An indented version, one node per line
- The one line LISP version that ANTLR makes

At the end it says whether there were syntax errors. The exit code is 0 if the file parsed with no errors and 1 if it had errors.

### Example
Input:
```python
if x > 2:
    x -= 1  # count down
```

Output (LISP format, comment is skipped):
```
(program (statement (compoundStatement (ifStatement if (condition (orExpression (andExpression (notExpression (comparison (expression (term (unary (factor x)))) (comparisonOperator >) (expression (term (unary (factor 2))))))))) : (block \n <INDENT> (statement (simpleStatement (assignment x (assignmentOperator -=) (value (condition (orExpression (andExpression (notExpression (comparison (expression (term (unary (factor 1)))))))))))) \n) <DEDENT>)))) <EOF>)

Parsed example.py with no errors.
```

Errors point to the line and column:
```
line 10:4 indent doesn't line up with any block above it
line 14:0 missing INDENT at 'z'
line 2:0 'break' outside loop
```

### Running the tests
To run every test file at once (needs Python 3):

```
python tests/run_tests.py
```

It prints `PASS` or `FAIL` for each file. Every file should parse with no errors, except `bad_indentation_test.py`, which is split into its sections and each section has to give an error on its own.

## Files
- `grammar/PseudoPython.g4` - the grammar (lexer and parser rules)
- `src/main.cpp` - reads the file name from the command line
- `src/parser.cpp`, `src/parser.h` - runs the lexer and parser and prints the tree
- `src/IndentLexer.cpp`, `src/IndentLexer.h` - wraps the ANTLR lexer to make INDENT/DEDENT tokens from indentation and skip blank lines
- `CMakeLists.txt` - build setup, downloads ANTLR and runs it on the grammar

### Tests
All of these should parse with no errors except `bad_indentation_test.py`.
- `tests/project_deliverable_1.py` - test file for deliverable 1
- `tests/project_deliverable_2.py` - test file for deliverable 2
- `tests/project_deliverable_3.py` - test file for deliverable 3
- `tests/arithmetic_test.py` - all five operators, precedence, left associativity, unary minus
- `tests/assignment_test.py` - all five assignment operators with different values
- `tests/datatypes_test.py` - each data type
- `tests/lists_test.py` - empty, nested, mixed, and trailing comma lists
- `tests/conditions_test.py` - comparisons, and/or/not, precedence, parentheses
- `tests/indentation_test.py` - nested if/elif/else blocks, multi level dedents, tabs, blank/comment lines in blocks
- `tests/loops_test.py` - `while` and `for` loops, each kind of value after `in`, `range` with 1, 2 and 3 arguments, loops with `else`, function calls on their own line
- `tests/nested_test.py` - loops and ifs nested inside each other in every combination, deep nesting, closing several blocks at once, `break`/`continue`/`pass`
- `tests/comments_test.py` - `#` comments in different places, triple quoted comments, `#` inside strings
- `tests/bad_indentation_test.py` - every section should give an error (bad indentation, missing loop bodies, `break`/`continue` outside a loop)
- `tests/run_tests.py` - runs all of the above and checks each one did what it should