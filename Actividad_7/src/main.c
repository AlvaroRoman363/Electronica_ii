#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include "alu.h"

#define NUM_VECTORES 1000
#define ARCHIVO_SALIDA "vectores_prueba.txt"

#define MASCARA_NBITS_U32(nbits) \
    (((uint32_t)1 << (uint32_t)(nbits)) - (uint32_t)1)

int rand_15bit(void) { return rand() & MASCARA_NBITS_U32(15); }

uint32_t rand_32bit(void) {
    const uint32_t a = rand_15bit();  // bits 0 a 14
    const uint32_t b = rand_15bit();  // bits 15 a 29
    const uint32_t c = rand_15bit();  // bits 30 a 31
    return a | (b << 15U) | (c << 30U);
}

int main(void) {
    FILE* fp = fopen(ARCHIVO_SALIDA, "w");
    if (fp == NULL) {
        perror("Error al crear" ARCHIVO_SALIDA);
        return 1;
    }
    srand((unsigned int)time(NULL));
    // 1. Casos de prueba de borde (corner cases)
    const uint32_t a_corners[] = {0x00000000, 0x00000000, 0x00000001, 0xFFFFFFFF, 0x80000000, 0x7FFFFFFF, 10, 5}; 
    const uint32_t b_corners[] = {0x00000000, 0x00000001, 0x00000001, 0x00000001, 0x00000001, 0xFFFFFFFF, 2, 10}; 
    const int n_corners = sizeof(a_corners) / sizeof(a_corners);
    
    for (uint8_t fn = 0; fn < 16; fn++) { 
        for (int i = 0; i < n_corners; i++) { 
            uint32_t y; 
            bool z; 
            Alu_calcular(a_corners[i], b_corners[i], fn, &y, &z); 
            // Formato de salida: A B SEL Y Z (en hexadecimal, Z en 0/1) 
            fprintf(fp, "%08X %08X %X %08X %d\n", a_corners[i], b_corners[i], fn, y, z ? 1 : 0); 
        } 
    }
    // 2. Vectores de prueba aleatorios 
    for (int i = 0; i < NUM_VECTORES; i++) { 
        uint32_t a = rand_32bit(); 
        uint32_t b = rand_32bit(); 
        uint8_t fn = rand() % 16; 
        uint32_t y; 
        bool z; 
        
        Alu_calcular(a, b, fn, &y, &z); 
        fprintf(fp, "%08X %08X %X %08X %d\n", a, b, fn, y, z ? 1 : 0); 
    } 
    fclose(fp); 
    printf("Generado con exito '%s' con casos de borde y aleatorios.\n", ARCHIVO_SALIDA); 
    return 0; 
}






