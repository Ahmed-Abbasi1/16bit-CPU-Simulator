; cpu_core.asm - CPU Core Operations using Irvine32
; Implements Fetch-Decode-Execute cycle in assembly

INCLUDE Irvine32.inc

.data
    ; CPU State
    PUBLIC PC, IR, StackPtr, BasePtr
    PC WORD 0                       ; Program Counter
    IR WORD 0                       ; Instruction Register
    StackPtr WORD 0FFFFh            ; Stack Pointer
    BasePtr WORD 0FFFFh             ; Base Pointer
    
    ; Registers R0-R15
    PUBLIC registers
    registers WORD 16 DUP(0)
    
    ; Flags
    PUBLIC ZF, SF, CF, OF
    ZF BYTE 0                       ; Zero Flag
    SF BYTE 0                       ; Sign Flag
    CF BYTE 0                       ; Carry Flag
    OF BYTE 0                       ; Overflow Flag
    
    ; Memory (64KB)
    PUBLIC memory
    memory BYTE 65536 DUP(0)
    
    ; Status
    PUBLIC halted, programLoaded
    halted BYTE 0
    programLoaded BYTE 0        ; 1 if program loaded, 0 if not
    
    ; Messages
    msgFetching BYTE "Fetching instruction at PC: ", 0
    msgDecoding BYTE "Decoding opcode: ", 0
    msgExecuting BYTE "Executing instruction", 0
    msgHalted BYTE "CPU Halted", 0Dh, 0Ah, 0

.code

;-----------------------------------------------------------------------------
; ASM_ResetCPU - Reset CPU to initial state
; Parameters: None
; Returns: None
;-----------------------------------------------------------------------------
ASM_ResetCPU PROC C
    push eax
    push ecx
    push edi
    
    ; Reset PC, StackPtr, BasePtr
    mov PC, 0
    mov StackPtr, 0FFFFh
    mov BasePtr, 0FFFFh
    mov IR, 0
    
    ; Clear flags
    mov ZF, 0
    mov SF, 0
    mov CF, 0
    mov OF, 0
    
    ; Clear registers
    mov ecx, 16
    lea edi, registers
    xor eax, eax
ClearRegsLoop:
    mov WORD PTR [edi], ax
    add edi, 2
    loop ClearRegsLoop
    
    ; Clear halted flag and program loaded flag
    mov halted, 0
    mov programLoaded, 0
    
    pop edi
    pop ecx
    pop eax
    ret
ASM_ResetCPU ENDP

;-----------------------------------------------------------------------------
; ASM_FetchInstruction - Fetch instruction from memory at PC
; Parameters: None
; Returns: EAX = fetched instruction (16-bit)
;-----------------------------------------------------------------------------
ASM_FetchInstruction PROC C
    push ebx
    push edx
    
    ; Get PC value
    movzx ebx, PC
    
    ; Read 16-bit instruction from memory (little-endian)
    movzx eax, BYTE PTR memory[ebx]      ; Low byte
    movzx edx, BYTE PTR memory[ebx+1]    ; High byte
    shl edx, 8
    or eax, edx
    
    ; Store in IR
    mov IR, ax
    
    ; Increment PC by 2
    add PC, 2
    
    pop edx
    pop ebx
    ret
ASM_FetchInstruction ENDP

;-----------------------------------------------------------------------------
; ASM_DecodeInstruction - Decode instruction
; Parameters:
;   [ebp+8] = instruction (16-bit)
; Returns:
;   AL = opcode (bits 15-12)
;   AH = reg1 (bits 11-8)
;   BL = reg2 (bits 7-4)
;   BH = reg3/imm (bits 3-0)
;-----------------------------------------------------------------------------
ASM_DecodeInstruction PROC C
    push ebp
    mov ebp, esp
    push ecx
    
    mov cx, WORD PTR [ebp+8]        ; Get instruction
    
    ; Extract opcode (bits 15-12)
    mov ax, cx
    shr ax, 12
    and al, 0Fh                     ; AL = opcode
    
    ; Extract reg1 (bits 11-8)
    mov bx, cx
    shr bx, 8
    and bh, 0
    and bl, 0Fh
    mov ah, bl                      ; AH = reg1
    
    ; Extract reg2 (bits 7-4)
    mov bx, cx
    shr bx, 4
    and bl, 0Fh                     ; BL = reg2
    
    ; Extract reg3/immediate (bits 3-0)
    mov bx, cx
    and bl, 0Fh                     ; BH = reg3/imm
    mov bh, bl
    
    pop ecx
    pop ebp
    ret
