//Division of roles:
//Arithmetic - Michael
//Assignment - Cole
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

//Indented block of statements, used by if/elif/else (and loops later)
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
    | NAME
    | '(' expression ')'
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
