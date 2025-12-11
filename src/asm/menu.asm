; menu.asm - Complete menu system using Irvine32
; Handles all user interaction and menu display

INCLUDE Irvine32.inc

.data
    ; Menu text
    menuLine BYTE "==================================================", 0Dh, 0Ah, 0
    menuTitle BYTE "              CPU SIMULATOR MENU                  ", 0Dh, 0Ah, 0
    menuOpt1 BYTE "  1. Load Program from File                       ", 0Dh, 0Ah, 0
    menuOpt2 BYTE "  2. Enter Assembly Code Manually                 ", 0Dh, 0Ah, 0
    menuOpt3 BYTE "  3. Load Sample Program                          ", 0Dh, 0Ah, 0
    menuOpt4 BYTE "  4. Display Current State                        ", 0Dh, 0Ah, 0
    menuOpt5 BYTE "  5. Step (Execute One Instruction)               ", 0Dh, 0Ah, 0
    menuOpt6 BYTE "  6. Run (Execute All Instructions)               ", 0Dh, 0Ah, 0
    menuOpt7 BYTE "  7. Display Memory                               ", 0Dh, 0Ah, 0
    menuOpt8 BYTE "  8. Display Machine Code                         ", 0Dh, 0Ah, 0
    menuOpt9 BYTE "  9. Reset CPU                                    ", 0Dh, 0Ah, 0
    menuOpt0 BYTE "  0. Exit                                         ", 0Dh, 0Ah, 0
    
    promptChoice BYTE 0Dh, 0Ah, "Enter choice: ", 0
    msgInvalid BYTE 0Dh, 0Ah, "[ERROR] Invalid choice. Please try again.", 0Dh, 0Ah, 0
    msgPressEnter BYTE 0Dh, 0Ah, "Press Enter to continue...", 0
    
    ; State messages
    msgLoading BYTE 0Dh, 0Ah, "Loading program...", 0Dh, 0Ah, 0
    msgSuccess BYTE "[OK] Operation successful!", 0Dh, 0Ah, 0
    msgError BYTE "[ERROR] Operation failed!", 0Dh, 0Ah, 0
    
    ; Memory display prompts
    promptStartAddr BYTE 0Dh, 0Ah, "Enter start address (hex, e.g., 0x0000): ", 0
    promptEndAddr BYTE "Enter end address (hex, e.g., 0x001F): ", 0
    
    ; Execution messages
    msgStepping BYTE 0Dh, 0Ah, "-> Executing one instruction...", 0Dh, 0Ah, 0
    msgRunning BYTE 0Dh, 0Ah, "-> Running program...", 0Dh, 0Ah, 0
    msgHalted BYTE 0Dh, 0Ah, "CPU halted normally.", 0Dh, 0Ah, 0
    msgNotHalted BYTE "[ERROR] CPU is halted. Reset to continue.", 0Dh, 0Ah, 0
    
    ; Reset message
    msgReset BYTE 0Dh, 0Ah, "[OK] CPU reset successfully!", 0Dh, 0Ah, 0

.code

;-----------------------------------------------------------------------------
; ASM_PrintBanner - Print application banner
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_PrintBanner PROC C
    push edx
    
    call Crlf
    mov edx, OFFSET menuLine
    call WriteString
    mov edx, OFFSET menuTitle
    call WriteString
    mov edx, OFFSET menuLine
    call WriteString
    call Crlf
    
    pop edx
    ret
ASM_PrintBanner ENDP

;-----------------------------------------------------------------------------
; ASM_ClearScreen - Clear console screen
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_ClearScreen PROC C
    call Clrscr
    ret
ASM_ClearScreen ENDP

;-----------------------------------------------------------------------------
; ASM_DisplayMenu - Display main menu using Irvine32
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_DisplayMenu PROC C
    push edx
    
    call Crlf
    mov edx, OFFSET menuLine
    call WriteString
    
    mov edx, OFFSET menuTitle
    call WriteString
    
    mov edx, OFFSET menuLine
    call WriteString
    
    mov edx, OFFSET menuOpt1
    call WriteString
    
    mov edx, OFFSET menuOpt2
    call WriteString
    
    mov edx, OFFSET menuOpt3
    call WriteString
    
    mov edx, OFFSET menuOpt4
    call WriteString
    
    mov edx, OFFSET menuOpt5
    call WriteString
    
    mov edx, OFFSET menuOpt6
    call WriteString
    
    mov edx, OFFSET menuOpt7
    call WriteString
    
    mov edx, OFFSET menuOpt8
    call WriteString
    
    mov edx, OFFSET menuOpt9
    call WriteString
    
    mov edx, OFFSET menuOpt0
    call WriteString
    
    mov edx, OFFSET menuLine
    call WriteString
    
    pop edx
    ret
