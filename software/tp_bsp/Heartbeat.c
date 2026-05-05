/*
 * Heartbeat.c
 *
 *  Created on: 26 janv. 2026
 *      Author: cynth
 */

#include <stdio.h>
#include <stdlib.h>
#include  "unistd.h"
#include "avalon_pwm_regs.h"
#include "system.h"

int main(void)
{
    printf("HeartBeat PWM\n");

    // 1) PWM fréquence ~200 Hz (5 ms)
    const uint32_t period = 250000 - 1;   // 50MHz * 5ms - 1
    pwm_write_period(PWM0_BASE, period);


    const uint32_t steps = 200;           // + grand = plus fluide
    const useconds_t step_delay_us = 3000; // 5 ms => ~2 s pour un aller-retour si steps=200 (≈1 Hz)

    while (1)
    {
        // montée
        for (uint32_t i = 0; i <= steps; i++)
        {
            uint32_t duty = (period * i) / steps;
            pwm_write_duty(PWM0_BASE, duty);
            usleep(step_delay_us);
        }

        // descente
        for (int32_t i = (int32_t)steps; i >= 0; i--)
        {
            uint32_t duty = (period * (uint32_t)i) / steps;
            pwm_write_duty(PWM0_BASE, duty);
            usleep(step_delay_us);
        }
    }

    return 0;
}
