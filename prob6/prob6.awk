#  awk  program to convert a string of eight decimal digits
#  to a simple quantum register expression.
#  FIT, Monash University, Sept 2026
{
  split($0, digits, "")
  n = length($0);
  if (n != 8)
  {
    printf("ID should have eight digits.\n");
  }
  else
  {
    for (i=2; i <= 5; i++)
    {
      r = digits[i] % 4;
      if  (r == 0)
      {
        factor[i-1] = "H";
      }
      else  if  (r == 1)
      {
        factor[i-1] = "Z";
      }
      else  if  (r == 2)
      {
        factor[i-1] = "S";
      }
      else  #  r == 3
      {
        factor[i-1] = "T";
      }
    }
    s = int(digits[6] / 2) % 4;
    if  (s == 0)
    {
      aFactor = "Y";
    }
    else  if  (s == 1)
    {
      aFactor = "Z";
    }
    else  if  (s == 2)
    {
      aFactor = "H";
    }
    else  #  s == 3
    {
      aFactor = "X";
    }
    if  (digits[7] % 2 == 0)
    {
      factor[5] = "CNOT";
      factor[6] = aFactor; 
    }
    else
    {
      factor[5] = aFactor;
      factor[6] = "CNOT"; 
    }
    factor[7] = "k" (int(digits[8] / 4) % 2);
    factor[8] = "k" ((int(digits[8] / 2) + 1) % 2);
    factor[9] = "k" ((digits[8] + 1) % 2);
    factor[10] = "k" (digits[4] % 2);
    printf(" Measure((TOF (x) Y) * H^(x)4 * (%s (x) %s (x) %s (x) %s) * (%s (x) I (x) %s) * (%s (x) %s (x) %s (x) %s), %d, %d)\n", factor[1], factor[2], factor[3], factor[4], factor[5], factor[6], factor[7], factor[8], factor[9], factor[10], digits[6] % 4, $0);
  }
}
