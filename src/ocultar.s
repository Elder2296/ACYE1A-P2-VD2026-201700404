// ocultar.s - Oculta un mensaje en el bit menos significativo (LSB)
.global ocultar

.equ MAX_MSG, 100                   // igual al limite de extraccion

.section .rodata
suf_oculto: .asciz ".oculto.bmp"
pide:       .asciz "Mensaje a ocultar: "
err_largo:  .asciz "Error: el mensaje supera los 100 caracteres.\n"
err_cabe:   .asciz "Advertencia: el mensaje no cabe en esta imagen.\n"
t_byte:     .asciz "Byte "
t_and:      .asciz ": AND 254 = "
t_or:       .asciz ", OR "
t_igual:    .asciz " = "
t_orig:     .asciz ": original "
salto:      .asciz "\n"

.section .bss
mensaje:    .skip 256

.macro  texto etiqueta
    ldr     x0, =\etiqueta
    bl      print_str
.endm
.macro  numero reg
    mov     w0, \reg
    bl      print_num
.endm

.section .text
ocultar:
    stp     x29, x30, [sp, #-96]!
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    texto   pide
    ldr     x0, =mensaje
    mov     x1, #256
    bl      leer_linea              // quita el '\n' y pone 0 al final
    cmp     x0, #0
    b.lt    salir
    mov     x19, x0                 // x19 = longitud
    cmp     x19, #MAX_MSG
    b.gt    muy_largo

    bl      copiar_imagen
    ldr     x0, =copia
    ldur    w20, [x0, #18]          // ancho
    ldur    w21, [x0, #22]          // alto
    cmp     w21, #0
    cneg    w21, w21, lt

    // Capacidad: (longitud + 1) * 8 <= ancho * alto * 3
    add     x1, x19, #1
    lsl     x1, x1, #3
    umull   x2, w20, w21
    add     x2, x2, x2, lsl #1
    cmp     x1, x2
    b.hi    no_cabe

    ldur    w1, [x0, #10]
    add     x22, x0, x1             // x22 = fila actual
    add     w23, w20, w20, lsl #1   // w23 = bytes de color por fila
    add     w24, w23, #3
    and     w24, w24, #~3           // w24 = stride
    mov     w25, #0                 // w25 = posicion dentro de la fila
    mov     x26, #0                 // x26 = bytes usados en total
    ldr     x27, =mensaje
    add     x19, x19, #1            // incluir el 0 final

caracter:
    ldrb    w28, [x27], #1          // w28 = caracter
    mov     w21, #0                 // w21 = numero de bit (0 a 7)
bit:
    ldrb    w20, [x22, x25]         // byte de color original
    and     w9, w20, #0xFE          // limpiar el LSB
    lsr     w10, w28, w21
    and     w10, w10, #1            // bit del mensaje
    orr     w9, w9, w10
    strb    w9, [x22, x25]

    cmp     x26, #3                 // imprimir solo el primer pixel
    b.hs    siguiente
    texto   t_byte
    numero  w26
    texto   t_orig
    numero  w20
    texto   t_and
    and     w0, w20, #0xFE
    bl      print_num
    texto   t_or
    lsr     w10, w28, w21
    and     w0, w10, #1
    bl      print_num
    texto   t_igual
    ldrb    w0, [x22, x25]
    bl      print_num
    texto   salto

siguiente:
    add     x26, x26, #1
    add     w25, w25, #1
    cmp     w25, w23
    b.lo    1f
    mov     w25, #0                 // fin de fila: saltar el relleno
    add     x22, x22, x24
1:  add     w21, w21, #1
    cmp     w21, #8
    b.lo    bit
    subs    x19, x19, #1
    b.ne    caracter

    ldr     x0, =suf_oculto
    bl      guardar
    b       salir

muy_largo:
    texto   err_largo
    b       salir
no_cabe:
    texto   err_cabe
salir:
    ldp     x19, x20, [sp, #16]
    ldp     x21, x22, [sp, #32]
    ldp     x23, x24, [sp, #48]
    ldp     x25, x26, [sp, #64]
    ldp     x27, x28, [sp, #80]
    ldp     x29, x30, [sp], #96
    ret
