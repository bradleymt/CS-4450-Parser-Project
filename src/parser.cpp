#include "parser.h"

#include <iostream>
#include <fstream>

using namespace std;
using namespace antlr4;

int parseFile(string fileName)
{
    ifstream file(fileName);
    if (!file.is_open())
    {
        cout << "Error: could not open file " << fileName << endl;
        return -1;
    }


    ANTLRInputStream input(file);
    IndentLexer lexer(&input);
    CommonTokenStream tokens(&lexer);
    PseudoPythonParser parser(&tokens);

    tree::ParseTree* tree = parser.program();

    // Break/continue outside of a loop. Our grammar lets them exist anywhere so it falls to the parser to find ones outside of loops. - Michael
    checkLoopControl(tree, &parser, false);

    int errors = lexer.getNumberOfSyntaxErrors() + lexer.getIndentErrors() + parser.getNumberOfSyntaxErrors();

    cout << "========== Parse Tree ==========" << endl;
    printTree(tree, &parser, 0);
    cout << endl;

    cout << "========== Parse Tree (LISP format) ==========" << endl;
    cout << tree->toStringTree(&parser) << endl;
    cout << endl;

    if (errors == 0)
    {
        cout << "Parsed " << fileName << " with no errors." << endl;
    }
    else
    {
        cout << "Found " << errors << " syntax error(s) in " << fileName << endl;
    }

    return errors;
}

// Break and continue are only allowed inside of a loop. This function walks the tree and reports any that aren't.
// insideLoop is true when in the body of a while/for. The else block of a loop does't count as inside it (like in Python).
// A loop inside the else block of another loop still counts though. - Michael
void checkLoopControl(tree::ParseTree* node, PseudoPythonParser* parser, bool insideLoop)
{
    if(dynamic_cast<PseudoPythonParser::BreakStatementContext*>(node) != nullptr || dynamic_cast<PseudoPythonParser::ContinueStatementContext*>(node) != nullptr)
    {
        if(!insideLoop)
        {
            ParserRuleContext* rule = dynamic_cast<ParserRuleContext*>(node);
            Token* keyword = rule->getStart();
            parser->notifyErrorListeners(keyword, "'" + keyword->getText() + "' outside loop", nullptr);
        }
        return;
    }

    bool isLoop = dynamic_cast<PseudoPythonParser::WhileStatementContext*>(node) != nullptr || dynamic_cast<PseudoPythonParser::ForStatementContext*>(node) != nullptr;

    bool inside = insideLoop;
    if(isLoop)
        inside = true;
    

    for(int i = 0; i < (int)node->children.size(); i++)
    {
        tree::ParseTree* child = node->children[i];

        // Reached the else of the loop, everything after is outside the loop (unless an outer loop is around it).
        tree::TerminalNode* leaf = dynamic_cast<tree::TerminalNode*>(child);
        if(isLoop && leaf != nullptr && leaf->getSymbol()->getType() == PseudoPythonParser::ELSE)
            inside = insideLoop;

        checkLoopControl(child, parser, inside);
    }
}
void printTree(tree::ParseTree* node, PseudoPythonParser* parser, int depth)
{
    for (int i = 0; i < depth; i++)
    {
        cout << "  ";
    }


    //leaf nodes are tokens, everything else is a rule
    tree::TerminalNode* leaf = dynamic_cast<tree::TerminalNode*>(node);

    if (leaf != nullptr)
    {
        int type = leaf->getSymbol()->getType();
        string typeName;
        if (type == Token::EOF)
        {
            typeName = "EOF";
        }
        else
        {
            typeName = string(parser->getVocabulary().getSymbolicName(type));
        }
        //INDENT/DEDENT have no real text so just show name
        if (type == PseudoPythonParser::INDENT || type == PseudoPythonParser::DEDENT)
        {
            cout << typeName << endl;
        }
        else
        {
            cout << typeName << ": " << cleanText(leaf->getText()) << endl;
        }
    }
    else
    {
        ParserRuleContext* rule = dynamic_cast<ParserRuleContext*>(node);
        cout << parser->getRuleNames()[rule->getRuleIndex()] << endl;


        for (int i = 0; i < (int)node->children.size(); i++)
        {
            printTree(node->children[i], parser, depth + 1);
        }
    }
}


//Newlines show up as \n instead of breaking the output
string cleanText(string text)
{
    string result = "";
    for (int i = 0; i < (int)text.length(); i++)
    {
        if (text[i] == '\n')
        {
            result += "\\n";
        }
        else if (text[i] == '\r')
        {
            result += "\\r";
        }
        else if (text[i] == '\t')
        {
            result += "\\t";
        }
        else
        {
            result += text[i];
        }
    }
    
    return result;
}
