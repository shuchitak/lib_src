// Copyright 2023-2026 XMOS LIMITED.
// This Software is subject to the terms of the XMOS Public Licence: Version 1.

#define FUNCTION_NAME fir_s32_24t

#define NSTACKWORDS     (1 + 8)
#define STACK_VEC_TMP   (NSTACKWORDS - 8)

//#define state           r0
//#define coef            r1
//#define new_samp        r2
//#define indx            r3
//#define _32             r4

.text
.issue_mode dual
.globl FUNCTION_NAME;
.type FUNCTION_NAME,@function
.align 16
.cc_top FUNCTION_NAME.function,FUNCTION_NAME

FUNCTION_NAME: // (int32_t * state, int32_t * coef, int32_t new_samp)
        dualentsp NSTACKWORDS
#if (defined(__XS3A__)) // Only available for XS3 with VPU
        // r5 - r10 are not used here

        // Setting up the vpu and a poiter to the state[15]
    {   ldc r11, 0                      ;   stw r4, sp[0]                   }
    {   ldc r3, 15                    ;   vsetc r11                       }
    {   ldc r4, 32                     ;                                   }

        ldaw r11, r0[r3]   // r11 -> st[15 - 23]
        // It's possible to undef "state" and reuse r0 for "_32" to reduce stack but it does not bring much value

//#undef indx
//#define buff        r3

        // It will shift the whole array with just 3 vldr + 3 vstr
    {   add r3, r11, 4                ;   vldr r11[0]                     } // buff -> st[16 - 24] // vR has st[15 - 23]
    {   sub r11, r11, r4               ;   vstr r3[0]                    } // r11  -> st[7  - 15] // buff has vR

    {   add r3, r11, 4                ;   vldr r11[0]                     } // buff -> st[8  - 16] // vR has st[7  - 15]
    {   sub r11, r11, r4               ;   vstr r3[0]                    } // r11  -> st[-1 -  7] // buff has vR

    {   add r3, r11, 4                ;   vldr r11[0]                     } // buff -> st[0  -  8] // vR has st[-1 -  7]
    {                                   ;   vstr r3[0]                    } // buff has vR

        // Bring r11 back to state[0], clear the vector unit
    {   add r11, r11, 4                 ;   vclrdr                          } // r11 -> st[0]

    {   ldaw r3, sp[STACK_VEC_TMP]    ;   stw r2, r0[0]          } // buff -> sp[10] // put new_samp in state[0]

        // Do convolution
    {                                   ;   vldc r11[0]                     }
    {   add r11, r11, r4               ;   vlmaccr r1[0]                 }

    {   add r1, r1, r4             ;   vldc r11[0]                     }
    {   add r11, r11, r4               ;   vlmaccr r1[0]                 }

    {   add r1, r1, r4             ;   vldc r11[0]                     }
    {                                   ;   vlmaccr r1[0]                 }
        // vR [0 - 2] has 3 macc results, store them
    {                                   ;   vstr r3[0]                    }

//#undef state
//#define out             r0

//#undef coef
//#define tmp0            r1

//#undef new_samp
#define tmp1            r2

        // Load all the results and add them together
        ldd r0, tmp1, r3[0]

    {   add r0, r0, tmp1              ;   ldw r1, r3[2]               }
    {   add r0, r0, r1              ;   ldw r4, sp[0]                   }
#endif // Only available for XS3 with VPU
        retsp NSTACKWORDS

.cc_bottom FUNCTION_NAME.function;
.set FUNCTION_NAME.nstackwords,NSTACKWORDS;     .global FUNCTION_NAME.nstackwords;
.set FUNCTION_NAME.maxcores,1;                  .global FUNCTION_NAME.maxcores;
.set FUNCTION_NAME.maxtimers,0;                 .global FUNCTION_NAME.maxtimers;
.set FUNCTION_NAME.maxchanends,0;               .global FUNCTION_NAME.maxchanends;

#undef FUNCTION_NAME