ASM_DecodeInstruction ENDP

;-----------------------------------------------------------------------------
; ASM_GetRegister - Get register value
; Parameters:
;   [ebp+8] = register number (0-15)
; Returns: AX = register value
;-----------------------------------------------------------------------------
ASM_GetRegister PROC C
    push ebp
    mov ebp, esp
    push ebx
    
    movzx ebx, BYTE PTR [ebp+8]
    and ebx, 0Fh                    ; Ensure 0-15
    shl ebx, 1                      ; * 2 (word size)
    
    lea eax, registers
    add eax, ebx
    movzx eax, WORD PTR [eax]
    
    pop ebx
    pop ebp
    ret
ASM_GetRegister ENDP

;-----------------------------------------------------------------------------
; ASM_SetRegister - Set register value
; Parameters:
;   [ebp+8] = register number (0-15)
;   [ebp+12] = value (16-bit)
; Returns: None
;-----------------------------------------------------------------------------
ASM_SetRegister PROC C
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push edi
    
    movzx ebx, BYTE PTR [ebp+8]
    and ebx, 0Fh                    ; Ensure 0-15
    shl ebx, 1                      ; * 2 (word size)
    
    mov ax, WORD PTR [ebp+12]
    lea edi, registers              ; Get base address
    add edi, ebx                    ; Add offset
    mov WORD PTR [edi], ax          ; Store value
    
    pop edi
    pop ebx
    pop eax
    pop ebp
    ret
ASM_SetRegister ENDP

;-----------------------------------------------------------------------------
; ASM_ReadMemory - Read 16-bit word from memory
; Parameters:
;   [ebp+8] = address (16-bit)
; Returns: AX = value at memory address
;-----------------------------------------------------------------------------
ASM_ReadMemory PROC C
    push ebp
    mov ebp, esp
    push ebx
    push edx
    
    movzx ebx, WORD PTR [ebp+8]
    
    ; Read little-endian
    movzx eax, BYTE PTR memory[ebx]
    movzx edx, BYTE PTR memory[ebx+1]
    shl edx, 8
    or eax, edx
    
    pop edx
    pop ebx
    pop ebp
    ret
ASM_ReadMemory ENDP

;-----------------------------------------------------------------------------
; ASM_WriteMemory - Write 16-bit word to memory
; Parameters:
;   [ebp+8] = address (16-bit)
;   [ebp+12] = value (16-bit)
; Returns: None
;-----------------------------------------------------------------------------
ASM_WriteMemory PROC C
    push ebp
    mov ebp, esp
    push eax
    push ebx
    
    movzx ebx, WORD PTR [ebp+8]     ; Address
    mov ax, WORD PTR [ebp+12]       ; Value
    
    ; Write little-endian
    mov BYTE PTR memory[ebx], al    ; Low byte
    shr ax, 8
    mov BYTE PTR memory[ebx+1], al  ; High byte
    
    pop ebx
    pop eax
    pop ebp
    ret
ASM_WriteMemory ENDP

;-----------------------------------------------------------------------------
; ASM_UpdateFlags - Update flags based on result
; Parameters:
;   [ebp+8] = result (16-bit)
; Returns: None
;-----------------------------------------------------------------------------
ASM_UpdateFlags PROC C
    push ebp
    mov ebp, esp
    push eax
    
    mov ax, WORD PTR [ebp+8]
    
    ; Zero Flag
    cmp ax, 0
    jne NotZero
    mov ZF, 1
    jmp CheckSign
NotZero:
    mov ZF, 0
    
CheckSign:
    ; Sign Flag (bit 15)
    test ax, 8000h
    jz NotNegative
    mov SF, 1
    jmp Done
NotNegative:
    mov SF, 0
    
Done:
    pop eax
    pop ebp
    ret
ASM_UpdateFlags ENDP

