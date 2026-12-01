/*  yacc  file for PLUS-TIMES-POWER expressions, for copying and then
    modification (of the copy) to make a calculator for quantum
    expressions.
    It already contains C functions for use by that calculator.
    Graham Farr, Monash University
    Last updated:  13 Sept 2026
*/

        /*   declarations   */


%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <math.h>
#include <complex.h>
#undef  I
#include <limits.h>
#include "quant.h"
int yylex(void);
void yyerror(char *);
int yydebug=0;   /*  set to 1 if using with yacc's debug/verbose flags   */
int  printMatrix(Matrix x);
Matrix  errorMatrix();
Matrix  identity();
Matrix  had();
Matrix  pauliX();
Matrix  pauliY();
Matrix  pauliZ();
Matrix  phaseS();
Matrix  piOn8T();
Matrix  cNot();
Matrix  toffoli();
Matrix  productMxMx(Matrix a, Matrix b);
Matrix  kroneckerProductMx(Matrix a, Matrix b);
Matrix  powerMx(Matrix a, int n);
Matrix  kroneckerPowerMx(Matrix a, int n);
int  printRegister(Register x);
Register  errorRegister();
Register  ket0();
Register  ket1();
Register  productMxReg(Matrix a, Register v);
Register  kroneckerProductReg(Register v, Register w);
Register  kroneckerPowerReg(Register v, int n);
Register  measureQubitSeeded(Register v, int q, long int seed);
Register  measureQubit(Register v, int q);
Register  measure(Register v);
%}

%union {
    int  iValue;
    char *str;
    Matrix  qmx;
    Register  qreg;
    double num;
};

%token  <num>  NUMBER
%token  <str>  I
%token  <str>  H
%token  <str>  X
%token  <str>  Y 
%token  <str>  Z 
%token  <str>  S 
%token  <str>  T 
%token  <str>  CNOT 
%token  <str>  TOF 
%token  <str>  KRONPOD
%token  <str>  KET0
%token  <str>  KET1
%token  <str>  MEASURE

%left KRONPOD
%left '*'
%left '^'

%type  <iValue>  start
%type  <qmx>  line
%type  <qreg>  reg

%start  start


%%       /*   rules section   */



start    :    line  '\n'       { printMatrix($1); }
         |    start  line  '\n'          { printMatrix($2); }
         |    reg '\n'       { printRegister($1); }      
         |    start reg '\n'       { printRegister($2); } 
         ;


/*  Use  line  as the Start symbol from your Problem 2 grammar, so that
    you can enter multiple expressions in separate lines without restarting
    your parser.
*/

line     :    I                       { $$ = identity(); }
         |    H                       { $$ = had(); }
         |    X                       { $$ = pauliX(); } 
         |    Y                       { $$ = pauliY(); }
         |    Z                       { $$ = pauliZ(); } 
         |    S                       { $$ = phaseS(); } 
         |    T                       { $$ = piOn8T(); } 
         |    CNOT                    { $$ = cNot(); }  
         |    TOF                     { $$ = toffoli(); }   
         |    '(' line ')'            { $$ = $2; } 
         |    line '*' line           { $$ = productMxMx($1, $3); }
         |    line KRONPOD line       { $$ = kroneckerProductMx($1, $3); }
         |    line '^' NUMBER         { $$ = powerMx($1, (int) $3); }
         |    line '^' KRONPOD NUMBER { $$ = kroneckerPowerMx($1, (int) $4); }
         ;


/*  reg is the start symbol for QREG. It is similar to line, but produces a 
    register, which is a vector, rather than a matrix. 
*/

