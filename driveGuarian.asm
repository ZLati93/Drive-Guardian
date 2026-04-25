
_ADXL_WriteReg:

;driveGuarian.c,21 :: 		void ADXL_WriteReg(unsigned char reg, unsigned char val) {
;driveGuarian.c,22 :: 		I2C1_Start();
	CALL       _I2C1_Start+0
;driveGuarian.c,23 :: 		I2C1_Wr(ADXL_W);
	MOVLW      58
	MOVWF      FARG_I2C1_Wr_data_+0
	CALL       _I2C1_Wr+0
;driveGuarian.c,24 :: 		I2C1_Wr(reg);
	MOVF       FARG_ADXL_WriteReg_reg+0, 0
	MOVWF      FARG_I2C1_Wr_data_+0
	CALL       _I2C1_Wr+0
;driveGuarian.c,25 :: 		I2C1_Wr(val);
	MOVF       FARG_ADXL_WriteReg_val+0, 0
	MOVWF      FARG_I2C1_Wr_data_+0
	CALL       _I2C1_Wr+0
;driveGuarian.c,26 :: 		I2C1_Stop();
	CALL       _I2C1_Stop+0
;driveGuarian.c,27 :: 		}
L_end_ADXL_WriteReg:
	RETURN
; end of _ADXL_WriteReg

_ADXL_Init:

;driveGuarian.c,29 :: 		void ADXL_Init() {
;driveGuarian.c,34 :: 		TRISC.B3 = 1;   /* SCL en entrée — obligatoire pour MSSP */
	BSF        TRISC+0, 3
;driveGuarian.c,35 :: 		TRISC.B4 = 1;   /* SDA en entrée — obligatoire pour MSSP */
	BSF        TRISC+0, 4
;driveGuarian.c,37 :: 		I2C1_Init(100000);   /* 100 kHz */
	MOVLW      50
	MOVWF      SSPADD+0
	CALL       _I2C1_Init+0
;driveGuarian.c,38 :: 		Delay_ms(100);
	MOVLW      3
	MOVWF      R11+0
	MOVLW      138
	MOVWF      R12+0
	MOVLW      85
	MOVWF      R13+0
L_ADXL_Init0:
	DECFSZ     R13+0, 1
	GOTO       L_ADXL_Init0
	DECFSZ     R12+0, 1
	GOTO       L_ADXL_Init0
	DECFSZ     R11+0, 1
	GOTO       L_ADXL_Init0
	NOP
	NOP
;driveGuarian.c,40 :: 		ADXL_WriteReg(REG_POWER_CTL,   0x08);  /* Mesure active  */
	MOVLW      45
	MOVWF      FARG_ADXL_WriteReg_reg+0
	MOVLW      8
	MOVWF      FARG_ADXL_WriteReg_val+0
	CALL       _ADXL_WriteReg+0
;driveGuarian.c,41 :: 		ADXL_WriteReg(REG_DATA_FORMAT, 0x00);  /* ±2g, 10 bits   */
	MOVLW      49
	MOVWF      FARG_ADXL_WriteReg_reg+0
	CLRF       FARG_ADXL_WriteReg_val+0
	CALL       _ADXL_WriteReg+0
;driveGuarian.c,42 :: 		ADXL_WriteReg(REG_BW_RATE,     0x0A);  /* 100 Hz         */
	MOVLW      44
	MOVWF      FARG_ADXL_WriteReg_reg+0
	MOVLW      10
	MOVWF      FARG_ADXL_WriteReg_val+0
	CALL       _ADXL_WriteReg+0
;driveGuarian.c,43 :: 		}
L_end_ADXL_Init:
	RETURN
; end of _ADXL_Init

_ADXL_Read:

