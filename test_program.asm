; Test Program: Add two numbers from memory
; This is a sample assembly program to test the CPU simulator
;
; Instructions:
; LOADM R1 M8    - Load value from memory address 8 into register R1
; LOADM R2 M7    - Load value from memory address 7 into register R2
; ADDR R3 R1 R2  - Add R1 and R2, store result in R3
; STORER R3 M8   - Store R3 value back to memory address 8
; HALT           - Stop execution
;
; Initial memory state:
;   M7 = 5
;   M8 = 10
;
; Expected result after execution:
;   M8 = 15 (5 + 10)
;   R1 = 10
;   R2 = 5
;   R3 = 15

LOADM R1 M8
LOADM R2 M7
ADDR R3 R1 R2
STORER R3 M8
HALT
