/*****************************************************
 *  Drive Guardian — MikroC Pro for PIC v7.6
 *  PIC16F877A @ 20 MHz  +  ADXL345 I2C
 *  SDA = RC4 (pin 23)   SCL = RC3 (pin 18)
 *  VERSION DEBUG PROTEUS
 *****************************************************/
#define LED               PORTB.B0
#define BUZZER            PORTB.B1
#define ADXL_W            0x3A
#define ADXL_R            0x3B
#define REG_POWER_CTL     0x2D
#define REG_DATA_FORMAT   0x31
#define REG_BW_RATE       0x2C
#define REG_DATAX0        0x32

#define SEUIL_BRUTAL      50
#define SEUIL_INCLINAISON 50

signed int ax, ay, az, ax_prev;

void ADXL_WriteReg(unsigned char reg, unsigned char val) {
    I2C1_Start();
    I2C1_Wr(ADXL_W);
    I2C1_Wr(reg);
    I2C1_Wr(val);
    I2C1_Stop();
}

void ADXL_Init() {
    /*  MikroC I2C1 sur PIC16F877A utilise le module MSSP
        RC3 = SCL,  RC4 = SDA  — correspond à votre schéma
        TRISC.B3 et TRISC.B4 DOIVENT être à 1 (entrées)
        Le module MSSP les contrôle lui-même en interne     */
    TRISC.B3 = 1;   /* SCL en entrée — obligatoire pour MSSP */
    TRISC.B4 = 1;   /* SDA en entrée — obligatoire pour MSSP */

    I2C1_Init(100000);   /* 100 kHz */
    Delay_ms(100);

    ADXL_WriteReg(REG_POWER_CTL,   0x08);  /* Mesure active  */
    ADXL_WriteReg(REG_DATA_FORMAT, 0x00);  /* ±2g, 10 bits   */
    ADXL_WriteReg(REG_BW_RATE,     0x0A);  /* 100 Hz         */
}

void ADXL_Read(signed int *px, signed int *py, signed int *pz) {
    unsigned char b0, b1, b2, b3, b4, b5;

    I2C1_Start();
    I2C1_Wr(ADXL_W);        /* adresse écriture 0x3A */
    I2C1_Wr(REG_DATAX0);    /* registre 0x32         */
    I2C1_Repeated_Start();
    I2C1_Wr(ADXL_R);        /* adresse lecture 0x3B  */
    b0 = I2C1_Rd(1);        /* DATAX0 — ACK          */
    b1 = I2C1_Rd(1);        /* DATAX1 — ACK          */
    b2 = I2C1_Rd(1);        /* DATAY0 — ACK          */
    b3 = I2C1_Rd(1);        /* DATAY1 — ACK          */
    b4 = I2C1_Rd(1);        /* DATAZ0 — ACK          */
    b5 = I2C1_Rd(0);        /* DATAZ1 — NACK (fin)   */
    I2C1_Stop();

    *px = (signed int)((b1 << 8) | b0);
    *py = (signed int)((b3 << 8) | b2);
    *pz = (signed int)((b5 << 8) | b4);
}

void main() {
    signed int delta, ay_abs;
    unsigned char danger;

    /* --- ADCON1 : tous les pins en numérique ----------- */
    ADCON1 = 0x07;

    /* --- PORTB : LED(RB0) et BUZZER(RB1) en sortie ----- */
    TRISB = 0x00;
    PORTB = 0x00;

    /* --- PORTC : RC3(SCL) et RC4(SDA) en entrée --------
       Les autres pins RC en sortie (0), sauf RC3 et RC4   */
    TRISC = 0x00;
    TRISC.B3 = 1;
    TRISC.B4 = 1;
    PORTC = 0x00;

    ax_prev = 0;

    /* --- TEST LED au démarrage (2 clignotements) --------
       Si la LED clignote = TRISB + câblage OK
       Si elle ne clignote PAS = vérifier fil RB0 ? R3     */
    LED = 1; Delay_ms(500); LED = 0; Delay_ms(300);
    LED = 1; Delay_ms(500); LED = 0; Delay_ms(300);

    /* --- TEST BUZZER au démarrage ----------------------- */
    BUZZER = 1; Delay_ms(500); BUZZER = 0; Delay_ms(300);

    /* --- Init ADXL345 via I2C (RC3=SCL, RC4=SDA) ------- */
    ADXL_Init();
    Delay_ms(200);

    while (1) {
        ADXL_Read(&ax, &ay, &az);

        danger = 0;

        /* Choc brutal — variation brusque sur axe X */
        delta = ax - ax_prev;
        if (delta < 0) delta = -delta;
        if (delta > SEUIL_BRUTAL) {
            danger = 1;
        }

        /* Inclinaison excessive — axe Y */
        ay_abs = (ay < 0) ? -ay : ay;
        if (ay_abs > SEUIL_INCLINAISON) {
            danger = 1;
        }

        /* LED + BUZZER allumés TANT QUE danger persiste */
        if (danger) {
            LED    = 1;
            BUZZER = 1;
        } else {
            LED    = 0;
            BUZZER = 0;
        }

        ax_prev = ax;
        Delay_ms(100);
    }
}