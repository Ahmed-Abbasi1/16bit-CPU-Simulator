// main_asm.cpp - Thin C++ wrapper for assembly-heavy CPU simulator
// This file is minimal - all functionality is in assembly

#include <iostream>
#include <fstream>
#include <sstream>
#include <vector>
#include <string>
#include <limits>
#include <cstdint>
#include "parser/parser.h"
#include "parser/encoder.h"

// External assembly functions from cpu_core.asm
extern "C" {
    void __cdecl ASM_ResetCPU();
    uint16_t __cdecl ASM_FetchInstruction();
    uint32_t __cdecl ASM_ExecuteInstruction(uint16_t instruction);
    uint32_t __cdecl ASM_StepCPU();
    uint16_t __cdecl ASM_GetPC();
    void __cdecl ASM_SetPC(uint16_t pc);
    uint32_t __cdecl ASM_IsHalted();
    void __cdecl ASM_LoadProgram(uint16_t* program, uint32_t size, uint16_t startAddr);
    uint16_t __cdecl ASM_GetRegister(uint8_t regNum);
    void __cdecl ASM_SetRegister(uint8_t regNum, uint16_t value);
    uint16_t __cdecl ASM_ReadMemory(uint16_t address);
    void __cdecl ASM_WriteMemory(uint16_t address, uint16_t value);
    
    // External data
    extern uint8_t programLoaded;
}

// External assembly functions from menu.asm
extern "C" {
    void __cdecl ASM_DisplayMenu();
    int32_t __cdecl ASM_GetMenuChoice();
    void __cdecl ASM_PauseScreen();
    void __cdecl ASM_ShowInvalidChoice();
    void __cdecl ASM_ShowStepMessage();
    void __cdecl ASM_ShowRunMessage();
    void __cdecl ASM_ShowHaltedMessage();
    void __cdecl ASM_ShowNotHaltedError();
    void __cdecl ASM_ShowResetMessage();
    uint32_t __cdecl ASM_GetMemoryAddress(uint32_t promptType);
}

// External assembly functions from registers_display.asm
extern "C" {
    void __cdecl ASM_DisplayRegisters();
}

// External assembly functions from flags_display.asm
extern "C" {
    void __cdecl ASM_DisplayFlags();
}

// External assembly functions from memory_display.asm
extern "C" {
    void __cdecl ASM_DisplayMemory(uint16_t startAddr, uint16_t endAddr);
}

// External assembly functions from io.asm
extern "C" {
    void __cdecl ASM_PrintBanner();
    void __cdecl ASM_ClearScreen();
    void __cdecl ASM_NewLine();
}

// Load program from file
void loadProgramFromFile() {
    std::cout << "\n=== Load Program from File ===\n";
    std::cout << "Enter filename (e.g., test_program.asm): ";
    
    std::string filename;
    std::cin >> filename;
    
    // Check if file exists
    std::ifstream file(filename);
    if (!file.is_open()) {
        std::cout << "[ERROR] Could not open file: " << filename << "\n";
        return;
    }
    
    // Read entire file
    std::stringstream buffer;
    buffer << file.rdbuf();
    std::string code = buffer.str();
    file.close();
    
    if (code.empty()) {
        std::cout << "[ERROR] File is empty!\n";
        return;
    }
    
    std::cout << "\nFile contents:\n";
    std::cout << "----------------------------------------\n";
    std::cout << code;
    std::cout << "----------------------------------------\n\n";
    
    try {
        // Parse the assembly code
        Parser parser;
        std::vector<Instruction> instructions = parser.parse(code);
        
        if (instructions.empty()) {
            std::cout << "[ERROR] No valid instructions found!\n";
            return;
        }
        
        std::cout << "Parsed " << instructions.size() << " instruction(s).\n";
        
        // Encode to machine code
        Encoder encoder(&parser);
        std::vector<uint16_t> machineCode = encoder.encode(instructions);
        
        std::cout << "Encoded to machine code successfully.\n\n";
        
        // Reset CPU and load program
        ASM_ResetCPU();
        ASM_LoadProgram(machineCode.data(), machineCode.size(), 0);
        
        std::cout << "[OK] Program loaded successfully!\n";
        std::cout << "  Instructions: " << machineCode.size() << "\n";
        std::cout << "  Start address: 0x0000\n";
        
    } catch (const std::exception& e) {
        std::cout << "[ERROR] Failed to parse/encode program: " << e.what() << "\n";
    }
}

