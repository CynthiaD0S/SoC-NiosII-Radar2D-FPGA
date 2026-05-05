#ifndef ACCEL_CTRL_REGS_H_
#define ACCEL_CTRL_REGS_H_

#include <stdint.h>

/* --------------------------------------------------------------------------
 * Registres du périphérique accel_ctrl
 *
 * Mémoire mappée selon accel_ctrl.vhd:
 *   Adresse 0: X_REG (lecture seule, 16 bits signés)
 *   Adresse 1: Y_REG (lecture seule, 16 bits signés)
 *   Adresse 2: Z_REG (lecture seule, 16 bits signés)
 *   Adresse 3: STATUS_REG (lecture seule)
 *     bit 0: data_ready - 1 = nouvelles données disponibles
 *     bit 1: error - 1 = erreur de communication SPI
 *     bits 31..2: réservés
 * -------------------------------------------------------------------------- */

/* Offset des registres (en octets) */
#define ACCEL_REG_X        0x00
#define ACCEL_REG_Y        0x04
#define ACCEL_REG_Z        0x08
#define ACCEL_REG_STATUS   0x0C

/* Masques pour le registre de statut */
#define ACCEL_STATUS_DATA_READY  0x00000001
#define ACCEL_STATUS_ERROR       0x00000002

/* --------------------------------------------------------------------------
 * Macros d'accès aux registres
 * -------------------------------------------------------------------------- */

/* Lecture d'un registre 32 bits */
#define ACCEL_READ_REG(base, offset) \
    (*((volatile uint32_t *)((char *)(base) + (offset))))

/* Écriture d'un registre 32 bits */
#define ACCEL_WRITE_REG(base, offset, data) \
    (*((volatile uint32_t *)((char *)(base) + (offset))) = (data))

/* Macros spécifiques pour chaque registre */
#define ACCEL_READ_X(base) \
    ((int16_t)(ACCEL_READ_REG((base), ACCEL_REG_X) & 0xFFFF))

#define ACCEL_READ_Y(base) \
    ((int16_t)(ACCEL_READ_REG((base), ACCEL_REG_Y) & 0xFFFF))

#define ACCEL_READ_Z(base) \
    ((int16_t)(ACCEL_READ_REG((base), ACCEL_REG_Z) & 0xFFFF))

#define ACCEL_READ_STATUS(base) \
    (ACCEL_READ_REG((base), ACCEL_REG_STATUS))

/* Vérification des flags de statut */
#define ACCEL_IS_DATA_READY(base) \
    (ACCEL_READ_STATUS((base)) & ACCEL_STATUS_DATA_READY)

#define ACCEL_IS_ERROR(base) \
    (ACCEL_READ_STATUS((base)) & ACCEL_STATUS_ERROR)

/* --------------------------------------------------------------------------
 * Facteurs de conversion pour ADXL345 (±16g)
 * -------------------------------------------------------------------------- */
#define ACCEL_SCALE_FACTOR_LSB     0.004f   /* g par LSB */
#define ACCEL_SCALE_FACTOR_MS2     0.0392f  /* m/s² par LSB (0.004 * 9.80665) */

/* Conversion des valeurs brutes */
#define ACCEL_RAW_TO_G(raw)        ((float)(raw) * ACCEL_SCALE_FACTOR_LSB)
#define ACCEL_RAW_TO_MS2(raw)      ((float)(raw) * ACCEL_SCALE_FACTOR_MS2)

#endif /* ACCEL_CTRL_REGS_H_ */
