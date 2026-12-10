# comment tests
# every line in this file should parse with no errors

"""
Triple quoted block used as a multi line comment.
It can have "quotes", 'single quotes', and # signs inside.
"""

'''
Single quoted version
of the same thing
'''

x = 1  # comment after code
y = x + 2# no space before the comment

# comment between statements
z = 3

# strings with a # inside are still strings, not comments
s1 = "not # a comment"
s2 = 'also # not a comment'

# triple quoted strings can be assigned too
message = """line one
line two"""

# comments inside blocks
if x < y:  # comment after the colon
    # comment as the first line of the block
    a = 1
# comment at column 0 in the middle of a block
    b = 2
        # comment indented too far (ignored)
    """docstring inside a block"""
    c = 3

# comments in nested blocks
if x == 1:
    if y == 3:
        # deep comment
        d = 4
    # comment before a dedent
    e = 5
else:
    # comment in the else
    f = 6

#comment with no space
##double hash
# comment on the last line, no newline after it