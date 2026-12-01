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

def sext(a, byte=False, half=False):
    if byte:
        if not a & (1<<7):
            return a
        else:
            return 0xffffff00 | (abs(a)&0x00ff)
    elif half:
        if not a & (1<<15):
            return a 
        else:
            return 0xffff0000 | (abs(a)&0xffff)
    else: 
        if not a & (1<<11):
            return a
        else:
            return 0xfffff000 | (abs(a)&0x0fff)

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

# tuple contains (opcode/funct bits, function, limit for a, limit for b)
functs_store = \
{
    "SB": ("000", [0, 1, 2, 3], lambda data, pos: (data<<(pos*8)), lambda pos, we: 1<<pos if we else 0),
    "SH": ("001", [0, 1, 2], lambda data, pos: (data<<(pos*8)), lambda pos, we: 3<<pos if we else 0),
    "SW": ("010", [0], lambda data, pos: data, lambda pos, we: 15 if we else 0),
}

functs_load = \
{
    "LB": ("000", [0, 1, 2, 3], lambda data, pos: sext((data>>pos)&0x0ff, byte=True), lambda data: data, lambda pos: 8*pos),
    "LH": ("001", [0, 1, 2], lambda data, pos: sext((data>>pos)&0xffff, half=True), lambda data: data, lambda pos: 8*pos),
    "LW": ("010", [0], lambda data, pos: data, lambda data: data, lambda pos: pos),
    "LBU": ("100", [0, 1, 2, 3], lambda data, pos: (data>>pos)&0x0ff, lambda data: data, lambda pos: 8*pos),
    "LHU": ("101", [0, 1, 2], lambda data, pos: (data>>pos)&0xffff, lambda data: data, lambda pos: 8*pos),
}

random.seed(os.urandom(32))
file = open('partialstoretestv.input', 'w')

def gen_vector(f3, addr, d, m, we):
    D = random.randint(0, 0xffffffff)
    REFout_data = d(D, addr)
    REFout_mask = m(addr, we)
    return ''.join([f3, bin(addr, 2), bin(we, 1), bin(D, 32), bin(REFout_mask, 4), bin(REFout_data, 32)])

loops = 5

for i in range(loops):
    for store_type, tup in functs_store.items():
        funct3, addrs, d, m = tup 
        for addr in addrs:
            file.write(gen_vector(funct3, addr, d, m, 1) + '\n')
            file.write(gen_vector(funct3, addr, d, m, 0) + '\n')
            
        