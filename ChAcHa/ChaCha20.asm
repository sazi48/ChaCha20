.686
.model flat, C
.code

PUBLIC chacha20_block

; void chacha20_block(const uint32_t* input, uint32_t* output)
; Выполняет 20 раундов ChaCha (10 двойных раундов)

chacha20_block PROC
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    
    mov esi, [ebp + 8]      ; esi = input (начальное состояние)
    mov edi, [ebp + 12]     ; edi = output (результат)
    
    ; Копируем входное состояние в локальные переменные (стек)
    sub esp, 64             ; 16 * 4 байта
    mov ecx, 16
copy_loop:
    mov eax, [esi + ecx*4 - 4]
    mov [esp + ecx*4 - 4], eax
    loop copy_loop
        
    mov ecx, 10             ; 10 двойных раундов (всего 20 раундов)
    
round_loop:
    ;COLUMN ROUND
    
    ; QUARTERROUND(0, 4, 8, 12)
    ; a += b; d ^= a; d <<<= 16
    mov eax, [esp + 0]      ; x0
    mov ebx, [esp + 16]     ; x4
    add eax, ebx
    mov [esp + 0], eax
    mov eax, [esp + 48]     ; x12
    xor eax, [esp + 0]
    rol eax, 16
    mov [esp + 48], eax
    ; c += d; b ^= c; b <<<= 12
    mov eax, [esp + 32]     ; x8
    add eax, [esp + 48]     ; x12
    mov [esp + 32], eax
    mov eax, [esp + 16]     ; x4
    xor eax, [esp + 32]     ; x8
    rol eax, 12
    mov [esp + 16], eax
    ; a += b; d ^= a; d <<<= 8
    mov eax, [esp + 0]
    add eax, [esp + 16]
    mov [esp + 0], eax
    mov eax, [esp + 48]
    xor eax, [esp + 0]
    rol eax, 8
    mov [esp + 48], eax
    ; c += d; b ^= c; b <<<= 7
    mov eax, [esp + 32]
    add eax, [esp + 48]
    mov [esp + 32], eax
    mov eax, [esp + 16]
    xor eax, [esp + 32]
    rol eax, 7
    mov [esp + 16], eax
    
    ; QUARTERROUND(1, 5, 9, 13)
    mov eax, [esp + 4]
    mov ebx, [esp + 20]
    add eax, ebx
    mov [esp + 4], eax
    mov eax, [esp + 52]
    xor eax, [esp + 4]
    rol eax, 16
    mov [esp + 52], eax
    mov eax, [esp + 36]
    add eax, [esp + 52]
    mov [esp + 36], eax
    mov eax, [esp + 20]
    xor eax, [esp + 36]
    rol eax, 12
    mov [esp + 20], eax
    mov eax, [esp + 4]
    add eax, [esp + 20]
    mov [esp + 4], eax
    mov eax, [esp + 52]
    xor eax, [esp + 4]
    rol eax, 8
    mov [esp + 52], eax
    mov eax, [esp + 36]
    add eax, [esp + 52]
    mov [esp + 36], eax
    mov eax, [esp + 20]
    xor eax, [esp + 36]
    rol eax, 7
    mov [esp + 20], eax
    
    ; QUARTERROUND(2, 6, 10, 14)
    mov eax, [esp + 8]
    mov ebx, [esp + 24]
    add eax, ebx
    mov [esp + 8], eax
    mov eax, [esp + 56]
    xor eax, [esp + 8]
    rol eax, 16
    mov [esp + 56], eax
    mov eax, [esp + 40]
    add eax, [esp + 56]
    mov [esp + 40], eax
    mov eax, [esp + 24]
    xor eax, [esp + 40]
    rol eax, 12
    mov [esp + 24], eax
    mov eax, [esp + 8]
    add eax, [esp + 24]
    mov [esp + 8], eax
    mov eax, [esp + 56]
    xor eax, [esp + 8]
    rol eax, 8
    mov [esp + 56], eax
    mov eax, [esp + 40]
    add eax, [esp + 56]
    mov [esp + 40], eax
    mov eax, [esp + 24]
    xor eax, [esp + 40]
    rol eax, 7
    mov [esp + 24], eax
    
    ; QUARTERROUND(3, 7, 11, 15)
    mov eax, [esp + 12]
    mov ebx, [esp + 28]
    add eax, ebx
    mov [esp + 12], eax
    mov eax, [esp + 60]
    xor eax, [esp + 12]
    rol eax, 16
    mov [esp + 60], eax
    mov eax, [esp + 44]
    add eax, [esp + 60]
    mov [esp + 44], eax
    mov eax, [esp + 28]
    xor eax, [esp + 44]
    rol eax, 12
    mov [esp + 28], eax
    mov eax, [esp + 12]
    add eax, [esp + 28]
    mov [esp + 12], eax
    mov eax, [esp + 60]
    xor eax, [esp + 12]
    rol eax, 8
    mov [esp + 60], eax
    mov eax, [esp + 44]
    add eax, [esp + 60]
    mov [esp + 44], eax
    mov eax, [esp + 28]
    xor eax, [esp + 44]
    rol eax, 7
    mov [esp + 28], eax
    
    ;DIAGONAL ROUND
    
    ; QUARTERROUND(0, 5, 10, 15)
    mov eax, [esp + 0]
    mov ebx, [esp + 20]
    add eax, ebx
    mov [esp + 0], eax
    mov eax, [esp + 60]
    xor eax, [esp + 0]
    rol eax, 16
    mov [esp + 60], eax
    mov eax, [esp + 40]
    add eax, [esp + 60]
    mov [esp + 40], eax
    mov eax, [esp + 20]
    xor eax, [esp + 40]
    rol eax, 12
    mov [esp + 20], eax
    mov eax, [esp + 0]
    add eax, [esp + 20]
    mov [esp + 0], eax
    mov eax, [esp + 60]
    xor eax, [esp + 0]
    rol eax, 8
    mov [esp + 60], eax
    mov eax, [esp + 40]
    add eax, [esp + 60]
    mov [esp + 40], eax
    mov eax, [esp + 20]
    xor eax, [esp + 40]
    rol eax, 7
    mov [esp + 20], eax
    
    ; QUARTERROUND(1, 6, 11, 12)
    mov eax, [esp + 4]
    mov ebx, [esp + 24]
    add eax, ebx
    mov [esp + 4], eax
    mov eax, [esp + 48]
    xor eax, [esp + 4]
    rol eax, 16
    mov [esp + 48], eax
    mov eax, [esp + 44]
    add eax, [esp + 48]
    mov [esp + 44], eax
    mov eax, [esp + 24]
    xor eax, [esp + 44]
    rol eax, 12
    mov [esp + 24], eax
    mov eax, [esp + 4]
    add eax, [esp + 24]
    mov [esp + 4], eax
    mov eax, [esp + 48]
    xor eax, [esp + 4]
    rol eax, 8
    mov [esp + 48], eax
    mov eax, [esp + 44]
    add eax, [esp + 48]
    mov [esp + 44], eax
    mov eax, [esp + 24]
    xor eax, [esp + 44]
    rol eax, 7
    mov [esp + 24], eax
    
    ; QUARTERROUND(2, 7, 8, 13)
    mov eax, [esp + 8]
    mov ebx, [esp + 28]
    add eax, ebx
    mov [esp + 8], eax
    mov eax, [esp + 52]
    xor eax, [esp + 8]
    rol eax, 16
    mov [esp + 52], eax
    mov eax, [esp + 32]
    add eax, [esp + 52]
    mov [esp + 32], eax
    mov eax, [esp + 28]
    xor eax, [esp + 32]
    rol eax, 12
    mov [esp + 28], eax
    mov eax, [esp + 8]
    add eax, [esp + 28]
    mov [esp + 8], eax
    mov eax, [esp + 52]
    xor eax, [esp + 8]
    rol eax, 8
    mov [esp + 52], eax
    mov eax, [esp + 32]
    add eax, [esp + 52]
    mov [esp + 32], eax
    mov eax, [esp + 28]
    xor eax, [esp + 32]
    rol eax, 7
    mov [esp + 28], eax
    
    ; QUARTERROUND(3, 4, 9, 14)
    mov eax, [esp + 12]
    mov ebx, [esp + 16]
    add eax, ebx
    mov [esp + 12], eax
    mov eax, [esp + 56]
    xor eax, [esp + 12]
    rol eax, 16
    mov [esp + 56], eax
    mov eax, [esp + 36]
    add eax, [esp + 56]
    mov [esp + 36], eax
    mov eax, [esp + 16]
    xor eax, [esp + 36]
    rol eax, 12
    mov [esp + 16], eax
    mov eax, [esp + 12]
    add eax, [esp + 16]
    mov [esp + 12], eax
    mov eax, [esp + 56]
    xor eax, [esp + 12]
    rol eax, 8
    mov [esp + 56], eax
    mov eax, [esp + 36]
    add eax, [esp + 56]
    mov [esp + 36], eax
    mov eax, [esp + 16]
    xor eax, [esp + 36]
    rol eax, 7
    mov [esp + 16], eax
    
    dec ecx
    jnz round_loop
    
    ; Складываем с исходным состоянием и записываем в output
    mov ecx, 16
final_loop:
    mov eax, [esp + ecx*4 - 4]  ; обработанное состояние
    add eax, [esi + ecx*4 - 4]  ; + исходное состояние
    mov [edi + ecx*4 - 4], eax  ; ? output
    loop final_loop
    
    add esp, 64
    pop edi
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret
chacha20_block ENDP

END