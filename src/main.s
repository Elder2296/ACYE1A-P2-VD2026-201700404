// main.s - Entrada desde C: pide la ruta y muestra el menu
.global asm_main

.equ MAX_RUTA, 256

.section .rodata
msg_ruta:    .asciz "Ingrese la ruta absoluta del BMP: "
msg_err_abs: .asciz "Error: la ruta debe ser absoluta (empezar con '/').\n"

.section .bss
.global ruta
ruta:        .skip MAX_RUTA

.section .text
.type asm_main, %function
asm_main:
    // prólogo: va ANTES de pedir_ruta para ejecutarse una sola vez
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

pedir_ruta:
    ldr     x0, =msg_ruta
    bl      print_str

    ldr     x0, =ruta
    mov     x1, #MAX_RUTA
    bl      leer_linea          // x0 = longitud, o -1 si no hay mas entrada
    cmp     x0, #0
    b.lt    salir

    ldr     x1, =ruta
    ldrb    w2, [x1]            // primer caracter de la ruta
    cmp     w2, #'/'
    b.eq    ruta_ok

    ldr     x0, =msg_err_abs
    bl      print_str
    b       pedir_ruta

ruta_ok:
    bl      cargar
    cmp     x0, #0
    b.ne    pedir_ruta          // si falló, pedir otra ruta
    bl      menu

salir:
    ldp     x19, x20, [sp, #16]
    ldp     x21, x22, [sp, #32]
    ldp     x23, x24, [sp, #48]
    ldp     x25, x26, [sp, #64]
    ldp     x27, x28, [sp, #80]
    ldp     x29, x30, [sp], #96
    mov     w0, #0              // valor que retorna a C
    ret
    