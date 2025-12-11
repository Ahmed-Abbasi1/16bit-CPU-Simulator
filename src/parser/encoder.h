#ifndef ENCODER_H
#define ENCODER_H

#include <cstdint>
#include <vector>
#include "parser.h"

class Encoder {
private:
    Parser* parser;
    
    uint16_t encodeInstruction(const Instruction& instr);
    uint8_t extractMemoryAddress(const std::string& operand);
    uint8_t extractImmediate(const std::string& operand);

public:
    Encoder(Parser* parserPtr);
    
    // Encode parsed instructions to machine code
    std::vector<uint16_t> encode(const std::vector<Instruction>& instructions);
    
    // Encode single instruction
    uint16_t encodeSingle(const Instruction& instr);
    
    // Decode machine code back to readable format
    std::string decode(uint16_t machineCode);
    
    // Display machine code
    void displayMachineCode(const std::vector<uint16_t>& machineCode) const;
};

#endif
