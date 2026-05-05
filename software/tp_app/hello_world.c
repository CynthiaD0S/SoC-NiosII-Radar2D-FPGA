#include <stdio.h>
#include <stdint.h>
#include "system.h"
#include "avalon_servo.h"
#include <unistd.h>     // usleep
#include "io.h"

/* ============================================================
 *  MMIO helpers (7-seg controller)
 * ============================================================ */
static inline void mmio_write32(uint32_t addr, uint32_t data)
{
    *(volatile uint32_t *)addr = data;
}

/* idx = 0..5 ; nibble = 0..15 (l'IP fait le décodage 7-seg) */
static inline void hex6_write_digit(int idx, uint8_t nibble)
{
    mmio_write32(SEVENSEG_CTRL_BASE + (uint32_t)(idx * 4u),
                 (uint32_t)(nibble & 0x0Fu));
}

/* Affiche value (0..999999) en décimal sur HEX5..HEX0
 * HEX0 = unités, HEX1 = dizaines, etc.
 */
static void hex6_write_uint_dec(uint32_t value)
{
    if (value > 999999u) value = 999999u;

    for (int i = 0; i < 6; i++) {
        uint8_t digit = (uint8_t)(value % 10u);
        hex6_write_digit(i, digit);
        value /= 10u;
    }
}


static uint8_t deg_to_u8(int deg)
{
    // clamp 0..180
    if (deg < 0) deg = 0;
    if (deg > 180) deg = 180;

    // Map degrés [0..180] -> [0..255]
    // arrondi propre : (deg*255 + 90)/180
    return (uint8_t)((deg * 255 + 90) / 180);
}

int main(void)
{

    // Position initiale (milieu)
    servo_write_angle_u8(SERVOMOTEUR_0_BASE, deg_to_u8(90));
    while (1){
    	for(int i = 0 ; i <= 180 ; i++){
    	                uint8_t v = deg_to_u8(i);
    	                servo_write_angle_u8(SERVOMOTEUR_0_BASE, v);
    	                /* Lecture de l'IP télémètre (registre 0) */
    	                 uint32_t raw = IORD(IP_TELEMETRE_BASE, 0);

    	                        /* Distance sur 10 bits [9:0] */
    	                 uint32_t dist_cm = raw & 0x3FFu;

    	                        /* Console Nios II */
    	                        printf("%d degre -> %lu cm \n",i,(unsigned long)dist_cm);

    	                        /* Affichage décimal sur les 7-seg */
    	                        hex6_write_uint_dec(dist_cm);

    	                        /* Rafraîchissement */
    	                        usleep(60000); // 200 ms
    	            }
    }




    return 0;
}