reg      :    KET0                                      { $$ = ket0(); }
         |    KET1                                      { $$ = ket1(); }
         |    '(' reg ')'                               { $$ = $2; }
         |    reg KRONPOD reg                           { $$ = kroneckerProductReg($1, $3); }
         |    reg '^' KRONPOD NUMBER                    { $$ = kroneckerPowerReg($1, (int) $4); }
         |    line '*' reg                              { $$ = productMxReg($1, $3); }
         |    MEASURE '(' reg ',' NUMBER ')'            { $$ = measureQubit($3, (int) $5);  }
         |    MEASURE '(' reg ',' NUMBER ',' NUMBER ')' { $$ = measureQubitSeeded($3, (int) $5, (long int) $7);  }
         |    MEASURE '(' reg ')'                       { $$ = measure($3);  }
         ;


%%      /*   programs   */
        /*  Do not modify this section.  (See 3rd list item, p10.)   */


int  printMatrix(Matrix a)
/*  print the matrix  a  */
{
  int  printfReturnValue;
  int  sumPrintfReturnValue = 0;
  int  minPrintfReturnValue = INT_MAX;
  int  n = 1<<a.dim;
  double complex  aij;
  double  aijRe;
  double  aijIm;

  if  (a.dim == -1)
  {
    return  printf("Undefined matrix product used.\n");
  }

  printfReturnValue = printf("%dx%d matrix:\n", n, n);
  sumPrintfReturnValue += printfReturnValue;
  minPrintfReturnValue = (printfReturnValue < minPrintfReturnValue ?
                          printfReturnValue : minPrintfReturnValue);
  for  (int i=0; i<n; i++)
  {
    for  (int j=0; j<n; j++)
    {
      aij = a.mx[i][j];
      aijRe = creal(aij);
      aijIm = cimag(aij);
      if  (aijRe == 0)
      {
        if  (aijIm == 0)
        {
          printfReturnValue = printf("   0.0000        ");
        }
        else if  (aijIm > 0)
        {
          printfReturnValue = printf("   0.0000+%6.4lfi", aijIm);
        }
        else   /*  aijIm < 0  */
        {
          printfReturnValue = printf("   0.0000%7.4lfi", aijIm);
        }
      }
      else   /*  aijRe != 0  */
      {
        if  (aijIm == 0)
        {
          printfReturnValue = printf("  %7.4lf        ", aijRe);
        }
        else if  (aijIm > 0)
        {
          printfReturnValue = printf("  %7.4lf+%6.4lfi", aijRe, aijIm);
        }
        else   /*  aijIm < 0  */
        {
          printfReturnValue = printf("  %7.4lf%7.4lfi", aijRe, aijIm);
        }
      }
      sumPrintfReturnValue += printfReturnValue;
      minPrintfReturnValue = (printfReturnValue < minPrintfReturnValue ?
                              printfReturnValue : minPrintfReturnValue);
    }
    printfReturnValue = printf("\n");
    sumPrintfReturnValue += printfReturnValue;
    minPrintfReturnValue = (printfReturnValue < minPrintfReturnValue ?
                            printfReturnValue : minPrintfReturnValue);
  }
  if  (minPrintfReturnValue < 0)
  {
    return  minPrintfReturnValue;
  }
  else
  {
    return  sumPrintfReturnValue;
  }
}


Matrix  errorMatrix()
/*  returns the error matrix, which has dimension -1 and no entries
*/
{
  Matrix  c;

  c.dim = -1;
  c.mx = NULL;

  return  c;
}


Matrix  identity()
/*  returns the 2x2 identity matrix ((1 0) (0 1))
*/
{
  Matrix  id;
  double complex  idmx[2][2] = {
                        { 1.0,  0.0 },
                        { 0.0,  1.0 }
                      };

  id.dim = 1;
  id.mx = malloc(2*sizeof(double complex*));
  id.mx[0] = malloc(2*sizeof(double complex));
  id.mx[1] = malloc(2*sizeof(double complex));
  id.mx[0][0] = idmx[0][0];
  id.mx[0][1] = idmx[0][1];
  id.mx[1][0] = idmx[1][0];
  id.mx[1][1] = idmx[1][1];

  return  id;
}


