; memory_display.asm - Memory display using Irvine32
; Display memory contents in formatted hex dump

INCLUDE Irvine32.inc

EXTERN memory:BYTE

.data
    memHeader BYTE "============================================", 0Dh, 0Ah, 0
    memTitle BYTE "           MEMORY DUMP                      ", 0Dh, 0Ah, 0
    memSeparator BYTE "--------------------------------------------", 0Dh, 0Ah, 0
    memFooter BYTE "============================================", 0Dh, 0Ah, 0
    
    memColHeader BYTE " Address  | +0 +1 +2 +3 +4 +5 +6 +7", 0Dh, 0Ah, 0
    
    addrPrefix BYTE " 0x", 0
    pipeSpace BYTE " | ", 0
    space1 BYTE " ", 0

.code

;-----------------------------------------------------------------------------
; ASM_DisplayMemory - Display memory range using Irvine32
; Parameters:
;   [ebp+8] = start address (16-bit)
;   [ebp+12] = end address (16-bit)
; Returns: None
;-----------------------------------------------------------------------------
ASM_DisplayMemory PROC C
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push edx
    push esi
    
    call Crlf
    
    ; Print header
    mov edx, OFFSET memHeader
    call WriteString
    mov edx, OFFSET memTitle
    call WriteString
    mov edx, OFFSET memHeader
    call WriteString
    mov edx, OFFSET memColHeader
    call WriteString
    mov edx, OFFSET memSeparator
    call WriteString
    
    ; Get start and end addresses
    movzx esi, WORD PTR [ebp+8]     ; Start address
    movzx ebx, WORD PTR [ebp+12]    ; End address
    
    ; Align start to 8-byte boundary
    and esi, 0FFF8h
    
DisplayMemLoop:
    cmp esi, ebx
    jg DisplayMemDone
    
    ; Print address
    mov edx, OFFSET addrPrefix
    call WriteString
    mov eax, esi
    call WriteHex
    
    ; Print separator
    mov edx, OFFSET pipeSpace
    call WriteString
    
    ; Print 8 bytes
    mov ecx, 8
    
PrintBytesLoop:
    cmp esi, ebx
    jg SkipByte
    
    ; Get byte from memory
    lea edx, memory
    add edx, esi
    movzx eax, BYTE PTR [edx]
    
    ; Print byte in hex (2 digits)
    push ecx
    push eax
    
    ; Print high nibble
    mov eax, [esp]
    shr eax, 4
    and eax, 0Fh
    cmp eax, 10
    jl HighDigit
    add eax, 37                     ; 'a'-10
    jmp PrintHigh
HighDigit:
    add eax, 48                     ; '0'
PrintHigh:
    call WriteChar
    
    ; Print low nibble
    pop eax
    and eax, 0Fh
    cmp eax, 10
    jl LowDigit
    add eax, 37
    jmp PrintLow
LowDigit:
    add eax, 48
PrintLow:
    call WriteChar
    
    pop ecx
    
    ; Print space
    mov edx, OFFSET space1
    call WriteString
    
    inc esi
    dec ecx
    cmp ecx, 0
    jg PrintBytesLoop
    jmp AfterBytes
    
SkipByte:
    ; Print spaces for missing bytes
    mov edx, OFFSET space1
    call WriteString
    call WriteString
    call WriteString
    dec ecx
    cmp ecx, 0
    jg SkipByte
    
AfterBytes:
    call Crlf
    jmp DisplayMemLoop
    
DisplayMemDone:
    ; Print footer
    mov edx, OFFSET memFooter
    call WriteString
    
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret
ASM_DisplayMemory ENDP

END
