; registers_display.asm - Register display using Irvine32
; Display all CPU registers in formatted output

INCLUDE Irvine32.inc

EXTERN registers:WORD
EXTERN PC:WORD
EXTERN StackPtr:WORD
EXTERN BasePtr:WORD
EXTERN IR:WORD

.data
    regHeader BYTE "========== REGISTERS ==========", 0Dh, 0Ah, 0
    regFooter BYTE "-------------------------------", 0Dh, 0Ah, 0
    regEnd BYTE "===============================", 0Dh, 0Ah, 0
    
    regPrefix BYTE "  R", 0
    colonSpace BYTE ": 0x", 0
    spaces2 BYTE "  ", 0
    spaces4 BYTE "    ", 0
    
    pcLabel BYTE "  PC: 0x", 0
    irLabel BYTE "  IR: 0x", 0
    spLabel BYTE "  SP: 0x", 0
    bpLabel BYTE "  BP: 0x", 0
    
    hexBuffer BYTE 8 DUP(0)

.code

;-----------------------------------------------------------------------------
; ASM_DisplayRegisters - Display all registers using Irvine32
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_DisplayRegisters PROC C
    push eax
    push ebx
    push ecx
    push edx
    push esi
    
    ; Print header
    mov edx, OFFSET regHeader
    call WriteString
    
    ; Display R0-R15 in rows of 4
    xor ecx, ecx                    ; Counter
    lea esi, registers
    
DisplayLoop:
    cmp ecx, 16
    jge DisplaySpecial
    
    ; Print "  R"
    mov edx, OFFSET regPrefix
    call WriteString
    
    ; Print register number (0-15)
    mov eax, ecx
    call WriteDec
    
AfterRegNum:
    ; Print ": 0x"
    mov edx, OFFSET colonSpace
    call WriteString
    
    ; Print register value (16-bit - show as 0x0000 format)
    xor eax, eax
    mov ax, WORD PTR [esi]
    and eax, 0FFFFh  ; Ensure only 16 bits
    call WriteHex
    
    ; Print spacing or newline
    inc ecx
    push eax
    push edx
    mov eax, ecx
    mov ebx, 4
    xor edx, edx
    div ebx
    cmp edx, 0
    pop edx
    pop eax
    jne PrintSpaces
    call Crlf
    jmp NextReg
    
PrintSpaces:
    mov edx, OFFSET spaces2
    call WriteString
    
NextReg:
    add esi, 2
    jmp DisplayLoop
    
DisplaySpecial:
    ; Print separator
    mov edx, OFFSET regFooter
    call WriteString
    
    ; Print PC
    mov edx, OFFSET pcLabel
    call WriteString
    movzx eax, PC
    call WriteHex
    
    ; Print 2 spaces
    mov edx, OFFSET spaces2
    call WriteString
    
    ; Print IR
    mov edx, OFFSET irLabel
    call WriteString
    movzx eax, IR
    call WriteHex
    call Crlf
    
    ; Print StackPtr
    mov edx, OFFSET spLabel
    call WriteString
    movzx eax, StackPtr
    call WriteHex
    
    ; Print 2 spaces
    mov edx, OFFSET spaces2
    call WriteString
    
    ; Print BasePtr
    mov edx, OFFSET bpLabel
    call WriteString
    movzx eax, BasePtr
    call WriteHex
    call Crlf
    
    ; Print footer
    mov edx, OFFSET regEnd
    call WriteString
    
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
ASM_DisplayRegisters ENDP

END