Matrix  had()
/*  returns the 2x2 Hadamard matrix (1/sqrt(2)) * ((1 1) (1 -1))
*/
{
  Matrix  h;
  double complex  hmx[2][2] = {
                        { 1./sqrt(2),  1./sqrt(2) },
                        { 1./sqrt(2), -1./sqrt(2) }
                      };

  h.dim = 1;
  h.mx = malloc(2*sizeof(double complex*));
  h.mx[0] = malloc(2*sizeof(double complex));
  h.mx[1] = malloc(2*sizeof(double complex));
  h.mx[0][0] = hmx[0][0];
  h.mx[0][1] = hmx[0][1];
  h.mx[1][0] = hmx[1][0];
  h.mx[1][1] = hmx[1][1];

  return  h;
}


Matrix  pauliX()
/*  returns the 2x2 Pauli X matrix ((0 1) (1 0))
*/
{
  Matrix  x;
  double complex  xmx[2][2] = {
                        { 0.0,  1.0 },
                        { 1.0,  0.0 }
                      };

  x.dim = 1;
  x.mx = malloc(2*sizeof(double complex*));
  x.mx[0] = malloc(2*sizeof(double complex));
  x.mx[1] = malloc(2*sizeof(double complex));
  x.mx[0][0] = xmx[0][0];
  x.mx[0][1] = xmx[0][1];
  x.mx[1][0] = xmx[1][0];
  x.mx[1][1] = xmx[1][1];

  return  x;
}


Matrix  pauliY()
/*  returns the 2x2 Pauli Y matrix ((0 -i) (i 0))
*/
{
  Matrix  y;
  double complex  ymx[2][2] = {
                        { 0.0,        -_Complex_I },
                        { _Complex_I,  0.0 }
                      };

  y.dim = 1;
  y.mx = malloc(2*sizeof(double complex*));
  y.mx[0] = malloc(2*sizeof(double complex));
  y.mx[1] = malloc(2*sizeof(double complex));
  y.mx[0][0] = ymx[0][0];
  y.mx[0][1] = ymx[0][1];
  y.mx[1][0] = ymx[1][0];
  y.mx[1][1] = ymx[1][1];

  return  y;
}


Matrix  pauliZ()
/*  returns the 2x2 Pauli Z matrix ((1 0) (0 -1))
*/
{
  Matrix  z;
  double complex  zmx[2][2] = {
                        { 1.0,  0.0 },
                        { 0.0, -1.0 }
                      };

  z.dim = 1;
  z.mx = malloc(2*sizeof(double complex*));
  z.mx[0] = malloc(2*sizeof(double complex));
  z.mx[1] = malloc(2*sizeof(double complex));
  z.mx[0][0] = zmx[0][0];
  z.mx[0][1] = zmx[0][1];
  z.mx[1][0] = zmx[1][0];
  z.mx[1][1] = zmx[1][1];

  return  z;
}


Matrix  phaseS()
/*  returns the 2x2 phase shift matrix S = ((1 0) (0 i))
*/
{
  Matrix  s;
  double complex  smx[2][2] = {
                        { 1.0,    0.0 },
                        { 0.0,    _Complex_I }
                      };

  s.dim = 1;
  s.mx = malloc(2*sizeof(double complex*));
  s.mx[0] = malloc(2*sizeof(double complex));
  s.mx[1] = malloc(2*sizeof(double complex));
  s.mx[0][0] = smx[0][0];
  s.mx[0][1] = smx[0][1];
  s.mx[1][0] = smx[1][0];
  s.mx[1][1] = smx[1][1];

  return  s;
}


Matrix  piOn8T()
/*  returns the 2x2 "pi/8" matrix T = ((1 0) (0 exp(i pi/4)))
*/
{
  Matrix  t;
  double complex  tmx[2][2] = {
                        { 1.0,    0.0 },
                        { 0.0,    1./sqrt(2)+_Complex_I/sqrt(2) }
                      };

  t.dim = 1;
  t.mx = malloc(2*sizeof(double complex*));
  t.mx[0] = malloc(2*sizeof(double complex));
  t.mx[1] = malloc(2*sizeof(double complex));
  t.mx[0][0] = tmx[0][0];
  t.mx[0][1] = tmx[0][1];
  t.mx[1][0] = tmx[1][0];
  t.mx[1][1] = tmx[1][1];

  return  t;
}