;-----------------------------------------------------------------------------
; ASM_ExecuteInstruction - Execute decoded instruction
; Parameters:
;   [ebp+8] = instruction (16-bit)
; Returns: EAX = 0 if continue, 1 if halt
;-----------------------------------------------------------------------------
ASM_ExecuteInstruction PROC C
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    
    mov cx, WORD PTR [ebp+8]        ; Get instruction
    
    ; Decode
    mov ax, cx
    shr ax, 12                      ; Opcode
    and ax, 0Fh
    
    ; Jump table based on opcode
    cmp al, 0
    je Exec_LOADI
    cmp al, 1
    je Exec_LOADM
    cmp al, 3
    je Exec_STORER
    cmp al, 5
    je Exec_ADDR
    cmp al, 7
    je Exec_SUBR
    cmp al, 0Fh
    je Exec_HALT
    jmp Exec_Unknown
    
Exec_LOADI:
    ; LOADI Rd imm8
    ; Extract Rd (bits 11-8)
    mov bx, cx
    shr bx, 8
    and bx, 0Fh
    ; Extract imm8 (bits 7-0)
    mov dx, cx
    and dx, 0FFh
    ; Set register (push as 32-bit values)
    movzx eax, dx           ; Zero-extend value to 32-bit
    push eax
    movzx eax, bx           ; Zero-extend register number to 32-bit
    push eax
    call ASM_SetRegister
    add esp, 8
    xor eax, eax
    jmp ExecDone
    
Exec_LOADM:
    ; LOADM Rd Maddr
    ; Extract Rd (bits 11-8)
    mov bx, cx
    shr bx, 8
    and bx, 0Fh
    ; Extract address (bits 3-0)
    mov dx, cx
    and dx, 0Fh
    ; Read memory (push as 32-bit)
    movzx eax, dx
    push eax
    call ASM_ReadMemory
    add esp, 4
    ; Set register (push as 32-bit)
    movzx edx, ax           ; Value from memory
    push edx
    movzx edx, bx           ; Register number
    push edx
    call ASM_SetRegister
    add esp, 8
    xor eax, eax
    jmp ExecDone
    
Exec_STORER:
    ; STORER Rs Maddr
    ; Extract Rs (bits 11-8)
    mov bx, cx
    shr bx, 8
    and bx, 0Fh
    ; Get register value (push as 32-bit)
    movzx eax, bx
    push eax
    call ASM_GetRegister
    add esp, 4
    mov dx, ax                      ; Save value
    ; Extract address (bits 3-0)
    mov bx, cx
    and bx, 0Fh
    ; Write memory (push as 32-bit)
    movzx eax, dx           ; Value
    push eax
    movzx eax, bx           ; Address
    push eax
    call ASM_WriteMemory
    add esp, 8
    xor eax, eax
    jmp ExecDone
    
Exec_ADDR:
    ; ADDR Rd Rs1 Rs2
    ; Use dx to save Rd, stack for Rs1 value
    
    ; Extract Rd (bits 11-8)
    mov bx, cx
    shr bx, 8
    and bx, 0Fh
    mov dx, bx                      ; Save Rd in DX
    
    ; Extract Rs1 (bits 7-4)
    mov bx, cx
    shr bx, 4
    and bx, 0Fh
    movzx eax, bx
    push eax
    call ASM_GetRegister
    add esp, 4
    push ax                         ; Save Rs1 value on stack
    
    ; Extract Rs2 (bits 3-0)
    mov bx, cx
    and bx, 0Fh
    movzx eax, bx
    push eax
    call ASM_GetRegister
    add esp, 4
    
    ; Add
    pop bx                          ; Rs1 value
    add ax, bx                      ; AX = Rs1 + Rs2 (result in AX)
    
    ; Update flags
    movzx eax, ax                   ; Zero-extend result to 32-bit
    push eax
    call ASM_UpdateFlags
    add esp, 4
    
    ; Set Rd (result still in AX)
    movzx eax, ax
    push eax
    movzx eax, dx                   ; Rd
    push eax
    call ASM_SetRegister
    add esp, 8
    
    xor eax, eax
    jmp ExecDone
    
