// Copyright 2023-2026 XMOS LIMITED.
// This Software is subject to the terms of the XMOS Public Licence: Version 1.

#define FUNCTION_NAME fir_s32_24t

#define NSTACKWORDS     (1 + 1 + 8)
#define STACK_VEC_TMP   (NSTACKWORDS - 8 - 1)
#define NSTACK_BYTES    (((NSTACKWORDS * 4) + 15) & ~15)

//#define state           r0
//#define coef            r1
//#define new_samp        r2
//#define indx            r3
//#define _32             r4

.text
.globl FUNCTION_NAME
.type FUNCTION_NAME,@function
.p2align 4

FUNCTION_NAME: // (int32_t * state, int32_t * coef, int32_t new_samp)
        xm.entsp NSTACK_BYTES
        // r5 - r10 are not used here

        // Setting up the vpu and a poiter to the state[15]
    {   li t3, 0                      ;   sw s2, 0                   (sp)}
    {   li a3, 15                    ;   xm.vsetc t3}
    {   li s2, 32                     ; nop                                   }

        sh2add t3, a3   , a0// r11 -> st[15 - 23]
        // It's possible to undef "state" and reuse r0 for "_32" to reduce stack but it does not bring much value

//#undef indx
//#define buff        r3

        // It will shift the whole array with just 3 vldr + 3 vstr
    {   addi a3, t3, 4                ;   xm.vldr t3} // buff -> st[16 - 24] // vR has st[15 - 23]
    {   sub t3, t3, s2               ;   xm.vstr a3} // r11  -> st[7  - 15] // buff has vR

    {   addi a3, t3, 4                ;   xm.vldr t3} // buff -> st[8  - 16] // vR has st[7  - 15]
    {   sub t3, t3, s2               ;   xm.vstr a3} // r11  -> st[-1 -  7] // buff has vR

    {   addi a3, t3, 4                ;   xm.vldr t3} // buff -> st[0  -  8] // vR has st[-1 -  7]
    { nop                                   ;   xm.vstr a3} // buff has vR

        // Bring r11 back to state[0], clear the vector unit
    {   addi t3, t3, 4                 ;   xm.vclrdr                          } // r11 -> st[0]

    {   addi a3,sp, (STACK_VEC_TMP)*4    ;   sw a2,0          ( a0)} // buff -> sp[10] // put new_samp in state[0]

        // Do convolution
    { nop                                   ;   xm.vldc t3}
    {   add t3, t3, s2               ;   xm.vlmaccr0 a1}

    {   add a1, a1, s2             ;   xm.vldc t3}
    {   add t3, t3, s2               ;   xm.vlmaccr0 a1}

    {   add a1, a1, s2             ;   xm.vldc t3}
    { nop                                   ;   xm.vlmaccr0 a1}
        // vR [0 - 2] has 3 macc results, store them
    { nop                                   ;   xm.vstr a3}

//#undef state
//#define out             r0

//#undef coef
//#define tmp0            r1

//#undef new_samp
//#define tmp1            r2

        // Load all the results and add them together
        xm.lddi  a2,a0, 0(a3)

    {   add a0, a0, a2              ;   lw a1,8               ( a3)}
    {   add a0, a0, a1              ;   lw s2, 0                   (sp)}

        xm.retsp NSTACK_BYTES

.size FUNCTION_NAME, . -FUNCTION_NAME
.resource_const FUNCTION_NAME, "stack_frame_bytes", NSTACK_BYTES
.resource_list_empty FUNCTION_NAME, "callees"
.resource_list_empty FUNCTION_NAME, "tail_callees"
.resource_list_empty FUNCTION_NAME, "parallel_callees"

#undef FUNCTION_NAME
