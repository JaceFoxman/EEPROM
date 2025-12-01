; EEPROM
; JASON PERMANN
; RCET 3375
; 5th Semester
; Fall
; Program/Project
; 
    
;Device Setup
;-------------------------------------------------------------------------------

; Configuration
; PIC16F883 Configuration Bit Settings

; Assembly source line config statements

; CONFIG1
  CONFIG  FOSC = XT	   
  CONFIG  WDTE = OFF            ; Watchdog Timer Enable bit (WDT disabled and can be enabled by SWDTEN bit of the WDTCON register)
  CONFIG  PWRTE = OFF           ; Power-up Timer Enable bit (PWRT disabled)
  CONFIG  MCLRE = ON            ; RE3/MCLR pin function select bit (RE3/MCLR pin function is MCLR)
  CONFIG  CP = OFF              ; Code Protection bit (Program memory code protection is disabled)
  CONFIG  CPD = OFF             ; Data Code Protection bit (Data memory code protection is disabled)
  CONFIG  BOREN = OFF           ; Brown Out Reset Selection bits (BOR disabled)
  CONFIG  IESO = OFF            ; Internal External Switchover bit (Internal/External Switchover mode is disabled)
  CONFIG  FCMEN = OFF           ; Fail-Safe Clock Monitor Enabled bit (Fail-Safe Clock Monitor is disabled)
  CONFIG  LVP = OFF             ; Low Voltage Programming Enable bit (RB3 pin has digital I/O, HV on MCLR must be used for programming)

; CONFIG2
  CONFIG  BOR4V = BOR40V        ; Brown-out Reset Selection bit (Brown-out Reset set to 4.0V)
  CONFIG  WRT = OFF             ; Flash Program Memory Self Write Enable bits (Write protection off)

// config statements should precede project file includes.
#include <xc.inc>

    
; Include Statements

; Code Section
;-------------------------------------------------------------------------------
    
; Register/Variable Setup
    W_SAVE	    EQU 0x20 ;General Purpouse register for saving values during interrupt
    STAT_SAVE	    EQU 0x21 ;General Purpouse register for saving values during interrupt 
    INTERVAL	    EQU	0x22
    BLINK	    EQU	0x23
    REG_WRITE	    EQU 0x24
    COUNT3	    EQU 0x25
    COUNT2	    EQU 0x26
    COUNT1	    EQU 0x27
    READ_SAVE	    EQU 0x28
      
 ;Asign A Value To A Variable
 
; Start Of Program
    PSECT resetVect,class=CODE,delta=2	;Reset Vector Adress
    GOTO Start 

    PSECT isrVect,class=CODE,delta=2
    GOTO INTERUPT_HANDLER
    
    
; Setup Code That Runs Once At Power Up/Reset
    PSECT code,class=CODE,delta=2