Matrix  cNot()
/*  returns the 4x4 matrix of the CNOT gate
*/
{
  Matrix  c;
  double complex  cmx[4][4] =
      { {1.0, 0.0, 0.0, 0.0},
        {0.0, 1.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 1.0},
        {0.0, 0.0, 1.0, 0.0},
      };

  c.dim = 2;
  c.mx = malloc(4*sizeof(double complex*));
  for  (int i=0; i<4; i++)
  {
    c.mx[i] = malloc(4*sizeof(double complex));
    for  (int j=0; j<4; j++)
    {
      c.mx[i][j] = cmx[i][j];
    }
  }

  return  c;
}



Matrix  toffoli()
/*  returns the 8x8 matrix of the Toffoli gate
*/
{
  Matrix  t;
  double complex  tmx[8][8] =
      { {1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0}
      };

  t.dim = 3;
  t.mx = malloc(8*sizeof(double complex*));
  for  (int i=0; i<8; i++)
  {
    t.mx[i] = malloc(8*sizeof(double complex));
    for  (int j=0; j<8; j++)
    {
      t.mx[i][j] = tmx[i][j];
    }
  }

  return  t;
}


Matrix  productMxMx(Matrix a, Matrix b)
/*  multiply two square matrices representing quantum circuits  */
{
  Matrix c;
  int  n = 1<<a.dim;
  double complex  sum;

  if  (a.dim == b.dim && a.dim >= 0)
  {
    c.dim = a.dim;
    c.mx = malloc(n*sizeof(double complex*));
    for  (int i=0; i<n; i++)
    {
      c.mx[i] = malloc(n*sizeof(double complex));
      for  (int j=0; j<n; j++)
      {
        sum = 0.0;
        for  (int k=0; k<n; k++)
        {
          sum += a.mx[i][k] * b.mx[k][j];
        }
        c.mx[i][j] = sum;
      }
    }
  }
  else   /*  matrix product undefined   */
  {
    c = errorMatrix();
  }

  return  c;
}


Matrix  kroneckerProductMx(Matrix a, Matrix b)
/*  compute the Kronecker product of two square matrices representing
    quantum circuits
*/
{
  Matrix c;
  int  na;
  int  nb;
  int  n;

  if  (a.dim >= 0 && b.dim >= 0)
  {
    na = 1<<a.dim;
    nb = 1<<b.dim;
    c.dim = a.dim+b.dim;
    n = 1<<c.dim;
    c.mx = malloc(n*sizeof(double complex*));
    for  (int ia=0; ia<na; ia++)
    {
      for  (int ib=0; ib<nb; ib++)
      {
        c.mx[ia*nb+ib] = malloc(n*sizeof(double complex));
        for  (int ja=0; ja<na; ja++)
        {
          for  (int jb=0; jb<nb; jb++)
          {
            c.mx[ia*nb+ib][ja*nb+jb] = a.mx[ia][ja] * b.mx[ib][jb];
          }
        }
      }
    }
  }
  else   /*  at least one of  a, b  is undefined   */
  {
    c = errorMatrix();
  }

  return  c;
}


