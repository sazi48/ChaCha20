
#define _CRT_SECURE_NO_WARNINGS
#include <iostream>
#include <iomanip>
#include <fstream>
#include <string>
#include <cstdint>
#include <cstring>
#include <windows.h>
#include "ChaCha20.h"

// Key ChaCha20: "expand 32-byte k"
void chacha20_init(uint32_t* state, const uint8_t* key, const uint8_t* nonce, uint32_t counter) {
    state[0] = 0x61707865;
    state[1] = 0x3320646e;
    state[2] = 0x79622d32;
    state[3] = 0x6b206574;

    
    for (int i = 0; i < 8; i++) {
        state[4 + i] = ((uint32_t*)key)[i];
    }

    
    state[12] = counter;

    
    for (int i = 0; i < 3; i++) {
        state[13 + i] = ((uint32_t*)nonce)[i];
    }
}

void printBlock(const char* label, const uint32_t* data) {
    std::cout << label << ": ";
    for (int i = 0; i < 16; i++) {
        std::cout << std::hex << std::setw(8) << std::setfill('0') << data[i] << " ";
    }
    std::cout << std::dec << std::endl;
}

// XOR 
void xorWithKeystream(uint8_t* data, size_t dataLen, const uint8_t* key, const uint8_t* nonce) {
    uint32_t state[16], keystream[16];
    uint32_t counter = 1;
    size_t pos = 0;

    while (pos < dataLen) {
        
        chacha20_init(state, key, nonce, counter);
        memcpy(keystream, state, 64);
        chacha20_block(keystream, state);

        // XOR ñ äàííûìè
        for (int i = 0; i < 64 && pos < dataLen; i++, pos++) {
            data[pos] ^= ((uint8_t*)state)[i];
        }

        counter++;
    }
}

void processFileChaCha(const char* inputFileName, const char* outputFileName,
    const uint8_t* key, const uint8_t* nonce) {
    
    std::ifstream inputFile(inputFileName, std::ios::binary);
    if (!inputFile) {
        std::cerr << "Îøèáêà: íå óäàëîñü îòêðûòü " << inputFileName << "\n";
        return;
    }

    inputFile.seekg(0, std::ios::end);
    size_t fileSize = inputFile.tellg();
    inputFile.seekg(0, std::ios::beg);

    uint8_t* buffer = new uint8_t[fileSize];
    inputFile.read((char*)buffer, fileSize);
    inputFile.close();

    std::cout << "Ðàçìåð ôàéëà: " << fileSize << " áàéò\n";

    
    xorWithKeystream(buffer, fileSize, key, nonce);

    
    std::ofstream outputFile(outputFileName, std::ios::binary);
    outputFile.write((char*)buffer, fileSize);
    outputFile.close();

    std::cout << "Ðåçóëüòàò çàïèñàí â " << outputFileName << "\n";

    delete[] buffer;
}

int main() {
    SetConsoleOutputCP(1251);
    SetConsoleCP(1251);
    setlocale(LC_ALL, "Russian");


    std::cout << "  ChaCha20 — ÏÎÒÎÊÎÂÎÅ ØÈÔÐÎÂÀÍÈÅ\n";

    
    uint8_t key[32] = {
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f
    };

    // Nonce
    uint8_t nonce[12] = {
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x4a,
        0x00, 0x00, 0x00, 0x00
    };

    
    std::cout << "ØÈÔÐÎÂÀÍÈÅ\n";
    processFileChaCha("input.txt", "encrypted.bin", key, nonce);

    
    std::cout << "\nÐÀÑØÈÔÐÎÂÀÍÈÅ\n";
    processFileChaCha("encrypted.bin", "decrypted.txt", key, nonce);

    std::cout << "\nÃîòîâî! Âñ¸ ðàáîòàåò!\n";

    std::cout << "\nÍàæìèòå Enter...";
    std::cin.get();
    return 0;
}
