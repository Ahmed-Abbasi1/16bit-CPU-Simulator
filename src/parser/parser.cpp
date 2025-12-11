#include "parser.h"
#include <sstream>
#include <fstream>
#include <algorithm>
#include <cctype>
#include <iostream>

Parser::Parser() {
    initializeOpcodeMap();
    initializeRegisterMap();
}

void Parser::initializeOpcodeMap() {
    opcodeMap["LOADI"] = 0x0;
    opcodeMap["LOADM"] = 0x1;
    opcodeMap["STOREI"] = 0x2;
    opcodeMap["STORER"] = 0x3;
    opcodeMap["ADDI"] = 0x4;
    opcodeMap["ADDR"] = 0x5;
    opcodeMap["SUBI"] = 0x6;
    opcodeMap["SUBR"] = 0x7;
    opcodeMap["AND"] = 0x8;
    opcodeMap["OR"] = 0x9;
    opcodeMap["XOR"] = 0xA;
    opcodeMap["NOT"] = 0xB;
    opcodeMap["JMP"] = 0xC;
    opcodeMap["JZ"] = 0xD;
    opcodeMap["CMP"] = 0xE;
    opcodeMap["HALT"] = 0xF;
}

void Parser::initializeRegisterMap() {
    for (int i = 0; i < 16; i++) {
        std::string regName = "R" + std::to_string(i);
        registerMap[regName] = i;
    }
}

std::string Parser::trim(const std::string& str) {
    size_t first = str.find_first_not_of(" \t\r\n");
    if (first == std::string::npos) return "";
    size_t last = str.find_last_not_of(" \t\r\n");
    return str.substr(first, last - first + 1);
}

std::vector<std::string> Parser::split(const std::string& str, char delimiter) {
    std::vector<std::string> tokens;
    std::stringstream ss(str);
    std::string token;
    
    while (std::getline(ss, token, delimiter)) {
        token = trim(token);
        if (!token.empty()) {
            tokens.push_back(token);
        }
    }
    
    return tokens;
}

bool Parser::isNumber(const std::string& str) {
    if (str.empty()) return false;
    
    // Check for hex (0x prefix)
    if (str.length() > 2 && str[0] == '0' && (str[1] == 'x' || str[1] == 'X')) {
        for (size_t i = 2; i < str.length(); i++) {
            if (!std::isxdigit(str[i])) return false;
        }
        return true;
    }
    
    // Check for decimal
    for (char c : str) {
        if (!std::isdigit(c)) return false;
    }
    return true;
}

bool Parser::isRegister(const std::string& str) {
    std::string upper = str;
    std::transform(upper.begin(), upper.end(), upper.begin(), ::toupper);
    return registerMap.find(upper) != registerMap.end();
}

bool Parser::isMemoryAddress(const std::string& str) {
    if (str.length() < 2) return false;
    return (str[0] == 'M' || str[0] == 'm') && isNumber(str.substr(1));
}

std::vector<Instruction> Parser::parse(const std::string& code) {
    std::vector<Instruction> instructions;
    std::istringstream stream(code);
    std::string line;
    int lineNumber = 1;
    
    while (std::getline(stream, line)) {
        line = trim(line);
        
        // Skip empty lines and comments
        if (line.empty() || line[0] == ';' || line[0] == '#') {
            lineNumber++;
            continue;
        }
        
        // Remove inline comments
        size_t commentPos = line.find(';');
        if (commentPos != std::string::npos) {
            line = line.substr(0, commentPos);
            line = trim(line);
        }
        
        // Split instruction and operands
        std::vector<std::string> tokens = split(line, ' ');
        if (tokens.empty()) {
            lineNumber++;
            continue;
        }
        
        Instruction instr;
        instr.lineNumber = lineNumber;
        instr.mnemonic = tokens[0];
        std::transform(instr.mnemonic.begin(), instr.mnemonic.end(), 
                      instr.mnemonic.begin(), ::toupper);
        
        // Parse operands
        for (size_t i = 1; i < tokens.size(); i++) {
            std::vector<std::string> operands = split(tokens[i], ',');
            for (const auto& op : operands) {
                instr.operands.push_back(op);
            }
        }
        
        if (validateInstruction(instr)) {
            instructions.push_back(instr);
        } else {
            std::cerr << "Error on line " << lineNumber << ": Invalid instruction\n";
        }
        
        lineNumber++;
    }
    
    return instructions;
}

std::vector<Instruction> Parser::parseFile(const std::string& filename) {
    std::ifstream file(filename);
    if (!file.is_open()) {
        std::cerr << "Error: Cannot open file " << filename << "\n";
        return {};
    }
    
    std::string code((std::istreambuf_iterator<char>(file)),
                     std::istreambuf_iterator<char>());
    file.close();
    
    return parse(code);
}

uint8_t Parser::getOpcode(const std::string& mnemonic) const {
    auto it = opcodeMap.find(mnemonic);
    if (it != opcodeMap.end()) {
        return it->second;
    }
    return 0xFF;  // Invalid opcode
}

uint8_t Parser::getRegisterNumber(const std::string& regName) const {
    std::string upper = regName;
    std::transform(upper.begin(), upper.end(), upper.begin(), ::toupper);
    
    auto it = registerMap.find(upper);
    if (it != registerMap.end()) {
        return it->second;
    }
    return 0xFF;  // Invalid register
}

bool Parser::validateInstruction(const Instruction& instr) const {
    // Check if mnemonic is valid
    if (opcodeMap.find(instr.mnemonic) == opcodeMap.end()) {
        return false;
    }
    
    // Basic validation - can be expanded
    return true;
}
