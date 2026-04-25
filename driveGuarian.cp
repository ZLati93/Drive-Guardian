#line 1 "C:/Users/hp/OneDrive/Bureau/projetCMCP/driveGuarian.c"
#line 19 "C:/Users/hp/OneDrive/Bureau/projetCMCP/driveGuarian.c"
signed int ax, ay, az, ax_prev;

void ADXL_WriteReg(unsigned char reg, unsigned char val) {
 I2C1_Start();
 I2C1_Wr( 0x3A );
 I2C1_Wr(reg);
 I2C1_Wr(val);
 I2C1_Stop();
}

void ADXL_Init() {
#line 34 "C:/Users/hp/OneDrive/Bureau/projetCMCP/driveGuarian.c"
 TRISC.B3 = 1;
 TRISC.B4 = 1;

 I2C1_Init(100000);
 Delay_ms(100);

 ADXL_WriteReg( 0x2D , 0x08);
 ADXL_WriteReg( 0x31 , 0x00);
 ADXL_WriteReg( 0x2C , 0x0A);
}

void ADXL_Read(signed int *px, signed int *py, signed int *pz) {
 unsigned char b0, b1, b2, b3, b4, b5;

 I2C1_Start();
 I2C1_Wr( 0x3A );
 I2C1_Wr( 0x32 );
 I2C1_Repeated_Start();
 I2C1_Wr( 0x3B );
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

void main() {
 signed int delta, ay_abs;
 unsigned char danger;


 ADCON1 = 0x07;


 TRISB = 0x00;
 PORTB = 0x00;
#line 79 "C:/Users/hp/OneDrive/Bureau/projetCMCP/driveGuarian.c"
 TRISC = 0x00;
 TRISC.B3 = 1;
 TRISC.B4 = 1;
 PORTC = 0x00;

 ax_prev = 0;
#line 89 "C:/Users/hp/OneDrive/Bureau/projetCMCP/driveGuarian.c"
  PORTB.B0  = 1; Delay_ms(500);  PORTB.B0  = 0; Delay_ms(300);
  PORTB.B0  = 1; Delay_ms(500);  PORTB.B0  = 0; Delay_ms(300);


  PORTB.B1  = 1; Delay_ms(500);  PORTB.B1  = 0; Delay_ms(300);


 ADXL_Init();
 Delay_ms(200);

 while (1) {
 ADXL_Read(&ax, &ay, &az);

 danger = 0;


 delta = ax - ax_prev;
 if (delta < 0) delta = -delta;
 if (delta >  50 ) {
 danger = 1;
 }


 ay_abs = (ay < 0) ? -ay : ay;
 if (ay_abs >  50 ) {
 danger = 1;
 }


 if (danger) {
  PORTB.B0  = 1;
  PORTB.B1  = 1;
 } else {
  PORTB.B0  = 0;
  PORTB.B1  = 0;
 }

 ax_prev = ax;
 Delay_ms(100);
 }
}
