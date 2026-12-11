//Division of roles:
//Arithmetic - Michael
//Assignment - Cole
//Loops and function calls - Cole
//Data Types and Parser Integration - Bradley

grammar PseudoPython;

//INDENT and DEDENT are made by src/IndentLexer.cpp, not by a lexer rule
//IndentLexer also drops blank/coment only lines and adds a NEWLINE at the end of the file if missing
tokens { INDENT, DEDENT }

//Main program
program
    : statement* EOF
    ;


//Statements
//simple statements end with a newline, compound ones end with their block
statement
    : simpleStatement NEWLINE
    | compoundStatement
    ;

// Added break, continue, and pass as simple statements. - Michael
simpleStatement
    : assignment
    | docstring
    | breakStatement
    |continueStatement
    | passStatement
    | functionCall  //a call on its own line, like print(x)
    ;

// Break and continue only make sense inside of a loop. The check will happen in paser.cpp's checkLoopControl. - Michael
breakStatement
    : BREAK
    ;

continueStatement
    : CONTINUE
    ;

// Pass is so a block can be empty. - Michael
passStatement
    : PASS
    ;

//A string on its own line, a """ triple quoted """ block used as a multi line comment. Python allows this (just doesnt do anything)
docstring
    : STRING
    ;

compoundStatement
    : ifStatement
    | whileStatement
    | forStatement
    ;

//If statements, with any number of elifs and an optional else
//ex:  if x > 1:
//         y = 1
//     elif x < 0:
//         y = 2
//     else:
//         y = 3
ifStatement
    : IF condition COLON block (ELIF condition COLON block)* (ELSE COLON block)?
    ;

//While loops, with an optional else like Python (runs when the loop ends without a break)
//ex:  while x > 0:
//         x -= 1
//     else:
//         done = True
whileStatement
    : WHILE condition COLON block (ELSE COLON block)?
    ;

//For loops, also with an optional else
//ex:  for i in range(10):
//         total += i
forStatement
    : FOR NAME IN iterable COLON block (ELSE COLON block)?
    ;

//What can go after 'in': a list, a function call like range(...), a variable, or a string
//functionCall is listed before NAME so range(10) isn't read as just the name range
iterable
    : list
    | functionCall
    | NAME
    | STRING
    ;

//Indented block of statements, used by if/elif/else and loops
block
    : NEWLINE INDENT statement+ DEDENT
    ;

//Assignment
assignment
    : NAME assignmentOperator value
    ;

//Assignment operators
assignmentOperator
    : '='
    | '+='
    | '-='
    | '*='
    | '/='
    ;


//Values can be assigned
// Changed from expression to condition since condition goes down to expression, so plain math still works
// but now also lets flag = a < b and not c parse without if statement. -Michael
value
    : condition
    | list
    ;

// Conditions
// Lowest to highest precedence: or, and, not, and comparison.
condition
    : orExpression
    ;

orExpression
    : andExpression (OR andExpression)*
    ;

andExpression
    : notExpression (AND notExpression)*
    ;

notExpression
    : NOT notExpression
    | comparison
    ;

// Chained like python (a < b < c), or a parenthesized condition like (not flag).
comparison
    : expression (comparisonOperator expression)*
    | '(' condition ')'
    ;

comparisonOperator
    : LT
    | LE
    | GT
    | GE
    | EQ
    | NE
    ;


//Arithmetic expressions
expression
    : term
    | expression '+' term
    | expression '-' term
    ;

// Switched from factor to unary so leading '-'s parse. -Michael
term
    : unary
    | term '*' unary
    | term '/' unary
    | term '%' unary
    ;

// Unary sign, so -5, -x, and 5 - -2 work. -Michael
unary
    : '-' unary
    | '+' unary
    | factor
    ;

//Individual values
factor
    : INTEGER
    | FLOAT
    | STRING
    | BOOLEAN
    | functionCall
    | NAME
    | '(' expression ')'
    ;

//Function calls, mainly so range(...) works. ex: range(10), range(1, 10), range(10, 0, -2), f()
functionCall
    : NAME '(' arguments? ')'
    ;

//Values separated by commas (trailing comma allowed, like Python and lists)
arguments
    : value (',' value)* ','?
    ;

//Lists
//ex: [1, 2, 3] or [] (trailing comma supported like in python)
list
    : '[' listValues? ']'
    ;

listValues
    : value (',' value)* ','?
    ;


//Tokens
//named so the tree shows ASSIGN, PLUS, etc instead of T__0
ASSIGN        : '=' ;
PLUS_ASSIGN   : '+=' ;
MINUS_ASSIGN  : '-=' ;
TIMES_ASSIGN  : '*=' ;
DIVIDE_ASSIGN : '/=' ;

PLUS   : '+' ;
MINUS  : '-' ;
TIMES  : '*' ;
DIVIDE : '/' ;
MODULO : '%' ;

// Comparison operators.
LT : '<' ;
LE : '<=' ;
GT : '>' ;
GE : '>=' ;
EQ : '==' ;
NE : '!=' ;

LPAREN   : '(' ;
RPAREN   : ')' ;
LBRACKET : '[' ;
RBRACKET : ']' ;
COMMA    : ',' ;

//Blocks
COLON    : ':' ;


//Data types
//BOOLEAN has to be above NAME or True/False get read as names
BOOLEAN
    : 'True'
    | 'False'
    ;

// Keywords for if statements, above NAME so they aren't read as names.
IF   : 'if' ;
ELIF : 'elif' ;
ELSE : 'else' ;

// Keywords for loops, above NAME so they aren't read as names.
WHILE : 'while' ;
FOR   : 'for' ;
IN    : 'in' ;

// Keywords for break/continue/pass, above NAME so they aren't read as names.
BREAK    : 'break' ;
CONTINUE : 'continue' ;
PASS     : 'pass' ;

// Keywords for conditions.
AND : 'and' ;
OR : 'or' ;
NOT : 'not' ;

FLOAT
    : [0-9]+ '.' [0-9]*
    | '.' [0-9]+
    ;

INTEGER
    : [0-9]+
    ;

//single or double quotes, \ escapes a quote
//triple quotes can go over multiple lines, .*? stops at first closing """ (antlr picks longest match, so """ isnt read as "" then ")

STRING
    : '"""' .*? '"""'
    | '\'\'\'' .*? '\'\'\''
    | '"' ( '\\' . | ~["\\\r\n] )* '"'
    | '\'' ( '\\' . | ~['\\\r\n] )* '\''
    ;

NAME
    : [a-zA-Z_][a-zA-Z_0-9]*
    ;


//Newlines and whitespace
//\r? so windows line endings work
NEWLINE
    : '\r'? '\n'
    ;

WS
    : [ \t]+ -> skip
    ;

//# to the end of line, newline isnt part of the comment, so a comment after code still ends the statement, lines with only a comment are dropped by IndentLexer so they dont change indentation
COMMENT
    : '#' ~[\r\n]* -> skip
    ;