// Enter assembly code manually
void enterCodeManually() {
    std::cin.ignore(); // Clear the newline after menu choice
    
    std::cout << "\n=== Enter Assembly Code Manually ===\n";
    std::cout << "Enter assembly instructions (one per line).\n";
    std::cout << "Type 'END' on a new line when finished.\n";
    std::cout << "Example:\n";
    std::cout << "  LOADI R1 10\n";
    std::cout << "  LOADI R2 20\n";
    std::cout << "  ADDR R3 R1 R2\n";
    std::cout << "  HALT\n";
    std::cout << "  END\n\n";
    
    std::string code;
    std::string line;
    int lineCount = 0;
    
    while (true) {
        std::cout << (lineCount + 1) << "> ";
        std::getline(std::cin, line);
        
        if (line == "END" || line == "end") {
            break;
        }
        
        if (!line.empty()) {
            code += line + "\n";
            lineCount++;
        }
    }
    
    if (code.empty()) {
        std::cout << "[ERROR] No code entered!\n";
        return;
    }
    
    std::cout << "\nYou entered:\n";
    std::cout << "----------------------------------------\n";
    std::cout << code;
    std::cout << "----------------------------------------\n\n";
    
    try {
        // Parse the assembly code
        Parser parser;
        std::vector<Instruction> instructions = parser.parse(code);
        
        if (instructions.empty()) {
            std::cout << "[ERROR] No valid instructions found!\n";
            return;
        }
        
        std::cout << "Parsed " << instructions.size() << " instruction(s).\n";
        
        // Encode to machine code
        Encoder encoder(&parser);
        std::vector<uint16_t> machineCode = encoder.encode(instructions);
        
        std::cout << "Encoded to machine code successfully.\n\n";
        
        // Reset CPU and load program
        ASM_ResetCPU();
        ASM_LoadProgram(machineCode.data(), machineCode.size(), 0);
        
        std::cout << "[OK] Program loaded successfully!\n";
        std::cout << "  Instructions: " << machineCode.size() << "\n";
        std::cout << "  Start address: 0x0000\n";
        
    } catch (const std::exception& e) {
        std::cout << "[ERROR] Failed to parse/encode program: " << e.what() << "\n";
    }
}

// Simple sample program loader (kept in C++ for simplicity)
void loadSampleProgram() {
    std::cout << "\nLoading sample program:\n\n";
    std::cout << "; Sample Program: Simple arithmetic\n";
    std::cout << "LOADI R1 10\n";
    std::cout << "LOADI R2 20\n";
    std::cout << "ADDR R3 R1 R2\n";
    std::cout << "HALT\n\n";
    
    // Encode sample program (simple LOADI + ADD, no memory access to avoid conflicts)
    uint16_t program[] = {
        0x010A,  // LOADI R1 10
        0x0214,  // LOADI R2 20
        0x5312,  // ADDR R3 R1 R2 (R3 = R1 + R2 = 30)
        0xF000   // HALT
    };
    
    // Reset CPU
    ASM_ResetCPU();
    
    // Load program
    ASM_LoadProgram(program, 4, 0);
    
    std::cout << "[OK] Sample program loaded successfully!\n";
    std::cout << "  Instructions: Load R1=10, Load R2=20, Add R3=R1+R2\n";
    std::cout << "  Expected result: R3 = 30\n";
}

// Display current CPU state
void displayCurrentState() {
    std::cout << "\n=========================================================\n";
    std::cout << "                    CPU STATE                              \n";
    std::cout << "=========================================================\n\n";
    
    // Call assembly functions to display everything
    ASM_DisplayRegisters();
    ASM_DisplayFlags();
    
    std::cout << "\n========== CURRENT INSTRUCTION ==========\n";
    std::cout << "  IR: 0x";
    printf("%04x\n", ASM_GetRegister(16));  // IR is accessible through special function
    std::cout << "=========================================\n";
    
    // Display first 32 bytes of memory
    ASM_DisplayMemory(0, 31);
    
    std::cout << "=========================================================\n\n";
}

