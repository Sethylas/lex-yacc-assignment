/*  flex  file for lexical analyser for PLUS-TIMES-POWER expressions,
    which involve simple arithmetic for nonnegative integers
    with addition, multiplication and powers.
    Graham Farr, Monash University
    Initially, copied from the Wikipedia page for  lex, then modified over time.
    Last updated:   5 September 2024
*/
    
/*** Definition section ***/

%{
/* C code to be copied verbatim */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <complex.h>
#undef  I
void yyerror(char *);
#include "quant.h"
#include "y.tab.h"
%}


%%
    /*** Rules section ***/

            /* yytext is a string containing the matched text. */

    /* Nonnegative integers ...  */

(0|[1-9][0-9]*)   {
/*
            printf("Token: NUMBER;  Lexeme: %s\n", yytext);
*/
            yylval.num = atof(yytext);
            return  NUMBER;
        }

(I|H|X|Y|Z|S|T|CNOT|TOF)   {
/*
            printf("Token: %s; Lexeme: %s\n", yytext, yytext);
*/
            yylval.str = strdup(yytext);
            if (strcmp(yytext, "I") == 0)         return  I;
            else if (strcmp(yytext, "H") == 0)    return  H;
            else if (strcmp(yytext, "X") == 0)    return  X;
            else if (strcmp(yytext, "Y") == 0)    return  Y;
            else if (strcmp(yytext, "Z") == 0)    return  Z;
            else if (strcmp(yytext, "S") == 0)    return  S;
            else if (strcmp(yytext, "T") == 0)    return  T;
            else if (strcmp(yytext, "CNOT") == 0) return  CNOT;
            else if (strcmp(yytext, "TOF") == 0)  return  TOF;
        }


    /*  Kronecker product symbol, treated as the 
        sole lexeme associated with the token KRONPROD. 
    */

"(x)"   {
/*
             printf("Token: KRONPOD; Lexeme: %s\n", yytext);
*/
             yylval.str = strdup(yytext);
             return  KRONPOD;
        }


k0   {
             yylval.str = strdup(yytext);
             return  KET0;     
        }      


k1   {
             yylval.str = strdup(yytext);
             return  KET1;     
        } 


Measure   {
             yylval.str = strdup(yytext);
             return  MEASURE;            
        } 


[*^(),]  {
/*
             printf("Token and Lexeme: %s\n", yytext);
*/
             return  *yytext;
        }


\n      {
/*
             printf("Token and Lexeme: <newline>\n");
*/
             return  *yytext;
        }


[ \t]   {    }     /*  skip whitespace  */


.       {
           yyerror("invalid character");
/*
           printf("Invalid character.\n");
*/
        }
     /*  will match any single character that does not match
         any of the above patterns
     */


%%
    /*** C Code section ***/

void yyerror(char *s) {
      fprintf(stderr, "line %d: yytext = %s.  Error msg: %s.\n", yylineno, yytext, s);
}


int yywrap(void) {
   return 1;
}


/*  comment out the function  main()  if using  lex  with  yacc   */
/*
int main(void) {
    yylex();
    return 0;
}
*/