Start:
    ;BANK 3
    BSF	    STATUS,5    ;Set RP0 to 1
    BSF	    STATUS,6    ;Set RP1 to 1
    MOVLW   0x00	;Move (0000|0000) to w
    MOVWF   ANSEL	;Enable Analog Input for AN0
    CLRF    ANSELH	;Disables Analog inputs for Higer level bits
    MOVLW   0x80	;move (1000|0000) to w
    MOVWF   OPTION_REG  ;Disable pull ups/ set timer 0 to WDT 1:1
   ;----------------
   ;BANK 2
    BSF	    STATUS,6    ;Set RP0 to 1
    BCF	    STATUS,5    ;Set RP1 to 0
    CLRF    CM2CON1     ;Disabels Comparator C2 Control Register 1
    CLRF    CM2CON0	;Disables Comparator C2 Control Register 0
    CLRF    CM1CON0	;Disables Comparator C1 Control Register 0
    ;---------------
    ;BANK 1
    BSF	    STATUS,5    ;Set RP0 to 1
    BCF	    STATUS,6    ;Set RP1 to 0
    MOVLW   0x00	;Move (0000|0000) to w
    MOVWF   IOCB	;Disable Interrupt on change PORTB
    MOVLW   0x10	;Move (0001|0000) to w
    MOVWF   PIE2	;Enable EEPROM write interrupt
    CLRF    PSTRCON     ;Disable Pulse Sterring Control Register
    CLRF    PCON	;Disable BOR/Power-on-Reset/Brown-out reset
    CLRF    ADCON1	;Left justify ADC result, use VSS and VDD as reference voltages
    MOVLW   0x00        ;Move (0000|0000) to w
    MOVWF   WPUB        ;Disable Pull-Ups
    MOVLW   0x07	;Move (0000|0111) to w
    MOVWF   TRISA	;Set bit <0-2> as inputs
    MOVLW   0xF0        ;Move (1111|0000) to w
    MOVWF   TRISB       ;Enable Outputs for bit <4-7>
    MOVLW   0x00	;Move (0000|0000) to w
    MOVWF   TRISC       ;Make all PORTC outputs
    ;---------------
    ;BANK 0
    BCF	    STATUS,5    ;Set RP0 to 0
    BCF	    STATUS,6    ;Set RP1 to 0
    CLRF    SSPCON      ;Disables I^2C  bits and stuff
    CLRF    T1CON       ;Timer control disabled
    CLRF    CCP1CON     ;PWM1 control disabled
    CLRF    CCP2CON     ;PWM2 control disabled
    MOVLW   0x00	;Move (0100|0001) to w
    CLRF    ADCON0	;Disable ADC
    MOVLW   0x00	;Move (0000|0000) to w
    MOVWF   PORTA	;Set PORTA to all 0 at start up
    MOVLW   0x00	;Move (0000|0000)
    MOVWF   PORTB	;Set PORTB to all 0 at start up
    MOVLW   0x00	;Move (0000|0000) to w
    MOVWF   PORTC       ;Set PORTC to all 0 at start up

;-------------------------------------------------------------------------------        
    TIMER2_SETUP: 
    MOVLW   0x00	;move (0000|0000) to w
    MOVWF   PIR1	;Set TMR2 flag to 0 at set up
    
    MOVLW   0x00	;move (0000|0000) to w
    MOVWF   TMR2	;Start TMR2 at 0x00 at startup
    
    MOVLW   0x00	;move (0000|0000) to w
    MOVWF   T2CON	;Keep TMR2 off until ready
    
    BSF	    STATUS,5    ;Set RP0 to 1
    BCF	    STATUS,6    ;Set RP1 to 0
    
    MOVLW   0x02	;move (0000|0010) to w
    MOVWF   PIE1	;Enable TMR2 interupt flag
    
    MOVLW   0xFF	;move (1111|1111) to w
    MOVWF   PR2		;Set count so that TMR2 compares itself too at max, 0xFF
    
    MOVLW   0xC0	;move (0000|0000) to w
    MOVWF   INTCON	;Keep off for now 
   
    BCF	    STATUS,5    ;Set RP0 to 0
    BCF	    STATUS,6    ;Set RP1 to 0
   
    MOVLW   0x7F	;Move (0111|1111) to w
    MOVWF   T2CON	;Set Prescaler to 1:16, Postscaler to 1:16, Turn on TRM2
    
    MOVLW   0x0F	;Move (0000|1111) to w
    MOVWF   INTERVAL	;Pre set value needed for 1s interval (15 ticks of TMR2)
    
    MOVLW   0x01	;Move (0000|0001) to w
    MOVWF   BLINK	;Value set to XOR check (decides if display is blank or "S")   
    
    MOVLW   0x00	;
    MOVWF   REG_WRITE	;
