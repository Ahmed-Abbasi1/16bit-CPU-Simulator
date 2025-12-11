#ifndef PARSER_H
#define PARSER_H

#include <string>
#include <vector>
#include <map>
#include <cstdint>

struct Instruction {
    std::string mnemonic;
    std::vector<std::string> operands;
    int lineNumber;
};

class Parser {
private:
    std::map<std::string, uint8_t> opcodeMap;
    std::map<std::string, uint8_t> registerMap;
    
    void initializeOpcodeMap();
    void initializeRegisterMap();
    
    std::string trim(const std::string& str);
    std::vector<std::string> split(const std::string& str, char delimiter);
    bool isNumber(const std::string& str);
    bool isRegister(const std::string& str);
    bool isMemoryAddress(const std::string& str);

public:
    Parser();
    
    // Parse assembly code
    std::vector<Instruction> parse(const std::string& code);
    std::vector<Instruction> parseFile(const std::string& filename);
    
    // Get mappings
    uint8_t getOpcode(const std::string& mnemonic) const;
    uint8_t getRegisterNumber(const std::string& regName) const;
    
    // Validation
    bool validateInstruction(const Instruction& instr) const;
};

#endif