Matrix  powerMx(Matrix a, int n)
/*  compute the n-th power, using ordinary matrix multiplication,
    of a square matrix representing a quantum circuit
*/
{
  Matrix c;
  int  na;
  int  d = a.dim;
  int  i, j;

  na = 1<<d;   /*  2^d   */
  if  (na >= 0 && n >= 0)   /*  power defined  */
  {
    if  (n==0)
    {
      /*  c  =  the 2^dx2^d identity matrix
      */
      c.dim = d;
      c.mx = malloc(na*sizeof(double complex*));
      for  (i=0; i<na; i++)
      {
        c.mx[i] = malloc(na*sizeof(double complex));
        for  (j = 0; j < i; j++)
        {
          c.mx[i][j] = 0.0;
        }
        c.mx[i][i] = 1.0;
        for  (j = i+1; j < na; j++)
        {
          c.mx[i][j] = 0.0;
        }
      }
      return  c;
    }
    else if  (n==1)
    {
      return  a;
    }
    else   /*  n>=2  */
    {
      /*  Initially,  c = square of  a.  */
      c = productMxMx(a,a); 
      /*  If  n == 2, we are done; otherwise, find n-th
          power of  a  by repeatedly doing
              new c  :=  c * a.
      */
      for  (i=3; i<= n; i++)
      {
        c = productMxMx(c,a); 
      }
    }
  }
  else   /*  a  undefined or  n < 0   */
  {
    c = errorMatrix();
  }

  return  c;
}


Matrix  kroneckerPowerMx(Matrix a, int n)
/*  compute the n-th Kronecker power of a square matrix representing
    a quantum circuit
*/
{
  Matrix c;
  int  i;

  if  (a.dim >= 0 && n >= 0)   /*  Kronecker power defined  */
  {
    if  (n==0)
    {
      /*  c  =  the 1x1 matrix (dimension 0) with sole entry 1,
                i.e., (1), which is the identity with respect to
                Kronecker product
      */
      c.dim = 0;
      c.mx = malloc(sizeof(double complex*));
      c.mx[0] = malloc(sizeof(double complex));
      c.mx[0][0] = 1.0;
      return  c;
    }
    else if  (n==1)
    {
      return  a;
    }
    else   /*  n>=2  */
    {
      /*  Initially,  c = Kronecker square of  a.  */
      c = kroneckerProductMx(a,a); 
      /*  If  n == 2, we are done; otherwise, find n-th Kronecker
          power of  a  by repeatedly doing
              new c  :=  c (x) a.
      */
      for  (i=3; i<= n; i++)
      {
        c = kroneckerProductMx(c,a); 
      }
    }
  }
  else   /*  a  undefined or  n < 0   */
  {
    c = errorMatrix();
  }

  return  c;
}



