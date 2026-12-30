#!/usr/bin/env python3
"""Auxiliary exact-arithmetic check of the product inequality only."""
def main():
    count=0
    for a in range(1,18):
        for b in range(2*a,8*a+1):
            for m in range(1,23):
                j,n=a*m,b*m
                if j<=5:
                    continue
                W=(b-a)*(3*b-4*a)*(j-1)*(j-2)
                S=(n-2)*(n-3)*(n-4)
                assert n*W<3*a*a*S
                count+=1
    assert count==20434
    print(f"{count} exact arithmetic checks; no binomial-row search.")
if __name__=='__main__':
    main()
