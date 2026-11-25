#include "alu.h"

void Alu_calcular(uint32_t a, uint32_t b, uint8_t sel_fn, uint32_t* y, bool* z) { 
    uint32_t res = 0; 
    // Para 32 bits tomamos los 5 bits menos significativos para el desplazamiento (shamt = 0 a 31) 
    uint32_t shamt = b & 0x1F; 
    
    switch (sel_fn) { 
        case OP_SUMA: // 0000: Suma
            res = a + b; 
            break; 
        
        case OP_RESTA: // 0001: Resta 
            res = a - b; 
            break; 
        
        case OP_DESP_IZQ: // 0010: Desplazamiento lógico a izquierda 
        case OP_DESP_IZQ_ALT: // 0011 
            res = a << shamt; 
            break; 
            
        case OP_MENOR_C2: // 0100: Comparación menor con signo (C2) 
        case OP_MENOR_C2_ALT: // 0101 
            res = ((int32_t)a < (int32_t)b) ? 1 : 0; 
            break; 
            
        case OP_MENOR_BIN: // 0110: Comparación menor sin signo (binario natural) 
        case OP_MENOR_BIN_ALT: // 0111 
            res = (a < b) ? 1 : 0; 
            break; 
            
        case OP_XOR: // 1000: XOR 
        case OP_XOR_ALT: // 1001
            res = a ^ b; 
            break; 
            
        case OP_DESP_DER_BIN: // 1010: Desplazamiento lógico a derecha 
            res = a >> shamt; 
            break; 
        
        case OP_DESP_DER_C2: // 1011: Desplazamiento aritmético a derecha (C2) 
            res = (uint32_t)((int32_t)a >> shamt); 
            break; 
            
        case OP_OR: // 1100: OR 
        case OP_OR_ALT: // 1101 
            res = a | b; 
            break; 
            
        case OP_AND: // 1110: AND 
        case OP_AND_ALT: // 1111 default: 
            res = a & b; 
            break; 
    } 
        
    *y = res; 
    // La bandera Z vale true ('1') si el resultado es 0
    *z = (res == 0); 
}