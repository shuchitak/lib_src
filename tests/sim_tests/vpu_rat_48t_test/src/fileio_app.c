// Copyright 2023-2026 XMOS LIMITED.
// This Software is subject to the terms of the XMOS Public Licence: Version 1.

#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>

//#include "src_poly.h"
#include "src_rat_fir_48t_ds_coefs.h"
//#include "src_rat_fir_coefs.h"
#include <xcore/hwtimer.h>

const char bin_in_48k[70] = "sig_48k.bin\0";
const char bin_out_32k[70] = "sig_c_32k.bin\0";
const char bin_out_48k[70] = "sig_c_48k.bin\0";

FILE * open_(const char * filename, const char * mode)
{
    FILE * fp = fopen(filename, mode);
    if(fp == NULL)
    {
        printf("Error while opening file\n");
        printf("%s\n", filename);
        exit(1);
    }
    return fp;
}

extern void push_s32_24t(int32_t * state, int32_t new_samp);
extern int32_t fir_s32_24t(int32_t * state, const int32_t * coef, int32_t new_samp);
//extern int32_t fir_s32_32t(int32_t * state, const int32_t * coef, int32_t new_samp);
//extern int32_t conv_s32_32t(const int32_t * samples, const int32_t * coef);
/**
 * @brief Performs VPU-optimised 48 taps polyphase rational factor 2/3 downsampling
 *
 * @param samp_in       Values to be downsampled
 * @param samp_out      Downsampled output
 * @param coefs_ds      Two-phase FIR coefficients array with [2][24] dimensions
 * @param state_ds      FIR state array with 48 elements in it
 */
static inline void src_rat_2_3_48t_ds(int32_t samp_in[3], int32_t samp_out[2], const int32_t coefs_ds[2][24], int32_t state_ds[24])
{
    push_s32_24t(state_ds, samp_in[0]);
    samp_out[0] = fir_s32_24t(state_ds, coefs_ds[0], samp_in[1]) * 2;
    samp_out[1] = fir_s32_24t(state_ds, coefs_ds[1], samp_in[2]) * 2;
}

/*static inline void src_rat_3_2_96t_us(int32_t samp_in[2], int32_t samp_out[3], const int32_t coefs_us[3][32], int32_t state_us[32])
{
    samp_out[0] = fir_s32_32t(state_us, coefs_us[0], samp_in[0]) * 3;
    samp_out[1] = conv_s32_32t(state_us, coefs_us[2]) * 3;
    samp_out[2] = fir_s32_32t(state_us, coefs_us[1], samp_in[1]) * 3;
}*/

int main()
{
    int32_t ALIGNMENT(8) state_ds[SRC_RAT_FIR_48T_DS_TAPS_PER_PHASE] = {0};
    //int32_t ALIGNMENT(8) state_us[SRC_RAT_FIR_TAPS_PER_PHASE_US] = {0};
    FILE * in_48k_fp = open_(bin_in_48k, "rb");
    FILE * out_32k_fp = open_(bin_out_32k, "wb");
    FILE * out_48k_fp = open_(bin_out_48k, "wb");

    fseek(in_48k_fp, 0, SEEK_END);
    int in_len = ftell(in_48k_fp) / sizeof(int32_t);
    fseek(in_48k_fp, 0, SEEK_SET);
    int loop_len = in_len / 3;

    printf("loop_len = %d\n", loop_len);

    hwtimer_t tmr = hwtimer_alloc();
    uint32_t t0, t1, t2, t3;
    for(size_t i = 0; i < loop_len; i++)
    {
        int32_t in_48k[3] = {0};
        int32_t out_32k[2] = {0};
        int32_t out_48k[3] = {0};

        fread(in_48k, sizeof(int32_t), 3, in_48k_fp);
        t0 = hwtimer_get_time(tmr);

        //printf("Input: 0x%08x\n", in_48k[0]);
        //src_rat_2_3_48t_ds(in_48k, out_32k, src_rat_fir_48t_ds_coefs, state_ds);
        push_s32_24t(state_ds, in_48k[0]);
        /*for(int i=0; i<SRC_RAT_FIR_48T_DS_TAPS_PER_PHASE; i++) {
            printf("0x%08x ", state_ds[i]);
        }
        printf("\n");*/

        out_32k[0] = fir_s32_24t(state_ds, src_rat_fir_48t_ds_coefs[0], in_48k[1]) * 2;
        out_32k[1] = fir_s32_24t(state_ds, src_rat_fir_48t_ds_coefs[1], in_48k[2]) * 2;

        t1 = hwtimer_get_time(tmr);



        //printf("%d\n", t1 - t0);
        fwrite(out_32k, sizeof(int32_t), 2, out_32k_fp);

        //src_rat_3_2_96t_us(out_32k, out_48k, src_rat_fir_us_coefs, state_us);

        //fwrite(out_48k, sizeof(int32_t), 3, out_48k_fp);
    }

    return 0;
}