Exec_SUBR:
    ; SUBR Rd Rs1 Rs2
    ; Use dx to save Rd, stack for Rs1 value
    
    ; Extract Rd (bits 11-8)
    mov bx, cx
    shr bx, 8
    and bx, 0Fh
    mov dx, bx                      ; Save Rd in DX
    
    ; Extract Rs1 (bits 7-4)
    mov bx, cx
    shr bx, 4
    and bx, 0Fh
    movzx eax, bx
    push eax
    call ASM_GetRegister
    add esp, 4
    push ax                         ; Save Rs1 value on stack
    
    ; Extract Rs2 (bits 3-0)
    mov bx, cx
    and bx, 0Fh
    movzx eax, bx
    push eax
    call ASM_GetRegister
    add esp, 4
    
    ; Subtract
    pop bx                          ; Rs1 value
    sub bx, ax                      ; BX = Rs1 - Rs2 (result in BX)
    
    ; Update flags
    movzx eax, bx                   ; Zero-extend result to 32-bit
    push eax
    call ASM_UpdateFlags
    add esp, 4
    
    ; Set Rd (result still in BX)
    movzx eax, bx
    push eax
    movzx eax, dx                   ; Rd
    push eax
    call ASM_SetRegister
    add esp, 8
    
    xor eax, eax
    jmp ExecDone
    
Exec_HALT:
    mov halted, 1
    mov eax, 1                      ; Return halt status
    jmp ExecDone
    
Exec_Unknown:
    xor eax, eax
    
ExecDone:
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
ASM_ExecuteInstruction ENDP

;-----------------------------------------------------------------------------
; ASM_StepCPU - Execute one instruction cycle
; Parameters: None
; Returns: EAX = 0 if continue, 1 if halt
;-----------------------------------------------------------------------------
ASM_StepCPU PROC C
    push ebp
    mov ebp, esp
    push ebx
    
    ; Check if already halted
    cmp halted, 1
    je AlreadyHalted
    
    ; Fetch
    call ASM_FetchInstruction
    mov bx, ax                      ; Save instruction
    
    ; Execute
    movzx eax, bx
    push eax
    call ASM_ExecuteInstruction
    add esp, 4
    
    pop ebx
    pop ebp
    ret
    
AlreadyHalted:
    mov eax, 1
    pop ebx
    pop ebp
    ret
ASM_StepCPU ENDP

;-----------------------------------------------------------------------------
; ASM_GetPC - Get Program Counter
; Parameters: None
; Returns: AX = PC value
;-----------------------------------------------------------------------------
ASM_GetPC PROC C
    movzx eax, PC
    ret
ASM_GetPC ENDP

;-----------------------------------------------------------------------------
; ASM_SetPC - Set Program Counter
; Parameters:
;   [ebp+8] = new PC value (16-bit)
; Returns: None
;-----------------------------------------------------------------------------
ASM_SetPC PROC C
    push ebp
    mov ebp, esp
    push eax
    
    mov ax, WORD PTR [ebp+8]
    mov PC, ax
    
    pop eax
    pop ebp
    ret
ASM_SetPC ENDP

;-----------------------------------------------------------------------------
; ASM_IsHalted - Check if CPU is halted
; Parameters: None
; Returns: AL = 1 if halted, 0 if running
;-----------------------------------------------------------------------------
ASM_IsHalted PROC C
    movzx eax, halted
    ret
ASM_IsHalted ENDP

;-----------------------------------------------------------------------------
; ASM_LoadProgram - Load program into memory
; Parameters:
;   [ebp+8] = pointer to program array (uint16_t*)
;   [ebp+12] = program size in words
;   [ebp+16] = start address
; Returns: None
;-----------------------------------------------------------------------------
ASM_LoadProgram PROC C
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push esi
    push edi
    
    mov esi, [ebp+8]                ; Program pointer
    mov ecx, [ebp+12]               ; Size
    movzx edi, WORD PTR [ebp+16]    ; Start address
    add edi, OFFSET memory
    
LoadLoop:
    cmp ecx, 0
    je LoadDone
    
    ; Read 16-bit word
    movzx eax, WORD PTR [esi]
    ; Write little-endian
    mov BYTE PTR [edi], al
    shr ax, 8
    mov BYTE PTR [edi+1], al
    
    add esi, 2
    add edi, 2
    dec ecx
    jmp LoadLoop
    
LoadDone:
    ; Set program loaded flag
    mov programLoaded, 1
    
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret
ASM_LoadProgram ENDP

END
