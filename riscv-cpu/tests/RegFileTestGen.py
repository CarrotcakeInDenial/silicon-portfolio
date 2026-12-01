#!/usr/bin/python

import random
import os
from functools import reduce

def bin(x, width):
    if x < 0: x = (~x) + 1
    return ''.join([(x & (1 << i)) and '1' or '0' for i in range(width-1, -1, -1)])

def sra(a, b):
    if b == 0:
        return a
    elif a & (1<<31):
        out = (a >> b) | reduce(lambda a,b: a|b, [1 << x for x in range(31, 31-b, -1)])
        return out
    else:
        out = a >> b
        return out

def sext(a):
    if not a & (1<<15):
        return a
    else:
        return 0xffff0000 | (abs(a)&0xffff)

def bwnot(a):
    return reduce(lambda a,b: a|b, [([1,0][a>>x & 1]) << x for x in range(0,32)])

def flipsign(a):
    if a < 0:
        return bwnot(abs(a)) + 1
    elif a & (1<<31):
        return -(bwnot(a) + 1)
    else:
        return a

def comp(a,b):
    a = flipsign(a)
    b = flipsign(b)
    return a < b

def sub(a,b):
    res = a-b 
    if res < 0:
        return bwnot(abs(res)) + 1
    else:
        return res



random.seed(os.urandom(32))
file = open('testvectors.input', 'w')

RegFileArray = []
RegFileArray = [ 0 for i in range(32)]

def gen_vector():
    RegWD = random.randint(0, 0xffffffff)
    RegWI = random.randint(0, 0x1f)
    RegRI1 = random.randint(0, 0x1f)
    RegRI2 = random.randint(0, 0x1f)
    RegWE = random.randint(0, 0x1)
    if RegWE == 1 :
        RegFileArray[RegWI] = RegWD
    REFout1 = RegFileArray[RegRI1]
    REFout2 = RegFileArray[RegRI2]
    return ''.join([bin(RegWD,32), bin(RegWI,5), bin(RegRI1,5), bin(RegRI2,5), bin(RegWE,1), bin(REFout1,32), bin(REFout2,32)])

loops = 30

for i in range(loops):
    file.write(gen_vector()+'\n')

