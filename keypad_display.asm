; ========================================================= 

; created: 2025 

; Tahsan Rahman

=============================== 

  

        ORG 0000h 

        LJMP START 

  

; CONTROL PINS 

RDpin   EQU 0B3h 

WRpin   EQU 0B2h 

A0pin   EQU 0B5h 

A1pin   EQU 0B4h 

  

BLANK   EQU 00h      

  

KEY_FLAG EQU 20h 

  

; SEGMENT TABLE  

  

        ORG 8000h 

KCODE0: DB 3Fh,06h,5Bh,71h     ; 1 2 3 F 

KCODE1: DB 66h,6Dh,7Dh,79h     ; 4 5 6 E 

KCODE2: DB 07h,7Fh,6Fh,5Eh     ; 7 8 9 D 

KCODE3: DB 77h,3Fh,7Ch,58h     ; A 0 B C 

  

; PROGRAM START 

        ORG 8100h 

START: 

  

    ; Configure 8255 

    SETB A1pin 

    SETB A0pin 

    MOV A,#81h 

    MOV P1,A 

    ACALL WRITE 

  

    ; Clear Ports 

    CLR A1pin 

    CLR A0pin 

    MOV A,#00h 

    MOV P1,A 

    ACALL WRITE 

  

    CLR A1pin 

    SETB A0pin 

    MOV A,#00h 

    MOV P1,A 

    ACALL WRITE 

  

    SETB A1pin 

    CLR A0pin 

    MOV A,#00h 

    MOV P1,A 

    ACALL WRITE 

  

    ; Clear display buffers 

    MOV R0,#BLANK 

    MOV R1,#BLANK 

    MOV R2,#BLANK 

    MOV R3,#BLANK 

    CLR KEY_FLAG 

  

MAIN_LOOP: 

    ACALL DISPLAY 

    ACALL SCAN_KEYS 

    SJMP MAIN_LOOP 

  

; WRITE / READ 

WRITE: 

    CLR WRpin 

    NOP 

    SETB WRpin 

    RET 

  

READ: 

    CLR RDpin 

    NOP 

    MOV A,P1 

    SETB RDpin 

    RET 

  

WR_PA: 

    CLR A1pin 

    CLR A0pin 

    MOV P1,A 

    ACALL WRITE 

    RET 

  

WR_PB: 

    CLR A1pin 

    SETB A0pin 

    MOV P1,A 

    ACALL WRITE 

    RET 

  

; DISPLAY 

DISPLAY: 

  

    ; Digit 0 

    MOV A,R0 

    ACALL WR_PA 

    MOV A,#01h 

    ACALL WR_PB 

    ACALL DELAY 

    MOV A,#00h 

    ACALL WR_PB 

  

    ; Digit 1 

    MOV A,R1 

    ACALL WR_PA 

    MOV A,#02h 

    ACALL WR_PB 

    ACALL DELAY 

    MOV A,#00h 

    ACALL WR_PB 

  

    ; Digit 2 

    MOV A,R2 

    ACALL WR_PA 

    MOV A,#04h 

    ACALL WR_PB 

    ACALL DELAY 

    MOV A,#00h 

    ACALL WR_PB 

  

    ; Digit 3 

    MOV A,R3 

    ACALL WR_PA 

    MOV A,#08h 

    ACALL WR_PB 

    ACALL DELAY 

    MOV A,#00h 

    ACALL WR_PB 

  

    RET 

  

  

; DELAYS 

DELAY: 

    MOV R7,#200 

DL1: DJNZ R7,DL1 

    RET 

  

DEBOUNCE: 

    MOV R7,#10 

DB1: MOV R6,#0FFh 

DB2: DJNZ R6,DB2 

     DJNZ R7,DB1 

     RET 

  

  

; KEYPAD SCAN 

SCAN_KEYS: 

  

    ; Drive rows high 

    SETB A1pin 

    CLR A0pin 

    MOV A,#0F0h 

    MOV P1,A 

    ACALL WRITE 

  

    ; Read columns 

    SETB A1pin 

    CLR A0pin 

    ACALL READ 

    ANL A,#0Fh 

    JZ NO_KEY 

  

    ; debounce 

    JB KEY_FLAG, SCAN_END 

    SETB KEY_FLAG 

    ACALL DEBOUNCE 

  

    ; ROW 0 

    MOV DPTR,#KCODE0 

    MOV A,#10h 

    MOV P1,A 

    ACALL WRITE 

    ACALL READ 

    ANL A,#0Fh 

    JNZ ROW_FOUND 

  

    ; ROW 1 

    MOV DPTR,#KCODE1 

    MOV A,#20h 

    MOV P1,A 

    ACALL WRITE 

    ACALL READ 

    ANL A,#0Fh 

    JNZ ROW_FOUND 

  

    ; ROW 2 

    MOV DPTR,#KCODE2 

    MOV A,#40h 

    MOV P1,A 

    ACALL WRITE 

    ACALL READ 

    ANL A,#0Fh 

    JNZ ROW_FOUND 

  

    ; ROW 3 

    MOV DPTR,#KCODE3 

    MOV A,#80h 

    MOV P1,A 

    ACALL WRITE 

    ACALL READ 

    ANL A,#0Fh 

    JNZ ROW_FOUND 

  

    SJMP SCAN_END 

  

  

ROW_FOUND: 

    MOV R6,#00 

  

    CJNE A,#01h,C2 

    MOV R6,#00 

    SJMP FETCH 

  

C2: CJNE A,#02h,C3 

    MOV R6,#01 

    SJMP FETCH 

  

C3: CJNE A,#04h,C4 

    MOV R6,#02 

    SJMP FETCH 

  

C4: MOV R6,#03 

  

FETCH: 

    MOV A,R6 

    MOVC A,@A+DPTR 

  

    ; F clears 

    CJNE A,#71h,SHIFT 

    MOV R0,#BLANK 

    MOV R1,#BLANK 

    MOV R2,#BLANK 

    MOV R3,#BLANK 

    SJMP SCAN_END 

  

SHIFT: 

    MOV R7,A 

  

    MOV A,R2 

    MOV R3,A 

    MOV A,R1 

    MOV R2,A 

    MOV A,R0 

    MOV R1,A 

  

    MOV A,R7 

    MOV R0,A 

  

SCAN_END: 

    RET 

  

NO_KEY: 

    CLR KEY_FLAG 

    RET 

  

END 
