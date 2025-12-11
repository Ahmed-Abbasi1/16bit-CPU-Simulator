; flags_display.asm - Flags display using Irvine32
; Display CPU flags in formatted output

INCLUDE Irvine32.inc

EXTERN ZF:BYTE
EXTERN SF:BYTE
EXTERN CF:BYTE
EXTERN OF:BYTE

.data
    flagsHeader BYTE "========== FLAGS ==========", 0Dh, 0Ah, 0
    flagsFooter BYTE "===========================", 0Dh, 0Ah, 0
    
    zfLabel BYTE "  ZF: ", 0
    sfLabel BYTE "  SF: ", 0
    cfLabel BYTE "  CF: ", 0
    ofLabel BYTE "  OF: ", 0
    
    spaces2 BYTE "  ", 0

.code

;-----------------------------------------------------------------------------
; ASM_DisplayFlags - Display all flags using Irvine32
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_DisplayFlags PROC C
    push eax
    push edx
    
    call Crlf
    
    ; Print header
    mov edx, OFFSET flagsHeader
    call WriteString
    
    ; Print ZF
    mov edx, OFFSET zfLabel
    call WriteString
    movzx eax, ZF
    call WriteDec
    
    ; Print 2 spaces
    mov edx, OFFSET spaces2
    call WriteString
    
    ; Print SF
    mov edx, OFFSET sfLabel
    call WriteString
    movzx eax, SF
    call WriteDec
    
    ; Print 2 spaces
    mov edx, OFFSET spaces2
    call WriteString
    
    ; Print CF
    mov edx, OFFSET cfLabel
    call WriteString
    movzx eax, CF
    call WriteDec
    
    ; Print 2 spaces
    mov edx, OFFSET spaces2
    call WriteString
    
    ; Print OF
    mov edx, OFFSET ofLabel
    call WriteString
    movzx eax, OF
    call WriteDec
    call Crlf
    
    ; Print footer
    mov edx, OFFSET flagsFooter
    call WriteString
    
    pop edx
    pop eax
    ret
ASM_DisplayFlags ENDP

END
