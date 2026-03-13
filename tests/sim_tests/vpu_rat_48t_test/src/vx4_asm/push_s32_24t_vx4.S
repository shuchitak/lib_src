// Copyright 2023-2026 XMOS LIMITED.
// This Software is subject to the terms of the XMOS Public Licence: Version 1.

#define FUNCTION_NAME push_s32_24t

#define NSTACKWORDS     (0)

//#define state           r0
//#define new_samp        r1
//#define indx            r2
//#define _32             r3

.text
.globl FUNCTION_NAME
.type FUNCTION_NAME,@function
.p2align 4

FUNCTION_NAME: // (int32_t * state, int32_t new_samp)
        xm.entsp (NSTACKWORDS)*4

        // r4 - r10 are not used here

        // Setting up the vpu and a poiter to the state[15]
    {   li a3, 32                     ;   li t3, 0                      }
    {   li a2, 15                    ;   xm.vsetc t3}
    sh2add t3, a2, a0
    {   addi a2, t3, 4                ;   xm.vldr t3} // buff -> st[16 - 24] // vR has st[15 - 23]
    {   sub t3, t3, a3               ;   xm.vstr a2} // r11  -> st[7  - 15] // buff has vR

    {   addi a2, t3, 4                ;   xm.vldr t3} // buff -> st[8  - 16] // vR has st[7  - 15]
    {   sub t3, t3, a3               ;   xm.vstr a2} // r11  -> st[-1 -  7] // buff has vR

    {   addi a2, t3, 4                ;   xm.vldr t3} // buff -> st[0  -  8] // vR has st[-1 -  7]
    { nop                                   ;   xm.vstr a2} // buff has vR

        // put new_samp in state[0]
    { nop                                   ;   sw a1,0          ( a0)}

        xm.retsp (NSTACKWORDS)*4

.globl FUNCTION_NAME
.type FUNCTION_NAME,@function
.resource_const FUNCTION_NAME, "stack_frame_bytes", (NSTACKWORDS)*4
.resource_list_empty FUNCTION_NAME, "tail_callees"
.resource_list_empty FUNCTION_NAME, "callees"
.resource_list_empty FUNCTION_NAME, "parallel_callees"

#undef FUNCTION_NAME