int  printRegister(Register v)
/*  print the register  v  */
{
  int  printfReturnValue;
  int  sumPrintfReturnValue = 0;
  int  minPrintfReturnValue = INT_MAX;
  double complex  vi;
  double  viRe;
  double  viIm;
  double  viAbs;
  double  viAbsSq;
  int  b;   /*  current bit of outcome  */
  double  epsilon = 0.000001;

  if  (v.dim == -1)
  {
    return  printf("Undefined product used.\n");
  }

  int  n = 1<<v.dim;
  double  probQubits[v.dim][2] ;   /*  probabilities of qubit values  */

  /*  Initialise  probQubits[][]  */
  for  (int q=0; q<v.dim; q++)
  {
    for  (b=0; b<2; b++)
    {
      probQubits[q][b] = 0.0;
    }
  }

  printfReturnValue = printf("\n%d-qubit register, %d-element vector:\n", v.dim, n);
  sumPrintfReturnValue += printfReturnValue;
  minPrintfReturnValue = (printfReturnValue < minPrintfReturnValue ?
                          printfReturnValue : minPrintfReturnValue);
  printf("   ------------------------------------\n");
  printf("    Outcome      |  Amplitude\n");
  printf("   dec.   bits   |   of outcome\n");
  printf("   ------------------------------------\n");
  for  (int i=0; i<n; i++)
  {
      printf("  %4d     ", i);
      for  (int j = v.dim-1; j >= 0; j--)
      {
        b = (i>>j) & 1; 
        printf("%1d", b);
      }
      printf("    ");
      vi = v.reg[i];
      viRe = creal(vi);
      viIm = cimag(vi);
      viAbs = cabs(vi);
      viAbsSq = viAbs * viAbs;
      if  (viRe == 0)
      {
        if  (viIm == 0)
        {
          printfReturnValue = printf("   0.0000        \n");
        }
        else if  (viIm > 0)
        {
          printfReturnValue = printf("   0.0000+%6.4lfi\n", viIm);
        }
        else   /*  viIm < 0  */
        {
          printfReturnValue = printf("   0.0000%7.4lfi\n", viIm);
        }
      }
      else   /*  viRe != 0  */
      {
        if  (viIm == 0)
        {
          printfReturnValue = printf("  %7.4lf        \n", viRe);
        }
        else if  (viIm > 0)
        {
          printfReturnValue = printf("  %7.4lf+%6.4lfi\n", viRe, viIm);
        }
        else   /*  viIm < 0  */
        {
          printfReturnValue = printf("  %7.4lf%7.4lfi\n", viRe, viIm);
        }
      }
      /*  Accumulate probabilities of qubits.  */
      int  j = i;
      for  (int q=0; q<v.dim; q++)
      {
        b = j % 2;
        probQubits[q][b] += viAbsSq; 
        j >>= 1;
      }
      sumPrintfReturnValue += printfReturnValue;
      minPrintfReturnValue = (printfReturnValue < minPrintfReturnValue ?
                              printfReturnValue : minPrintfReturnValue);
  }
  printf("   ------------------------------------\n");

  /*  Now print which qubits are just bits (0 or 1) and which are
      superpositions (denoted by *).
  */
  char  qubitString[v.dim+1];
  for  (int q=0; q<v.dim; q++)
  {
    qubitString[q] = '_';
  }
  qubitString[v.dim] = '\0';
  for  (int q=0; q<v.dim; q++)
  {
    for  (b=0; b<2; b++)
    {
      if  (probQubits[q][b] > 1.0-epsilon)
      {
        qubitString[v.dim-1-q] = (char) '0'+b;
      }
      else if  (probQubits[q][1-b] > 1.0-epsilon)
      {
        qubitString[v.dim-1-q] = (char) '0'+(1-b);
      }
      else   /*  it's a superposition  */
      {
        qubitString[v.dim-1-q] = '*';
      }
    }
  }
  qubitString[v.dim] = '\0';

  printfReturnValue = printf("\n  Qubits:  %s", qubitString);
  if  (v.dim == 0)
  {
    printf("    [no qubits; empty register]");
  }
  printf("\n");

  sumPrintfReturnValue += printfReturnValue;
  minPrintfReturnValue = (printfReturnValue < minPrintfReturnValue ?
                          printfReturnValue : minPrintfReturnValue);

  if  (minPrintfReturnValue < 0)
  {
    return  minPrintfReturnValue;
  }
  else
  {
    return  sumPrintfReturnValue;
  }
}


Register  errorRegister()
/*  returns the error register, which has dimension -1 and no entries
*/
{
  Register  v;

  v.dim = -1;
  v.reg = NULL;

  return  v;
}


Register  ket0()
/*  returns the column vector with entries  ( 1 0 ),  representing
    the elementary register with one qubit often denoted by  |0>,
    treated as an array of two elements indexed by 0 & 1.
*/
{
  Register  v;

  v.dim = 1;
  v.reg = malloc(2*sizeof(double complex));
  v.reg[0] = 1.0;
  v.reg[1] = 0.0;

  return  v;
}


Register  ket1()
/*  returns the column vector with entries  ( 0 1 ),  representing
    the elementary register with one qubit often denoted by  |1>,
    treated as an array of two elements indexed by 0 & 1.
*/
{
  Register  v;

  v.dim = 1;
  v.reg = malloc(2*sizeof(double complex));
  v.reg[0] = 0.0;
  v.reg[1] = 1.0;

  return  v;
}