;driveGuarian.c,45 :: 		void ADXL_Read(signed int *px, signed int *py, signed int *pz) {
;driveGuarian.c,48 :: 		I2C1_Start();
	CALL       _I2C1_Start+0
;driveGuarian.c,49 :: 		I2C1_Wr(ADXL_W);        /* adresse écriture 0x3A */
	MOVLW      58
	MOVWF      FARG_I2C1_Wr_data_+0
	CALL       _I2C1_Wr+0
;driveGuarian.c,50 :: 		I2C1_Wr(REG_DATAX0);    /* registre 0x32         */
	MOVLW      50
	MOVWF      FARG_I2C1_Wr_data_+0
	CALL       _I2C1_Wr+0
;driveGuarian.c,51 :: 		I2C1_Repeated_Start();
	CALL       _I2C1_Repeated_Start+0
;driveGuarian.c,52 :: 		I2C1_Wr(ADXL_R);        /* adresse lecture 0x3B  */
	MOVLW      59
	MOVWF      FARG_I2C1_Wr_data_+0
	CALL       _I2C1_Wr+0
;driveGuarian.c,53 :: 		b0 = I2C1_Rd(1);        /* DATAX0 — ACK          */
	MOVLW      1
	MOVWF      FARG_I2C1_Rd_ack+0
	CALL       _I2C1_Rd+0
	MOVF       R0+0, 0
	MOVWF      ADXL_Read_b0_L0+0
;driveGuarian.c,54 :: 		b1 = I2C1_Rd(1);        /* DATAX1 — ACK          */
	MOVLW      1
	MOVWF      FARG_I2C1_Rd_ack+0
	CALL       _I2C1_Rd+0
	MOVF       R0+0, 0
	MOVWF      ADXL_Read_b1_L0+0
;driveGuarian.c,55 :: 		b2 = I2C1_Rd(1);        /* DATAY0 — ACK          */
	MOVLW      1
	MOVWF      FARG_I2C1_Rd_ack+0
	CALL       _I2C1_Rd+0
	MOVF       R0+0, 0
	MOVWF      ADXL_Read_b2_L0+0
;driveGuarian.c,56 :: 		b3 = I2C1_Rd(1);        /* DATAY1 — ACK          */
	MOVLW      1
	MOVWF      FARG_I2C1_Rd_ack+0
	CALL       _I2C1_Rd+0
	MOVF       R0+0, 0
	MOVWF      ADXL_Read_b3_L0+0
;driveGuarian.c,57 :: 		b4 = I2C1_Rd(1);        /* DATAZ0 — ACK          */
	MOVLW      1
	MOVWF      FARG_I2C1_Rd_ack+0
	CALL       _I2C1_Rd+0
	MOVF       R0+0, 0
	MOVWF      ADXL_Read_b4_L0+0
;driveGuarian.c,58 :: 		b5 = I2C1_Rd(0);        /* DATAZ1 — NACK (fin)   */
	CLRF       FARG_I2C1_Rd_ack+0
	CALL       _I2C1_Rd+0
	MOVF       R0+0, 0
	MOVWF      ADXL_Read_b5_L0+0
;driveGuarian.c,59 :: 		I2C1_Stop();
	CALL       _I2C1_Stop+0
;driveGuarian.c,61 :: 		*px = (signed int)((b1 << 8) | b0);
	MOVF       ADXL_Read_b1_L0+0, 0
	MOVWF      R0+1
	CLRF       R0+0
	MOVF       ADXL_Read_b0_L0+0, 0
	IORWF      R0+0, 1
	MOVLW      0
	IORWF      R0+1, 1
	MOVF       FARG_ADXL_Read_px+0, 0
	MOVWF      FSR
	MOVF       R0+0, 0
	MOVWF      INDF+0
	MOVF       R0+1, 0
	INCF       FSR, 1
	MOVWF      INDF+0
;driveGuarian.c,62 :: 		*py = (signed int)((b3 << 8) | b2);
	MOVF       ADXL_Read_b3_L0+0, 0
	MOVWF      R0+1
	CLRF       R0+0
	MOVF       ADXL_Read_b2_L0+0, 0
	IORWF      R0+0, 1
	MOVLW      0
	IORWF      R0+1, 1
	MOVF       FARG_ADXL_Read_py+0, 0
	MOVWF      FSR
	MOVF       R0+0, 0
	MOVWF      INDF+0
	MOVF       R0+1, 0
	INCF       FSR, 1
	MOVWF      INDF+0
;driveGuarian.c,63 :: 		*pz = (signed int)((b5 << 8) | b4);
	MOVF       ADXL_Read_b5_L0+0, 0
	MOVWF      R0+1
	CLRF       R0+0
	MOVF       ADXL_Read_b4_L0+0, 0
	IORWF      R0+0, 1
	MOVLW      0
	IORWF      R0+1, 1
	MOVF       FARG_ADXL_Read_pz+0, 0
	MOVWF      FSR
	MOVF       R0+0, 0
	MOVWF      INDF+0
	MOVF       R0+1, 0
	INCF       FSR, 1
	MOVWF      INDF+0
;driveGuarian.c,64 :: 		}
L_end_ADXL_Read:
	RETURN
; end of _ADXL_Read

_main:

