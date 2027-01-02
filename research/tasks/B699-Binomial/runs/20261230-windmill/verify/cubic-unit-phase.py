#!/usr/bin/env python3
"""Verify the row families and all constants with integer arithmetic, no binomial witness search."""
from math import gcd
D=2**23
for u in range(1,20000,2):
 v=u//gcd(u,3)
 if 2592*u>D:
  # Endpoints of the strict integral level interval
  L=(2592*u-1)//D
  assert -v< -8*L-540<=8*L-540<v
  assert 540%8!=0
for t in range(23,350):
 a=5*t-20;u=2**t-1;n=(2**a)*u
 assert (pow(2,a+20,u)-1)%u==0 and (a+23+4)//5==t+1
 if t==100:
  r=(2592*u-1).bit_length()
  vals=max(23,(a+23+4)//5),max(r,(a+r+4)//5),(a+7+3)//4,(a+11+3)//4
  assert vals==(101,119,122,123) and n.bit_length()==580
  print('580-bit row, depths:',vals)
print('349 maximum family exponent checked; exact interval and alignment checks passed')