Register  productMxReg(Matrix a, Register v)
/*  multiply the matrix  a, representing a quantum circuit, by the
    vector  v, representing a quantum register.
*/
{
  Register  u;
  int  n = 1<<a.dim;
  double complex  sum;

  if  (a.dim == v.dim && a.dim >= 0)
  {
    u.dim = a.dim;
    u.reg = malloc(n*sizeof(double complex));
    for  (int i=0; i<n; i++)
    {
        sum = 0.0;
        for  (int k=0; k<n; k++)
        {
          sum += a.mx[i][k] * v.reg[k];
        }
        u.reg[i] = sum;
    }
  }
  else   /*  matrix product undefined   */
  {
    u = errorRegister();
  }

  return  u;
}


Register  kroneckerProductReg(Register v, Register w)
/*  compute the Kronecker product of two vectors representing
    quantum registers
*/
{
  Register  u;
  int  nv;
  int  nw;
  int  n;

  if  (v.dim >= 0 && w.dim >= 0)
  {
    nv = 1<<v.dim;
    nw = 1<<w.dim;
    u.dim = v.dim+w.dim;
    n = 1<<u.dim;
    u.reg = malloc(n*sizeof(double complex));
    for  (int iv=0; iv<nv; iv++)
    {
      for  (int iw=0; iw<nw; iw++)
      {
        u.reg[iv*nw+iw] = v.reg[iv] * w.reg[iw];
      }
    }
  }
  else   /*  at least one of  v, w  is undefined   */
  {
    u = errorRegister();
  }

  return  u;
}


Register  kroneckerPowerReg(Register v, int n)
/*  compute the n-th Kronecker power of a vector representing
    a quantum register
*/
{
  Register w;
  int  i;

  if  (v.dim >= 0 && n >= 0)   /*  Kronecker power defined  */
  {
    if  (n==0)
    {
      /*  w  =  the 1x1 vector (dimension 0) with sole entry 1,
                i.e., (1), which is the identity with respect to
                Kronecker product
      */
      w.dim = 0;
      w.reg = malloc(sizeof(double complex));
      w.reg[0] = 1.0;
      return  w;
    }
    else if  (n==1)
    {
      return  v;
    }
    else   /*  n>=2  */
    {
      /*  Initially,  w = Kronecker square of  v.  */
      w = kroneckerProductReg(v,v); 
      /*  If  n == 2, we are done; otherwise, find n-th Kronecker
          power of  v  by repeatedly doing
              new w  :=  w (x) v.
      */
      for  (i=3; i<= n; i++)
      {
        w = kroneckerProductReg(w,v); 
      }
    }
  }
  else   /*  v  undefined or  n < 0   */
  {
    w = errorRegister();
  }

  return  w;
}


Register  measureQubitSeeded(Register v, int q, long int seed)
/*  Measure the qubit in position  q
    (0 <= q <= v.dim-1, numbered from right-hand side)
    in quantum register  v,
    with random choices initialised using  seed.
*/
{
  srand48(seed);
  return  measureQubit(v, q);
}