;------------------------------------------------------------------------------- 
    MAIN:    
    BCF	    STATUS,5	    ;Set RP0 to 0
    BCF	    STATUS,6	    ;Set RP1 to 0 
    
    BTFSC   PORTA,0	    ;Check if START button was pressed
    GOTO    KEYPAD	    ;Run WRITE sequence
    
    BTFSC   PORTA,2	    ;Check if READ button was pressed
    GOTO    REPLAY	    ;Run REPLAY sequence
    
    BTFSC   PORTB,1	    ;Check user flag for blinking "S"
    CALL    BLINK_DECIDE    ;Run Blinking "S" sequence
    
    GOTO    MAIN	    ;Loop MAIN    
;-------------------------------------------------------------------------------
    INTERUPT_HANDLER:
    MOVWF   W_SAVE	;Move w to w_Save
    MOVF    STATUS,0	;Move Status to w
    MOVWF   STAT_SAVE	;Move w to Stat_Save
    
    BTFSC   PIR1,1	;Check TMR2 interrupt flag skip if 0
    CALL    ONE_SECOND	;Set user flag to handle process in main
    
    CLRF    PIR1	;clear all interrupt flags
    
    MOVF    STAT_SAVE,0	;Move STAT_SAVE to w
    MOVWF   STATUS	;Move w to STATUS
    MOVF    W_SAVE,0	;Move w_SAVE to w
      
    RETFIE		;Return from interupt, renable Global interrupts
