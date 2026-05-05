#ifndef AVALON_SERVO_REGS_H
#define AVALON_SERVO_REGS_H

#include <io.h>
#include <stdint.h>

// IP servomoteur : write-only, 1 registre à l'offset 0
#define SERVO_REG_ANGLE_OFST 0

static inline void servo_write_angle_u8(uint32_t base, uint8_t angle)
{
    // On écrit en 32 bits, l'IP récupère writedata[7:0]
    IOWR(base, SERVO_REG_ANGLE_OFST, (uint32_t)angle);
}

#endif
