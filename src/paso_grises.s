// paso_grises.s - Imprime el calculo de grises del primer pixel
.global mostrar_grises

.section .rodata
t_ini:   .asciz "\nPrimer pixel (RGB): "
t_coma:  .asciz ", "
t_r:     .asciz "\n306 x R = "
t_g:     .asciz "\n601 x G = "
t_b:     .asciz "\n117 x B = "
t_suma:  .asciz "\nSuma     = "
t_red:   .asciz "\nSuma+512 = "
t_div:   .asciz "\n>> 10    = "
t_sat:   .asciz "\nSaturado = "
t_nuevo: .asciz "\nNuevo pixel (RGB): "
t_fin:   .asciz "\n"

.section .bss
digitos: .skip 16

.section .text
// print_num(w0 = numero sin signo): lo convierte a texto y lo imprime
print_num:
    stp     x29, x30, [sp, #-16]!
    ldr     x1, =digitos
    add     x1, x1, #15         // empezar por el final (ya hay un 0)
    mov     w2, #10
1:  udiv    w3, w0, w2          // w3 = numero / 10
    msub    w4, w3, w2, w0      // w4 = residuo
    add     w4, w4, #'0'        // digito a ASCII
    strb    w4, [x1, #-1]!
    mov     w0, w3
    cbnz    w0, 1b
    mov     x0, x1
    bl      print_str
    ldp     x29, x30, [sp], #16
    ret

// Macro: imprime un texto y luego un numero
.macro  mostrar texto, reg
    ldr     x0, =\texto
    bl      print_str
    mov     w0, \reg
    bl      print_num
.endm

mostrar_grises:
    stp     x29, x30, [sp, #-48]!
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]

    ldr     x1, =imagen
    ldur    w2, [x1, #10]       // offset de pixeles
    add     x1, x1, x2
    ldrb    w19, [x1, #2]       // R
    ldrb    w20, [x1, #1]       // G
    ldrb    w21, [x1]           // B

    mostrar t_ini, w19
    mostrar t_coma, w20
    mostrar t_coma, w21

    mov     w1, #306
    mul     w19, w19, w1        // 306*R
    mov     w1, #601
    mul     w20, w20, w1        // 601*G
    mov     w1, #117
    mul     w21, w21, w1        // 117*B
    mostrar t_r, w19
    mostrar t_g, w20
    mostrar t_b, w21

    add     w22, w19, w20
    add     w22, w22, w21
    mostrar t_suma, w22
    add     w22, w22, #512
    mostrar t_red, w22
    lsr     w22, w22, #10
    mostrar t_div, w22
    mov     w1, #255
    cmp     w22, w1
    csel    w22, w1, w22, hi    // si pasa de 255, dejar 255
    mostrar t_sat, w22

    mostrar t_nuevo, w22
    mostrar t_coma, w22
    mostrar t_coma, w22
    ldr     x0, =t_fin
    bl      print_str

    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret
