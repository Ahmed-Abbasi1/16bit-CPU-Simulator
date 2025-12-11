#include "encoder.h"
#include <iostream>
#include <iomanip>
#include <algorithm>
#include <cctype>

Encoder::Encoder(Parser* parserPtr) : parser(parserPtr) {}

uint8_t Encoder::extractMemoryAddress(const std::string& operand) {
    // Extract number from M8, M7, etc.
    if (operand.length() < 2) return 0;
    
    std::string numStr = operand.substr(1);
    
    // Handle hex
    if (numStr.length() > 2 && numStr[0] == '0' && (numStr[1] == 'x' || numStr[1] == 'X')) {
        return std::stoi(numStr, nullptr, 16) & 0xF;
    }
    
    return std::stoi(numStr) & 0xF;
}

uint8_t Encoder::extractImmediate(const std::string& operand) {
    // Handle hex
    if (operand.length() > 2 && operand[0] == '0' && (operand[1] == 'x' || operand[1] == 'X')) {
        return std::stoi(operand, nullptr, 16) & 0xFF;
    }
    
    return std::stoi(operand) & 0xFF;
}

uint16_t Encoder::encodeInstruction(const Instruction& instr) {
    uint16_t machineCode = 0;
    uint8_t opcode = parser->getOpcode(instr.mnemonic);
    
    // Set opcode (bits 15-12)
    machineCode |= (opcode & 0xF) << 12;
    
    // Encode based on instruction type
    if (instr.mnemonic == "LOADI") {
        // LOADI R1 value -> opcode(4) reg1(4) imm8(8)
        uint8_t reg = parser->getRegisterNumber(instr.operands[0]);
        uint8_t imm = extractImmediate(instr.operands[1]);
        machineCode |= (reg & 0xF) << 8;
        machineCode |= (imm & 0xFF);
    }
    else if (instr.mnemonic == "LOADM") {
        // LOADM R1 M8 -> opcode(4) reg1(4) 0(4) mem(4)
        uint8_t reg = parser->getRegisterNumber(instr.operands[0]);
        uint8_t mem = extractMemoryAddress(instr.operands[1]);
        machineCode |= (reg & 0xF) << 8;
        machineCode |= (mem & 0xF);
    }
    else if (instr.mnemonic == "STOREI") {
        // STOREI value M8 -> opcode(4) value(4) 0(4) mem(4)
        uint8_t value = extractImmediate(instr.operands[0]);
        uint8_t mem = extractMemoryAddress(instr.operands[1]);
        machineCode |= (value & 0xF) << 8;
        machineCode |= (mem & 0xF);
    }
    else if (instr.mnemonic == "STORER") {
        // STORER R2 M8 -> opcode(4) reg(4) 0(4) mem(4)
        uint8_t reg = parser->getRegisterNumber(instr.operands[0]);
        uint8_t mem = extractMemoryAddress(instr.operands[1]);
        machineCode |= (reg & 0xF) << 8;
        machineCode |= (mem & 0xF);
    }
    else if (instr.mnemonic == "ADDI" || instr.mnemonic == "SUBI") {
        // ADDI R1 5 -> opcode(4) reg1(4) 0(4) imm(4)
        uint8_t reg = parser->getRegisterNumber(instr.operands[0]);
        uint8_t imm = extractImmediate(instr.operands[1]);
        machineCode |= (reg & 0xF) << 8;
        machineCode |= (imm & 0xF);
    }
    else if (instr.mnemonic == "ADDR" || instr.mnemonic == "SUBR" || 
             instr.mnemonic == "AND" || instr.mnemonic == "OR" || 
             instr.mnemonic == "XOR" || instr.mnemonic == "CMP") {
        // ADDR Rdest Rsrc1 Rsrc2 -> opcode(4) Rdest(4) Rsrc1(4) Rsrc2(4)
        uint8_t rdest = parser->getRegisterNumber(instr.operands[0]);
        uint8_t rsrc1 = parser->getRegisterNumber(instr.operands[1]);
        uint8_t rsrc2 = parser->getRegisterNumber(instr.operands[2]);
        machineCode |= (rdest & 0xF) << 8;
        machineCode |= (rsrc1 & 0xF) << 4;
        machineCode |= (rsrc2 & 0xF);
    }
    else if (instr.mnemonic == "NOT") {
        // NOT R1 -> opcode(4) reg1(4) 0(8)
        uint8_t reg = parser->getRegisterNumber(instr.operands[0]);
        machineCode |= (reg & 0xF) << 8;
    }
    else if (instr.mnemonic == "JMP" || instr.mnemonic == "JZ") {
        // JMP addr -> opcode(4) addr(12)
        uint16_t addr = extractImmediate(instr.operands[0]);
        machineCode |= (addr & 0xFFF);
    }
    else if (instr.mnemonic == "HALT") {
        // HALT -> opcode(4) 0(12)
        // Nothing to add
    }
    
    return machineCode;
}

std::vector<uint16_t> Encoder::encode(const std::vector<Instruction>& instructions) {
    std::vector<uint16_t> machineCode;
    
    for (const auto& instr : instructions) {
        uint16_t code = encodeInstruction(instr);
        machineCode.push_back(code);
    }
    
    return machineCode;
}

uint16_t Encoder::encodeSingle(const Instruction& instr) {
    return encodeInstruction(instr);
}

std::string Encoder::decode(uint16_t machineCode) {
    uint8_t opcode = (machineCode >> 12) & 0xF;
    uint8_t reg1 = (machineCode >> 8) & 0xF;
    uint8_t reg2 = (machineCode >> 4) & 0xF;
    uint8_t reg3 = machineCode & 0xF;
    uint8_t imm8 = machineCode & 0xFF;
    uint8_t imm4 = machineCode & 0xF;
    
    std::string result;
    
    switch (opcode) {
        case 0x0: result = "LOADI R" + std::to_string(reg1) + " " + std::to_string(imm8); break;
        case 0x1: result = "LOADM R" + std::to_string(reg1) + " M" + std::to_string(imm4); break;
        case 0x2: result = "STOREI " + std::to_string(reg1) + " M" + std::to_string(imm4); break;
        case 0x3: result = "STORER R" + std::to_string(reg1) + " M" + std::to_string(imm4); break;
        case 0x4: result = "ADDI R" + std::to_string(reg1) + " " + std::to_string(imm4); break;
        case 0x5: result = "ADDR R" + std::to_string(reg1) + " R" + std::to_string(reg2) + " R" + std::to_string(reg3); break;
        case 0x6: result = "SUBI R" + std::to_string(reg1) + " " + std::to_string(imm4); break;
        case 0x7: result = "SUBR R" + std::to_string(reg1) + " R" + std::to_string(reg2) + " R" + std::to_string(reg3); break;
        case 0x8: result = "AND R" + std::to_string(reg1) + " R" + std::to_string(reg2) + " R" + std::to_string(reg3); break;
        case 0x9: result = "OR R" + std::to_string(reg1) + " R" + std::to_string(reg2) + " R" + std::to_string(reg3); break;
        case 0xA: result = "XOR R" + std::to_string(reg1) + " R" + std::to_string(reg2) + " R" + std::to_string(reg3); break;
        case 0xB: result = "NOT R" + std::to_string(reg1); break;
        case 0xC: result = "JMP " + std::to_string(machineCode & 0xFFF); break;
        case 0xD: result = "JZ " + std::to_string(machineCode & 0xFFF); break;
        case 0xE: result = "CMP R" + std::to_string(reg2) + " R" + std::to_string(reg3); break;
        case 0xF: result = "HALT"; break;
        default: result = "UNKNOWN"; break;
    }
    
    return result;
}

void Encoder::displayMachineCode(const std::vector<uint16_t>& machineCode) const {
    std::cout << "\n========== MACHINE CODE ==========\n";
    std::cout << "  Addr | Machine Code | Instruction\n";
    std::cout << "-------+-------------+-------------------\n";
    
    for (size_t i = 0; i < machineCode.size(); i++) {
        std::cout << "  " << std::setw(4) << std::setfill('0') << std::hex 
                  << (i * 2) << " | " 
                  << std::setw(4) << std::setfill('0') << machineCode[i] 
                  << "         | ";
        
        std::string instr = const_cast<Encoder*>(this)->decode(machineCode[i]);
        std::cout << std::left << std::setw(19) << std::setfill(' ') << instr 
                  << "\n";
    }
    
    std::cout << "==================================\n";
    std::cout << std::dec;
}