// Run CPU until halt
void runProgram() {
    ASM_ShowRunMessage();
    
    std::cout << "\n------------------------------------------------------------\n";
    std::cout << "\nStarting CPU execution...\n";
    
    int instructionCount = 0;
    const int MAX_INSTRUCTIONS = 10000;
    
    while (!ASM_IsHalted() && instructionCount < MAX_INSTRUCTIONS) {
        ASM_StepCPU();
        instructionCount++;
    }
    
    if (instructionCount >= MAX_INSTRUCTIONS) {
        std::cout << "\nExecution stopped: Maximum instruction limit reached.\n";
    } else {
        ASM_ShowHaltedMessage();
    }
    
    std::cout << "Total instructions executed: " << instructionCount << "\n";
    std::cout << "------------------------------------------------------------\n";
    
    std::cout << "\n=========== FINAL STATE ===========\n\n";
    ASM_DisplayRegisters();
    ASM_DisplayFlags();
}

// Display machine code (simple version - kept in C++ for string handling)
void displayMachineCode() {
    std::cout << "\n========== MACHINE CODE ==========\n";
    std::cout << "  Addr | Machine Code | Instruction\n";
    std::cout << "-------+-------------+-------------------\n";
    
    // Read first few instructions from memory
    for (int i = 0; i < 10; i++) {
        uint16_t addr = i * 2;
        uint16_t instr = ASM_ReadMemory(addr);
        
        if (instr == 0 && i > 0) break;  // Stop at zero instructions
        
        printf("  %04x | %04x         | ", addr, instr);
        
        // Simple decode for display
        uint8_t opcode = (instr >> 12) & 0xF;
        switch (opcode) {
            case 0x0: std::cout << "LOADI"; break;
            case 0x1: std::cout << "LOADM"; break;
            case 0x3: std::cout << "STORER"; break;
            case 0x5: std::cout << "ADDR"; break;
            case 0x7: std::cout << "SUBR"; break;
            case 0xF: std::cout << "HALT"; break;
            default: std::cout << "???"; break;
        }
        std::cout << "\n";
    }
    
    std::cout << "==================================\n";
}

int main() {
    try {
        // Initialize CPU
        ASM_ResetCPU();
        
        // Display banner
        ASM_ClearScreen();
        ASM_PrintBanner();
        
        std::cout << "\n";
        std::cout << "================================================================================\n";
        std::cout << "                              16-BIT CPU SIMULATOR                              \n";
        std::cout << "================================================================================\n";
        std::cout << "Developed using C++ and MASM Assembly (Irvine32)\n";
        std::cout << "Computer Organization & Assembly Language Project\n";
        std::cout << "\n";
        
        bool running = true;
        
        while (running) {
            // Display menu (assembly)
            ASM_DisplayMenu();
            
            // Get user choice (assembly)
            int choice = ASM_GetMenuChoice();
            
            switch (choice) {
                case 1:
                    loadProgramFromFile();
                    break;
                    
                case 2:
                    enterCodeManually();
                    break;
                    
                case 3:
                    loadSampleProgram();
                    break;
                    
                case 4:
                    displayCurrentState();
                    break;
                    
                case 5:
                    if (programLoaded && !ASM_IsHalted()) {
                        ASM_ShowStepMessage();
                        ASM_StepCPU();
                        ASM_DisplayRegisters();
                    } else {
                        ASM_ShowNotHaltedError();
                    }
                    break;
                    
                case 6:
                    if (programLoaded && !ASM_IsHalted()) {
                        runProgram();
                    } else {
                        ASM_ShowNotHaltedError();
                    }
                    break;
                    
                case 7: {
                    uint16_t startAddr = ASM_GetMemoryAddress(0);
                    uint16_t endAddr = ASM_GetMemoryAddress(1);
                    ASM_DisplayMemory(startAddr, endAddr);
                    break;
                }
                    
                case 8:
                    if (programLoaded) {
                        displayMachineCode();
                    } else {
                        std::cout << "\n[ERROR] No program loaded.\n";
                    }
                    break;
                    
                case 9:
                    ASM_ResetCPU();
                    ASM_ShowResetMessage();
                    break;
                    
                case 0:
                    std::cout << "\nExiting CPU Simulator. Goodbye!\n";
                    running = false;
                    break;
                    
                default:
                    ASM_ShowInvalidChoice();
                    break;
            }
            
            if (running && choice != 0) {
                ASM_PauseScreen();
            }
        }
        
        return 0;
    }
    catch (const std::exception& e) {
        std::cerr << "\n[ERROR] Fatal error: " << e.what() << "\n";
        return 1;
    }
}
