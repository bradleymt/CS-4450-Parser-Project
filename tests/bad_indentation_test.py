#bad indentation, every section should give an error

#unexpected indent
x = 1
    y = 2

#unindent to a level that doesnt exist
if block:
        a = 1
    b = 2

#block with no indented body
if empty:
z = 4

#else with no if
else:
    w = 1

#elif indented deeper than its if
if a:
    v = 1
    elif b:
        v = 2

# While with no indented body.
while empty:
z = 5

# For with no indented body.
for i in items:
z = 6

# Loop body is only a comment, comments dont count so there is no body.
while a:
    # nothing here
z = 7

# Inner loop with no body, the next line is at the same indent as the loop.
for i in items:
    while a:
    v = 1

# Else under a loop indented deeper than the loop, so it ends up inside the body.
while a:
    v = 1
    else:
        v = 2

# Else under a loop that dedents to a level no block uses.
for i in items:
        v = 1
    else:
        v = 2

# Break outside of a loop.
break

# Continue outside of a loop, even inside an if.
if a:
    continue

# Break in the else of a loop, the else is not part of the loop.
while a:
    v = 1
else:
    break

# Loop with no body at the very end of the file.
for i in items:
