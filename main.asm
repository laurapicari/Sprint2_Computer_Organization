global _start

section .data
    msgA db "Digite A - Energia solar disponivel 0 ou 1: "
    lenA equ $ - msgA

    msgB db "Digite B - Bateria acima de 40 porcento 0 ou 1: "
    lenB equ $ - msgB

    msgC db "Digite C - Horario de pico 0 ou 1: "
    lenC equ $ - msgC

    msgD db "Digite D - Equipamento solicitado 0 ou 1: "
    lenD equ $ - msgD

    msgResultado db 10, "Resultado S = "
    lenResultado equ $ - msgResultado

    msgAutorizado db 10, "Carga prioritaria AUTORIZADA.", 10
    lenAutorizado equ $ - msgAutorizado

    msgNegado db 10, "Carga prioritaria NAO autorizada.", 10
    lenNegado equ $ - msgNegado

    quebraLinha db 10

section .bss
    entrada resb 2
    A resb 1
    B resb 1
    C resb 1
    D resb 1
    S resb 1

section .text

_start:

    ; Ler A
    mov eax, 4
    mov ebx, 1
    mov ecx, msgA
    mov edx, lenA
    int 0x80

    call ler_entrada
    mov [A], al

    ; Ler B
    mov eax, 4
    mov ebx, 1
    mov ecx, msgB
    mov edx, lenB
    int 0x80

    call ler_entrada
    mov [B], al

    ; Ler C
    mov eax, 4
    mov ebx, 1
    mov ecx, msgC
    mov edx, lenC
    int 0x80

    call ler_entrada
    mov [C], al

    ; Ler D
    mov eax, 4
    mov ebx, 1
    mov ecx, msgD
    mov edx, lenD
    int 0x80

    call ler_entrada
    mov [D], al

    ; Expressao simplificada:
    ; S = D . (A + B . C')
    ;
    ; C' = NOT C
    ; B.C' = B AND C'
    ; A + B.C' = A OR B.C'
    ; S = D AND resultado

    ; Calcular C'
    mov al, [C]
    cmp al, 0
    je c_zero

c_um:
    mov al, 0
    jmp continua_calculo

c_zero:
    mov al, 1

continua_calculo:

    ; AL = C'
    ; Calcular B . C'
    mov bl, [B]
    and al, bl

    ; Calcular A + B.C'
    mov bl, [A]
    or al, bl

    ; Calcular D . resultado
    mov bl, [D]
    and al, bl

    ; Guardar S
    mov [S], al

    ; Mostrar "Resultado S = "
    mov eax, 4
    mov ebx, 1
    mov ecx, msgResultado
    mov edx, lenResultado
    int 0x80

    ; Converter S para caractere ASCII
    mov al, [S]
    add al, '0'
    mov [entrada], al

    ; Mostrar valor de S
    mov eax, 4
    mov ebx, 1
    mov ecx, entrada
    mov edx, 1
    int 0x80

    ; Verificar se S = 1
    mov al, [S]
    cmp al, 1
    je autorizado

nao_autorizado:
    mov eax, 4
    mov ebx, 1
    mov ecx, msgNegado
    mov edx, lenNegado
    int 0x80
    jmp fim

autorizado:
    mov eax, 4
    mov ebx, 1
    mov ecx, msgAutorizado
    mov edx, lenAutorizado
    int 0x80

fim:
    mov eax, 1
    mov ebx, 0
    int 0x80


; -----------------------------------
; Funcao para ler entrada 0 ou 1
; Retorna o valor numerico em AL
; -----------------------------------
ler_entrada:
    mov eax, 3
    mov ebx, 0
    mov ecx, entrada
    mov edx, 2
    int 0x80

    mov al, [entrada]
    sub al, '0'
    ret