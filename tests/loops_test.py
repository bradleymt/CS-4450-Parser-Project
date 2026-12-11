# Loop tests -Cole
# every line in this file should parse with no errors

# ---- while loops ----

# simple condition
while x > 0:
    x -= 1

# condition with and/or/not
while x < 10 and not done:
    x += 1
    total = total + x

# parenthesized condition
while (a or b) and c != 0:
    c -= 1

# a plain name or boolean as the condition
while running:
    count += 1
while True:
    y = y * 2

# while with else
while n > 1:
    n = n / 2
else:
    finished = True

# ---- for loops: each kind of thing after 'in' ----

# a list
for item in [1, 2, 3]:
    total += item

# an empty list and a list with mixed values
for v in []:
    v = 0
for v in [1, "two", 3.0, [4, 5],]:
    last = v

# a variable name
for name in names:
    count += 1

# a string (double and single quoted)
for ch in "hello":
    letters += 1
for ch in 'abc':
    letters += 1

# ---- range with 1, 2, and 3 arguments ----
for i in range(10):
    total += i

for i in range(1, 10):
    total += i

for i in range(10, 0, -2):
    total -= i

# trailing comma in the call
for i in range(1, 4,):
    total += i

# expressions as arguments
for i in range(n + 1):
    total += i * i
for i in range(start, end - 1, step * 2):
    total += i

# other calls after 'in'
for line in lines():
    count += 1

# ---- for with else ----
for i in range(5):
    x = i
else:
    x = -1

for ch in word:
    letters += 1
else:
    done = True

# ---- function calls as values ----
size = len(items)
n = range(3)
y = max(a, b + 1, 3) * 2
z = f()
w = g([1, 2], "s")
flag = len(items) > 0 and not empty

# ---- loops inside if, if inside loops ----
if ready:
    for i in range(3):
        x += i
else:
    while x > 0:
        x -= 1

for i in range(10):
    if i % 2 == 0:
        evens += 1
    elif i == 5:
        five = True
    else:
        odds += 1

# loop inside loop, closing both blocks at once
for i in range(3):
    for j in range(3):
        total += i * j
while a < b:
    a += 1

# function call on its own line, like print
for i in range(3):
    print(i)
print("done", total)
