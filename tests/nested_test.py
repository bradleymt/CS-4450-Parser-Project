# Nested structure tests. -Michael
# Every line in this file should parse with no errors.

n = 5
items = [1, 2, 3]
total = 0
found = False

# Break, continue, pass on their own.
while n > 0:
    n -= 1
    if n == 3:
        continue
    if n == 1:
        break
    pass

# Pass lets a block be empty.
if n > 100:
    pass
elif n > 50:
    pass
else:
    pass

while found:
    pass

for i in items:
    pass
else:
    pass

# Loops inside if-statements.
if n < 10:
    for i in range(3):
        total += i

if n == 0:
    while total > 0:
        total -= 1
else:
    for i in range(1, 4):
        total += i

if n == 1:
    total = 1
elif n == 2:
    while total < 10:
        total += 2
elif n == 3:
    for i in range(0, 10, 2):
        total += i
else:
    total = 0

# If-statements inside loops.
for i in range(10):
    if i % 2 == 0:
        total += i

while total < 100:
    if total > 50:
        total += 1
    else:
        total += 10

for i in items:
    if i == 1:
        continue
    if i == 3:
        break
    total += i

# If/elif/else chains inside loops.
for i in range(10):
    if i < 3:
        total += 1
    elif i < 6:
        total += 2
    elif i < 9:
        total += 3
    else:
        total += 4

while n < 20:
    n += 1
    if n % 15 == 0:
        total = 15
    elif n % 5 == 0:
        total = 5
    elif n % 3 == 0:
        total = 3
    else:
        pass

# Chain with a loop in each branch.
for i in range(4):
    if i == 0:
        for j in range(2):
            total += j
    elif i == 1:
        while total > 0:
            total -= 1
    else:
        for j in items:
            if j > i:
                break

# Loops inside loops.
for i in range(3):
    for j in range(3):
        total += i * j

while n > 0:
    for i in items:
        total += i
    n -= 1

for i in range(3):
    n = i
    while n > 0:
        n -= 1
        total += 1
    total += 100

# 3 levels.
for i in range(2):
    for j in range(2):
        for k in range(2):
            total += i + j + k

# 4 levels, mixed.
for i in range(2):
    while n < 5:
        for j in items:
            if j == i:
                found = True
                break
        n += 1

# 6 levels, all four kinds, with something at every level.
for a in range(2):
    total += 1
    while total < 20:
        total += 2
        if total % 2 == 0:
            for b in range(3):
                total += b
                if b == 1:
                    while found:
                        found = False
                        pass

# one line closing several blocks.
# 4 blocks close at once, back to column 0.
for a in range(2):
    for b in range(2):
        if a == b:
            while found:
                found = False
done1 = 1

# 3 of 4 close, lands in the middle (inside the first for).
for a in range(2):
    for b in range(2):
        if a == b:
            while found:
                found = False
    mid = 1

# Each step closes a different number of blocks.
for a in range(2):
    for b in range(2):
        for c in range(2):
            total += 1
        total += 2
    total += 3
total += 4

# Dedent straight into an elif / else of an outer if.
if n == 1:
    for a in range(2):
        for b in range(2):
            total += 1
elif n == 2:
    while found:
        if total > 3:
            found = False
else:
    for a in items:
        while n > 0:
            n -= 1

# Dedent straight into the else of a loop.
for a in range(2):
    for b in range(2):
        if a == b:
            break
else:
    total = 0

while n > 0:
    while total > 0:
        total -= 1
else:
    n = 0

# Loops with else nested in loops with else.
for a in range(3):
    for b in range(3):
        if a == b:
            break
    else:
        total += 1
else:
    total += 2

# File ends while still deep inside blocks.
for a in range(2):
    for b in range(2):
        if a == b:
            while found:
                for c in items:
                    if c > 1:
                        total += c
                    else:
                        pass