Register  measureQubit(Register v, int q)
/*  Measure the qubit in position  q
    (0 <= q <= v.dim-1, numbered from right-hand side)
    in quantum register  v.
*/
{
  int  n = 1<<v.dim;   /*  number of elements in  v,  i.e., 2^(#qubits)  */
  Register  u ;   /*  the new quantum register, after the measurement  */
  double  prob0 = 0.0,  prob1 = 0.0;
      /*  probabilities of outcomes of measurement of qubit in position  q  */
  double complex  v0, v1, v0Abs, v1Abs;
  double  r;   /*  random number in [0,1)  */
  int  qubitFromMeasurement;

  for  (int i1=0; i1<n; i1+=1<<(q+1))
  {
    for  (int i2=0; i2<1<<q; i2++)
    {
      v0 = v.reg[i1+i2];
      v1 = v.reg[i1+i2+(1<<q)];
      v0Abs = cabs(v0);
      v1Abs = cabs(v1);
      prob0 += v0Abs * v0Abs;
      prob1 += v1Abs * v1Abs;
    }
  }
  printf("\n  Measuring qubit %d (numbering from qubit 0 on right) ...", q);
  printf("\n  Pr(qubit %d is 0) = %f;  Pr(qubit %d is 1) = %f.",
         q, prob0, q, prob1);
  r = drand48();
  if  (r < prob0)
  {
    qubitFromMeasurement = 0;
  }
  else
  {
    qubitFromMeasurement = 1;
  }
  printf("\n  ... and the measured value of qubit %d is .....:  %d.\n",
         q, qubitFromMeasurement);

  /*  u  :=  the register after measuring the qubit.  */
  u.dim = v.dim;
  u.reg = malloc(n*sizeof(double complex));

  /*  u  is determined from  v  as follows.
      Outcomes with bit  qubitFromMeasurement  in position  q  have
      their amplitudes scaled so that the register is still a unit vector
      and their relative amplitudes are unchanged (i.e, ratios between
      such amplitudes are unchanged).
      Scaling is by dividing by the square root of the probability
      (prob0  or  prob1) of bit  qubitFromMeasurement  in position  q.
      Outcomes with the other bit (i.e., _not_  qubitFromMeasurement)
      in position  q  get amplitude 0.0.
  */

  if  (qubitFromMeasurement == 0)
  /*  Outcomes with bit 0 in position  q  have their amplitudes scaled.
      Outcomes with bit 1 in position  q  get amplitude 0.0.
  */
  {
    for  (int i1=0; i1<n; i1+=1<<(q+1))
    /*  Iterate over the first (leftmost)  v.dim-q-1  bits.
        Think of  i1  as a binary number with those bits on the left
        followed by  q+1  bits all set to 0.
        So, to go through those binary numbers, we start at 0 and
        repeatedly add  2^(q+1)  (which is  1<<(q+1) ).
    */
    {
      for  (int i2=0; i2<1<<q; i2++)
      /*  Iterate over the last (rightmost)  q  bits.
          Think of  i2  as a binary number with those bits.
      */
      {
        u.reg[i1+i2] = v.reg[i1+i2] / sqrt(prob0);
        u.reg[i1+i2+(1<<q)] = 0.0;
      }
    }
  }
  else   /*  qubitFromMeasurement == 1  */
  /*  Outcomes with bit 0 in position  q  get amplitude 0.0.
      Outcomes with bit 1 in position  q  have their amplitudes scaled.
  */
  {
    for  (int i1=0; i1<n; i1+=1<<(q+1))
    {
      for  (int i2=0; i2<1<<q; i2++)
      {
        u.reg[i1+i2] = 0.0;
        u.reg[i1+i2+(1<<q)] = v.reg[i1+i2+(1<<q)] / sqrt(prob1);
      }
    }
  }

  return  u;
}


Register  measure(Register v)
/*  Measure the entire register, i.e., all qubits.
    This will result in a register with all outcomes having amplitude  0.0
    except for a single outcome with amplitude  1.0.
    The bit pattern for that outcome will contain the result of the
    measurement.
*/
{
  int  n = 1<<v.dim;   /*  number of elements in  v,  i.e., 2^(#qubits)  */
  Register  u ;   /*  the new quantum register, after the measurement  */

  u.dim = v.dim;
  u.reg = malloc(n*sizeof(double complex));

  /*  Initialisation  */
  /*  u  is deep copy of  v  */
  u.dim = v.dim;
  for  (int i = 0; i < n; i++)
  {
    u.reg[i] = v.reg[i];
  }

  /*  Measure each qubit in turn, from right (q=0) to left (q=v.dim-1).  */
  for  (int q=0; q<v.dim; q++)
  {
    u = measureQubit(u, q);
  }

  return  u;
}


/*
void yyerror(char *s) {
      fprintf(stderr, "%s\n", s);
      fprintf(stderr, "line %d: %s\n", yylineno, s);
}
*/





int main(void) {
    srand48(time(NULL));
    yyparse();
    return 0;
}
