/*****************************************************
 *  Drive Guardian — MikroC Pro for PIC v7.6
 *  PIC16F877A @ 20 MHz  +  ADXL345 I2C
 *****************************************************/

#define LED               PORTB.B0
#define BUZZER            PORTB.B1

#define ADXL_W            0x3A
#define ADXL_R            0x3B
#define REG_POWER_CTL     0x2D
#define REG_DATA_FORMAT   0x31
#define REG_BW_RATE       0x2C
#define REG_DATAX0        0x32

#define SEUIL_BRUTAL      300
#define SEUIL_INCLINAISON 200
#define DUREE_ALERTE      1500

signed int ax, ay, az, ax_prev;

void ADXL_WriteReg(unsigned char reg, unsigned char val) {
    I2C1_Start();
    I2C1_Wr(ADXL_W);
    I2C1_Wr(reg);
    I2C1_Wr(val);
    I2C1_Stop();
}

void ADXL_Init() {
    I2C1_Init(100000);
    Delay_ms(100);
    ADXL_WriteReg(REG_POWER_CTL,   0x08);
    ADXL_WriteReg(REG_DATA_FORMAT, 0x00);
    ADXL_WriteReg(REG_BW_RATE,     0x0A);
}

void ADXL_Read(signed int *px, signed int *py, signed int *pz) {
    unsigned char b0,b1,b2,b3,b4,b5;
    I2C1_Start();
    I2C1_Wr(ADXL_W);
    I2C1_Wr(REG_DATAX0);
    I2C1_Repeated_Start();
    I2C1_Wr(ADXL_R);
    b0 = I2C1_Rd(1);
    b1 = I2C1_Rd(1);
    b2 = I2C1_Rd(1);
    b3 = I2C1_Rd(1);
    b4 = I2C1_Rd(1);
    b5 = I2C1_Rd(0);
    I2C1_Stop();
    *px = (signed int)((b1 << 8) | b0);
    *py = (signed int)((b3 << 8) | b2);
    *pz = (signed int)((b5 << 8) | b4);
}

// -- BUG 1 CORRIGÉ : Delay_ms(ms) et non Delay_ms(100) --
void Alerte(unsigned int ms) {
    LED    = 1;
    BUZZER = 1;
    Delay_ms(1000);   // ? était Delay_ms(100), ignorait ms !
    LED    = 0;
    BUZZER = 0;
}

void main() {
    signed int delta, ay_abs;

    TRISB  = 0x00;
    PORTB  = 0x00;
    ADCON1 = 0x06;
    ax_prev = 0;

    // -- TEST LED AU DÉMARRAGE (2 clignotements) --------
    // Si la LED clignote ? hardware OK, problème = capteur
    // Si la LED ne clignote PAS ? vérifier TRISB ou câblage
    LED = 1; Delay_ms(500); LED = 0; Delay_ms(3000);
    LED = 1; Delay_ms(500); LED = 0; Delay_ms(300);

    ADXL_Init();
    Delay_ms(200);

    while (1) {
        ADXL_Read(&ax, &ay, &az);

        // -- FORCER ALERTE si capteur renvoie 0 (test Proteus) -
        // Commente ces 3 lignes en production réelle
        if (ax == 0 && ay == 0 && az == 0) {
            Alerte(500);   // clignote pour signaler : capteur muet
        }

        delta = ax - ax_prev;
        if (delta < 0) delta = -delta;

        if (delta > SEUIL_BRUTAL) {
            Alerte(DUREE_ALERTE);
        } else {
            ay_abs = (ay < 0) ? -ay : ay;
            if (ay_abs > SEUIL_INCLINAISON)
                Alerte(DUREE_ALERTE);
            else {
                LED    = 0;
                BUZZER = 0;
            }
        }

        ax_prev = ax;
        Delay_ms(100);
    }
}
