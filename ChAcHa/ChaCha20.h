#ifndef CHACHA_H
#define CHACHA_H

#include <cstdint>

// ChaCha20 quarter round
extern "C" void chacha20_block(const uint32_t* input, uint32_t* output);

// Вспомогательные функции
void printBlock(const char* label, const uint32_t* data);
void processFileChaCha(const char* inputFile, const char* outputFile,
    const uint8_t* key, const uint8_t* nonce);

#endif