ASM_DisplayMenu ENDP

;-----------------------------------------------------------------------------
; ASM_GetMenuChoice - Get user menu choice using Irvine32
; Parameters: None
; Returns: EAX = user choice (0-9)
;-----------------------------------------------------------------------------
ASM_GetMenuChoice PROC C
    push edx
    
    mov edx, OFFSET promptChoice
    call WriteString
    
    call ReadInt                    ; Irvine32 ReadInt
    
    pop edx
    ret
ASM_GetMenuChoice ENDP

;-----------------------------------------------------------------------------
; ASM_PauseScreen - Pause and wait for Enter using Irvine32
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_PauseScreen PROC C
    push eax
    push edx
    
    mov edx, OFFSET msgPressEnter
    call WriteString
    
    call ReadChar                   ; Wait for key press
    call Crlf
    
    pop edx
    pop eax
    ret
ASM_PauseScreen ENDP

;-----------------------------------------------------------------------------
; ASM_ShowMessage - Display a message using Irvine32
; Parameters:
;   [ebp+8] = message type (0=success, 1=error, 2=info)
;   [ebp+12] = pointer to custom message string
; Returns: None
;-----------------------------------------------------------------------------
ASM_ShowMessage PROC C
    push ebp
    mov ebp, esp
    push eax
    push edx
    
    mov eax, [ebp+8]                ; Message type
    cmp eax, 0
    je ShowSuccess
    cmp eax, 1
    je ShowError
    jmp ShowCustom
    
ShowSuccess:
    mov edx, OFFSET msgSuccess
    call WriteString
    jmp MessageDone
    
ShowError:
    mov edx, OFFSET msgError
    call WriteString
    jmp MessageDone
    
ShowCustom:
    mov edx, [ebp+12]
    cmp edx, 0
    je MessageDone
    call WriteString
    
MessageDone:
    pop edx
    pop eax
    pop ebp
    ret
ASM_ShowMessage ENDP

;-----------------------------------------------------------------------------
; ASM_ShowInvalidChoice - Display invalid choice message
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_ShowInvalidChoice PROC C
    push edx
    
    mov edx, OFFSET msgInvalid
    call WriteString
    
    pop edx
    ret
ASM_ShowInvalidChoice ENDP

;-----------------------------------------------------------------------------
; ASM_ShowStepMessage - Display step execution message
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_ShowStepMessage PROC C
    push edx
    
    mov edx, OFFSET msgStepping
    call WriteString
    
    pop edx
    ret
ASM_ShowStepMessage ENDP

;-----------------------------------------------------------------------------
; ASM_ShowRunMessage - Display run execution message
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_ShowRunMessage PROC C
    push edx
    
    mov edx, OFFSET msgRunning
    call WriteString
    
    pop edx
    ret
ASM_ShowRunMessage ENDP

;-----------------------------------------------------------------------------
; ASM_ShowHaltedMessage - Display halted message
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_ShowHaltedMessage PROC C
    push edx
    
    mov edx, OFFSET msgHalted
    call WriteString
    
    pop edx
    ret
ASM_ShowHaltedMessage ENDP

;-----------------------------------------------------------------------------
; ASM_ShowNotHaltedError - Display not halted error
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_ShowNotHaltedError PROC C
    push edx
    
    mov edx, OFFSET msgNotHalted
    call WriteString
    
    pop edx
    ret
ASM_ShowNotHaltedError ENDP

;-----------------------------------------------------------------------------
; ASM_ShowResetMessage - Display reset message
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_ShowResetMessage PROC C
    push edx
    
    mov edx, OFFSET msgReset
    call WriteString
    
    pop edx
    ret
ASM_ShowResetMessage ENDP

;-----------------------------------------------------------------------------
; ASM_GetMemoryAddress - Get memory address from user
; Parameters:
;   [ebp+8] = prompt type (0=start, 1=end)
; Returns: EAX = address entered
;-----------------------------------------------------------------------------
ASM_GetMemoryAddress PROC C
    push ebp
    mov ebp, esp
    push edx
    
    mov eax, [ebp+8]
    cmp eax, 0
    je PromptStart
    
    mov edx, OFFSET promptEndAddr
    call WriteString
    jmp GetInput
    
PromptStart:
    mov edx, OFFSET promptStartAddr
    call WriteString
    
GetInput:
    call ReadInt
    
    pop edx
    pop ebp
    ret
ASM_GetMemoryAddress ENDP

END