;-------------------------------------------------------------------------------        
    BLINK_DECIDE:
    MOVF    BLINK,0	;Move Value of BLINK to W (Preset value 0x01)
    XORLW   0x01	;If W=(0x01) then STATUS,2 = 1|If W=(0x00) then STATUS,2 = 0
    BTFSC   STATUS,2	;Check "Zero" bit after XOR function
    BSF	    PORTB,2	;If W=(0x01) then user flag for displaying "S" is set
    MOVWF   BLINK	;Move new value of W after XOR to BLINK for next check
    BCF	    STATUS,2	;Clear "Zero" bit for next check
    GOTO    DISPLAY_S	;Run Display sequence
    
    DISPLAY_S:
    MOVLW   0x0F	;Move (0000|1111) to w
    MOVWF   INTERVAL	;Reset value needed for 1s interval (15 ticks of TMR2)
    
    MOVLW   0x00	;Move (0000|0000) to w (Will Display a Blank)
    BTFSC   PORTB,2	;If user flag is a 1 then Display "S" (Next Line)
    MOVLW   0x53	;Move (0101|0011) to w (will Display a "S")
    MOVWF   PORTC	;Display S in 1s intervals while waiting 
    
    BCF	    PORTB,1	;Clear 1s interval user flag
    BCF	    PORTB,2	;Clear display "S" user flag 
    
    RETURN		;Return to Main
    
    ONE_SECOND:
    DECFSZ  INTERVAL	;Decrement INTERVAL register, if 0 when cheked skip line
    GOTO    NOT_READY	;If INTERVAL is not 0 run NOT READY sequence
    BSF	    PORTB,1	;Set use flag for Blinking "S"
    RETURN		;Return to interupt handler
    
    NOT_READY:
    RETURN		;Return to interupt handler
    
    EEPROM_SAVE:
    MOVWF   PORTC	;Display current KEYPAD value on DOT MATRIX DISPLAY
    MOVF    REG_WRITE,0	;Grab current register value and move to w
    
    BSF	    STATUS,6    ;Set RP0 to 1
    BCF	    STATUS,5    ;Set RP1 to 0
    
    MOVWF   EEADR	;Write Address
    
    BCF	    STATUS,5    ;Set RP0 to 0
    BCF	    STATUS,6    ;Set RP1 to 0
    
    MOVF    PORTC,0	;Grab the KEYPAD value pressed so it can be saved
    
    BSF	    STATUS,6    ;Set RP0 to 1
    BCF	    STATUS,5    ;Set RP1 to 0
    
    MOVWF   EEDATA	;Write Data (Current value in PORTC)
    
    BSF	    STATUS,5    ;Set RP0 to 1
    BSF	    STATUS,6    ;Set RP1 to 1
    
    BCF	    EECON1,7	;Accsess DATA memory
    BSF	    EECON1,2	;Allows Write cycles to EEPROM
    
    MOVLW   0x55	;Move (0101|0101) to W
    MOVWF   EECON2	;Write 55h to EECON2 (Part of Write start sequence)
    
    MOVLW   0xAA	;Move (1010|1010) to W
    MOVWF   EECON2	;Write AAh to EECON2 (Part of Write start sequence)
    
    BSF	    EECON1,1	;Initiate a Write cycle (bit clears on its own)
    
    BCF	    STATUS,5    ;Set RP0 to 0
    BCF	    STATUS,6    ;Set RP1 to 0
    
    BTFSS   PIR2,4	;Check EEIF (EEPROM Write operation complete)
    GOTO    $-1		;Continously check until EEPROM write is complete
    BCF	    PIR2,4	;Clear EEIF Flag
    
    BSF	    STATUS,5    ;Set RP0 to 1
    BSF	    STATUS,6    ;Set RP1 to 1
    
    BCF	    EECON1,2	;Inhibit write cycles to EEPROM 
    
    BCF	    STATUS,5    ;Set RP0 to 0
    BCF	    STATUS,6    ;Set RP1 to 0
    
    BSF	    PORTA,7	;Set User flag
    
    BSF	    STATUS,5    ;Set RP0 to 1
    BSF	    STATUS,6    ;Set RP1 to 1

    BSF	    EECON1,7	;Accsess Program Memory
    
    BCF	    STATUS,5    ;Set RP0 to 0
    BCF	    STATUS,6    ;Set RP1 to 0
  
    RETURN		;Return to KEYPAD code

    INCREMENT_ADRESS:
    INCF    REG_WRITE,1	;After every saved value increment REG_WRITE 
			;so new address is ready for next save
			
    MOVF    REG_WRITE,0	;Move REG_WRITE to W
    XORLW   0x0A	;XOR W with 0x0A to see if 10 saves have occured
    BCF	    PORTA,7	;Clear user flag for checking if a save occured
    XORLW   0x0A	;Set W back to origional Value
    MOVWF   REG_WRITE	;Move Current Adress back to REG_WRITE
    RETURN		;RETURN
    
    KEYPAD:
    BCF	    STATUS,5    ;Set RP0 to 0
    BCF	    STATUS,6    ;Set RP1 to 0
   
    MOVLW   0x00	;Move (0111|1111) to W
    MOVWF   T2CON	;Set Prescaler to 1:16, Postscaler to 1:16, Turn on TRM2
    
    MOVLW   0x00	;Move (0000|0000) to W
    MOVWF   INTCON	;Disable Global and Periferal interupts
    
    MOVLW   0x08	;Turn RB3 high (0000|1000) turns on pin 5 on Key pad
    MOVWF   PORTB	;SET ROW 4
    MOVLW   0x46	;LOAD HEX (0011|0000) to w
    BTFSC   PORTB,7	;CHECK COLUM 4 (1000|0000) bit RB7
    CALL    EEPROM_SAVE	;If 1 "F" is pressed
    MOVLW   0x45	;LOAD HEX (0010|1101) to w
    BTFSC   PORTB,6	;CHECK COLUM 3 (0100|0000) bit RB6
    CALL    EEPROM_SAVE	;If 1 "E" is pressed
    MOVLW   0x44	;LOAD HEX (0011|1010) to w
    BTFSC   PORTB,5	;CHECK COLUM 2 (0010|0000) bit RB5
    CALL    EEPROM_SAVE	;If 1 "D" is pressed
    MOVLW   0x43	;LOAD HEX (0011|0100) to w
    BTFSC   PORTB,4	;CHECK COLUM 1 (0001|0000) bit RB4
    CALL    EEPROM_SAVE	;If 1 "C" is pressed
    
    MOVLW   0x04	;Turn RB2 high (0000|0100) turns on pin 6 on Key pad
    MOVWF   PORTB	;SET ROW 3
    MOVLW   0x42	;LOAD HEX (0010|0001) to w
    BTFSC   PORTB,7	;CHECK COLUM 4 (1000|0000) bit RB7
    CALL    EEPROM_SAVE	;If 1 "B" is pressed
    MOVLW   0x41	;LOAD HEX (0001|1110) to w
    BTFSC   PORTB,6	;CHECK COLUM 3 (0100|0000) bit RB6
    CALL    EEPROM_SAVE	;If 1 "A" is pressed
    MOVLW   0x39	;LOAD HEX (0001|1001) to w
    BTFSC   PORTB,5	;CHECK COLUM 2 (0010|0000) bit RB5
    CALL    EEPROM_SAVE	;If 1 "9" is pressed 
    MOVLW   0x38	;LOAD HEX (0001|1000) to w
    BTFSC   PORTB,4	;CHECK COLUM 1 (0001|0000) bit RB4
    CALL    EEPROM_SAVE	;If 1 "8" is pressed
    
    MOVLW   0x02	;Turn RB1 high (0000|0010) turns on pin 7 on Key pad
    MOVWF   PORTB	;SET ROW 2
    MOVLW   0x37	;LOAD HEX (0001|0101) to w
    BTFSC   PORTB,7	;CHECK COLUM 4 (1000|0000) bit RB7
    CALL    EEPROM_SAVE	;If 1 "7" is pressed
    MOVLW   0x36	;LOAD HEX (0001|0010) to w
    BTFSC   PORTB,6	;CHECK COLUM 3 (0100|0000) bit RB6
    CALL    EEPROM_SAVE	;If 1 "6" is pressed
    MOVLW   0x35	;LOAD HEX (0000|1111) to w
    BTFSC   PORTB,5	;CHECK COLUM 2 (0010|0000) bit RB5
    CALL    EEPROM_SAVE	;If 1 "5" is pressed
    MOVLW   0x34	;LOAD HEX (0000|1100) to w
    BTFSC   PORTB,4	;CHECK COLUM 1 (0001|0000) bit 4
    CALL    EEPROM_SAVE	;If 1 "4" is pressed
    
    MOVLW   0x01	;Turn RB0 high (0000|0001) turns on pin 8 on Key pad
    MOVWF   PORTB	;SET ROW 1
    MOVLW   0x33	;LOAD HEX (0000|1001) to w
    BTFSC   PORTB,7	;CHECK COLUM 4 (1000|0000) bit RB7
    CALL    EEPROM_SAVE	;If 1 "3" is pressed
    MOVLW   0x32	;LOAD HEX (0000|0110) to w
    BTFSC   PORTB,6	;CHECK COLUM 3 (0100|0000) bit RB6
    CALL    EEPROM_SAVE	;If 1 "2" is pressed
    MOVLW   0x31	;LOAD HEX (0000|0011) to w
    BTFSC   PORTB,5	;CHECK COLUM 2 (0010|0000) bit RB5
    CALL    EEPROM_SAVE	;If 1 "1" is pressed
    MOVLW   0x30	;LOAD HEX (0000|0000) to w
    BTFSC   PORTB,4	;CHECK COLUM 1 (0001|0000) bit RB4
    CALL    EEPROM_SAVE ;If 1 "0" is pressed
    
    BTFSC   PORTA,7		;Check user flag to see if a key was pressed this cycle
    CALL    INCREMENT_ADRESS	;Call INCREMENT_ADRESS sequence

    BTFSC   STATUS,2		;Check if "Zero" bit was set during INCREMENT_ADRESS sequence
    GOTO    START_ADRESS	;Goto START_ADRESS sequence
    
    BTFSC   PORTA,1		;Check if STOP button was pressed
    GOTO    START_ADRESS	;Goto START_ADRESS sequence
    GOTO    KEYPAD		;Loop KEYPAD seqeunce until Adress = 10 or STOP button pressed
    
    START_ADRESS:
    BCF	    STATUS,5    ;Set RP0 to 0
    BCF	    STATUS,6    ;Set RP1 to 0
    
    MOVLW   0x7F	;Move (0111|1111) to W
    MOVWF   T2CON	;Set Prescaler to 1:16, Postscaler to 1:16, Turn on TRM2
    
    MOVLW   0xC0	;move (0000|0000) to W
    MOVWF   INTCON	;Keep off for now
    
    BCF	    STATUS,2    ;Claer "Zero" bit
    
    MOVLW   0x00	;Move (0000|0000) to W
    MOVWF   REG_WRITE	;Reset Address register to 0x00 for next Write or Read
    
    GOTO    MAIN	;Go back to MAIN
    
    REPLAY:
    BCF	    STATUS,5	    ;Set RP0 to 0
    BCF	    STATUS,6	    ;Set RP1 to 0
   
    MOVLW   0x00	    ;Move (0111|1111) to w
    MOVWF   T2CON	    ;Set Prescaler to 1:16, Postscaler to 1:16, Turn on TRM2
    
    MOVLW   0x00	    ;move (0000|0000) to W
    MOVWF   INTCON	    ;Keep off for now
    
    MOVF    REG_WRITE,0	    ;Move current address to W
     
    CALL    EEPROM_READ     ;Run EEPROM_READ sequence
    
    BCF	    STATUS,5	    ;Set RP0 to 0
    BCF	    STATUS,6	    ;Set RP1 to 0
    
    MOVWF   READ_SAVE	    ;Move the value from EEDATA to READ_SAVE
    CALL    DELAY_1s	    ;Run 1s inline delay
    MOVF    READ_SAVE,0	    ;Grab value from READ_SAVE and move to W
    MOVWF   PORTC	    ;Display the Saved EEPROM data on DOT MATRIX Display
    
    INCF    REG_WRITE,1	    ;Increment the Address
    
    BTFSC   STATUS,2	    ;check the "Zero" bit
    GOTO    START_ADRESS    ;Goto START_ADRESS sequence
    
    BTFSC   PORTA,1	    ;Check to see if STOP button was pressed
    GOTO    START_ADRESS    ;Goto START_ADRESS sequence
    GOTO    REPLAY	    ;Loop REPLAy sequence until Adress = 10 or STOP button pressed 
    
    EEPROM_READ:
    BSF	    STATUS,6    ;Set RP0 to 1
    BCF	    STATUS,5    ;Set RP1 to 0
    
    MOVWF   EEADR	;Load REG_WRITE (Adress) to EEADR

    BSF	    STATUS,5    ;Set RP0 to 1
    BSF	    STATUS,6    ;Set RP1 to 1
    
    BCF	    EECON1,7	;Accsess DATA memory
    BSF	    EECON1,0	;Initiate a Read in DATA memory
    
    BSF	    STATUS,6    ;Set RP0 to 1
    BCF	    STATUS,5    ;Set RP1 to 0
    
    MOVF    EEDATA,0	;Grab the Saved DATA in the current address
    
    BSF	    STATUS,5    ;Set RP0 to 1
    BSF	    STATUS,6    ;Set RP1 to 1
    
    BTFSS   EECON1,0	;Wait until Read is done (Hardware clears EEPROM Read bit)
    GOTO    $-1		;Loop until Read is done
    
    BSF	    EECON1,7	;Move back to Program Memory
    
    RETURN		;RETURN to REPLAY sequence
    
    DELAY_1s:
    MOVLW   0x0A	;Load HEX 10
    MOVWF   COUNT3	;
    
    LOOP3:
    MOVLW   0x3C	;Load HEX 201
    MOVWF   COUNT2	;
	
    LOOP2:
    MOVLW   0x0A	;Load HEX 165
    MOVWF   COUNT1	;
	
    LOOP1:
    DECFSZ  COUNT1	;
    GOTO    LOOP1	;
    DECFSZ  COUNT2	;
    GOTO    LOOP2	;
    DECFSZ  COUNT3	;
    GOTO    LOOP3	;
    RETURN		;
    
END			;End OF Code. This Is Required