;driveGuarian.c,66 :: 		void main() {
;driveGuarian.c,71 :: 		ADCON1 = 0x07;
	MOVLW      7
	MOVWF      ADCON1+0
;driveGuarian.c,74 :: 		TRISB = 0x00;
	CLRF       TRISB+0
;driveGuarian.c,75 :: 		PORTB = 0x00;
	CLRF       PORTB+0
;driveGuarian.c,79 :: 		TRISC = 0x00;
	CLRF       TRISC+0
;driveGuarian.c,80 :: 		TRISC.B3 = 1;
	BSF        TRISC+0, 3
;driveGuarian.c,81 :: 		TRISC.B4 = 1;
	BSF        TRISC+0, 4
;driveGuarian.c,82 :: 		PORTC = 0x00;
	CLRF       PORTC+0
;driveGuarian.c,84 :: 		ax_prev = 0;
	CLRF       _ax_prev+0
	CLRF       _ax_prev+1
;driveGuarian.c,89 :: 		LED = 1; Delay_ms(500); LED = 0; Delay_ms(300);
	BSF        PORTB+0, 0
	MOVLW      13
	MOVWF      R11+0
	MOVLW      175
	MOVWF      R12+0
	MOVLW      182
	MOVWF      R13+0
L_main1:
	DECFSZ     R13+0, 1
	GOTO       L_main1
	DECFSZ     R12+0, 1
	GOTO       L_main1
	DECFSZ     R11+0, 1
	GOTO       L_main1
	NOP
	BCF        PORTB+0, 0
	MOVLW      8
	MOVWF      R11+0
	MOVLW      157
	MOVWF      R12+0
	MOVLW      5
	MOVWF      R13+0
L_main2:
	DECFSZ     R13+0, 1
	GOTO       L_main2
	DECFSZ     R12+0, 1
	GOTO       L_main2
	DECFSZ     R11+0, 1
	GOTO       L_main2
	NOP
	NOP
;driveGuarian.c,90 :: 		LED = 1; Delay_ms(500); LED = 0; Delay_ms(300);
	BSF        PORTB+0, 0
	MOVLW      13
	MOVWF      R11+0
	MOVLW      175
	MOVWF      R12+0
	MOVLW      182
	MOVWF      R13+0
L_main3:
	DECFSZ     R13+0, 1
	GOTO       L_main3
	DECFSZ     R12+0, 1
	GOTO       L_main3
	DECFSZ     R11+0, 1
	GOTO       L_main3
	NOP
	BCF        PORTB+0, 0
	MOVLW      8
	MOVWF      R11+0
	MOVLW      157
	MOVWF      R12+0
	MOVLW      5
	MOVWF      R13+0
L_main4:
	DECFSZ     R13+0, 1
	GOTO       L_main4
	DECFSZ     R12+0, 1
	GOTO       L_main4
	DECFSZ     R11+0, 1
	GOTO       L_main4
	NOP
	NOP
;driveGuarian.c,93 :: 		BUZZER = 1; Delay_ms(500); BUZZER = 0; Delay_ms(300);
	BSF        PORTB+0, 1
	MOVLW      13
	MOVWF      R11+0
	MOVLW      175
	MOVWF      R12+0
	MOVLW      182
	MOVWF      R13+0
L_main5:
	DECFSZ     R13+0, 1
	GOTO       L_main5
	DECFSZ     R12+0, 1
	GOTO       L_main5
	DECFSZ     R11+0, 1
	GOTO       L_main5
	NOP
	BCF        PORTB+0, 1
	MOVLW      8
	MOVWF      R11+0
	MOVLW      157
	MOVWF      R12+0
	MOVLW      5
	MOVWF      R13+0
L_main6:
	DECFSZ     R13+0, 1
	GOTO       L_main6
	DECFSZ     R12+0, 1
	GOTO       L_main6
	DECFSZ     R11+0, 1
	GOTO       L_main6
	NOP
	NOP
;driveGuarian.c,96 :: 		ADXL_Init();
	CALL       _ADXL_Init+0
;driveGuarian.c,97 :: 		Delay_ms(200);
	MOVLW      6
	MOVWF      R11+0
	MOVLW      19
	MOVWF      R12+0
	MOVLW      173
	MOVWF      R13+0
L_main7:
	DECFSZ     R13+0, 1
	GOTO       L_main7
	DECFSZ     R12+0, 1
	GOTO       L_main7
	DECFSZ     R11+0, 1
	GOTO       L_main7
	NOP
	NOP
;driveGuarian.c,99 :: 		while (1) {
L_main8:
;driveGuarian.c,100 :: 		ADXL_Read(&ax, &ay, &az);
	MOVLW      _ax+0
	MOVWF      FARG_ADXL_Read_px+0
	MOVLW      _ay+0
	MOVWF      FARG_ADXL_Read_py+0
	MOVLW      _az+0
	MOVWF      FARG_ADXL_Read_pz+0
	CALL       _ADXL_Read+0
;driveGuarian.c,102 :: 		danger = 0;
	CLRF       main_danger_L0+0
;driveGuarian.c,105 :: 		delta = ax - ax_prev;
	MOVF       _ax_prev+0, 0
	SUBWF      _ax+0, 0
	MOVWF      R1+0
	MOVF       _ax_prev+1, 0
	BTFSS      STATUS+0, 0
	ADDLW      1
	SUBWF      _ax+1, 0
	MOVWF      R1+1
	MOVF       R1+0, 0
	MOVWF      main_delta_L0+0
	MOVF       R1+1, 0
	MOVWF      main_delta_L0+1
;driveGuarian.c,106 :: 		if (delta < 0) delta = -delta;
	MOVLW      128
	XORWF      R1+1, 0
	MOVWF      R0+0
	MOVLW      128
	SUBWF      R0+0, 0
	BTFSS      STATUS+0, 2
	GOTO       L__main22
	MOVLW      0
	SUBWF      R1+0, 0
L__main22:
	BTFSC      STATUS+0, 0
	GOTO       L_main10
	MOVF       main_delta_L0+0, 0
	SUBLW      0
	MOVWF      main_delta_L0+0
	MOVF       main_delta_L0+1, 0
	BTFSS      STATUS+0, 0
	ADDLW      1
	CLRF       main_delta_L0+1
	SUBWF      main_delta_L0+1, 1
L_main10:
;driveGuarian.c,107 :: 		if (delta > SEUIL_BRUTAL) {
	MOVLW      128
	MOVWF      R0+0
	MOVLW      128
	XORWF      main_delta_L0+1, 0
	SUBWF      R0+0, 0
	BTFSS      STATUS+0, 2
	GOTO       L__main23
	MOVF       main_delta_L0+0, 0
	SUBLW      50
L__main23:
	BTFSC      STATUS+0, 0
	GOTO       L_main11
;driveGuarian.c,108 :: 		danger = 1;
	MOVLW      1
	MOVWF      main_danger_L0+0
;driveGuarian.c,109 :: 		}
L_main11:
;driveGuarian.c,112 :: 		ay_abs = (ay < 0) ? -ay : ay;
	MOVLW      128
	XORWF      _ay+1, 0
	MOVWF      R0+0
	MOVLW      128
	SUBWF      R0+0, 0
	BTFSS      STATUS+0, 2
	GOTO       L__main24
	MOVLW      0
	SUBWF      _ay+0, 0
L__main24:
	BTFSC      STATUS+0, 0
	GOTO       L_main12
	MOVF       _ay+0, 0
	SUBLW      0
	MOVWF      ?FLOC___mainT38+0
	MOVF       _ay+1, 0
	BTFSS      STATUS+0, 0
	ADDLW      1
	CLRF       ?FLOC___mainT38+1
	SUBWF      ?FLOC___mainT38+1, 1
	GOTO       L_main13
L_main12:
	MOVF       _ay+0, 0
	MOVWF      ?FLOC___mainT38+0
	MOVF       _ay+1, 0
	MOVWF      ?FLOC___mainT38+1
L_main13:
;driveGuarian.c,113 :: 		if (ay_abs > SEUIL_INCLINAISON) {
	MOVLW      128
	MOVWF      R0+0
	MOVLW      128
	XORWF      ?FLOC___mainT38+1, 0
	SUBWF      R0+0, 0
	BTFSS      STATUS+0, 2
	GOTO       L__main25
	MOVF       ?FLOC___mainT38+0, 0
	SUBLW      50
L__main25:
	BTFSC      STATUS+0, 0
	GOTO       L_main14
;driveGuarian.c,114 :: 		danger = 1;
	MOVLW      1
	MOVWF      main_danger_L0+0
;driveGuarian.c,115 :: 		}
L_main14:
;driveGuarian.c,118 :: 		if (danger) {
	MOVF       main_danger_L0+0, 0
	BTFSC      STATUS+0, 2
	GOTO       L_main15
;driveGuarian.c,119 :: 		LED    = 1;
	BSF        PORTB+0, 0
;driveGuarian.c,120 :: 		BUZZER = 1;
	BSF        PORTB+0, 1
;driveGuarian.c,121 :: 		} else {
	GOTO       L_main16
L_main15:
;driveGuarian.c,122 :: 		LED    = 0;
	BCF        PORTB+0, 0
;driveGuarian.c,123 :: 		BUZZER = 0;
	BCF        PORTB+0, 1
;driveGuarian.c,124 :: 		}
L_main16:
;driveGuarian.c,126 :: 		ax_prev = ax;
	MOVF       _ax+0, 0
	MOVWF      _ax_prev+0
	MOVF       _ax+1, 0
	MOVWF      _ax_prev+1
;driveGuarian.c,127 :: 		Delay_ms(100);
	MOVLW      3
	MOVWF      R11+0
	MOVLW      138
	MOVWF      R12+0
	MOVLW      85
	MOVWF      R13+0
L_main17:
	DECFSZ     R13+0, 1
	GOTO       L_main17
	DECFSZ     R12+0, 1
	GOTO       L_main17
	DECFSZ     R11+0, 1
	GOTO       L_main17
	NOP
	NOP
;driveGuarian.c,128 :: 		}
	GOTO       L_main8
;driveGuarian.c,129 :: 		}
L_end_main:
	GOTO       $+0
; end of _main
