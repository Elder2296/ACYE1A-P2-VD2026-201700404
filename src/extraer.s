// extraer.s - Recupera el mensaje oculto en los LSB
.global extraer

.equ MAX_MSG, 100

.section .rodata
titulo:   .asciz "Mensaje oculto: "
err_msg:  .asciz "Error: la imagen no contiene un mensaje valido.\n"
t_byte:   .asciz "Byte "
t_dos:    .asciz ": "
t_and:    .asciz " AND 1 = "
salto:    .asciz "\n"

.section .bss
recuperado: .skip MAX_MSG + 1

.macro  texto etiqueta
    ldr     x0, =\etiqueta
    bl      print_str
.endm
.macro  numero reg
    mov     w0, \reg
    bl      print_num
.endm

.section .text
extraer:
    stp     x29, x30, [sp, #-96]!
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    ldr     x0, =imagen
    ldur    w20, [x0, #18]          // ancho
    ldur    w21, [x0, #22]          // alto
    cmp     w21, #0
    cneg    w21, w21, lt
    ldur    w1, [x0, #10]
    add     x22, x0, x1             // x22 = fila actual
    add     w23, w20, w20, lsl #1   // w23 = bytes de color por fila
    add     w24, w23, #3
    and     w24, w24, #~3           // w24 = stride
    umull   x19, w23, w21           // x19 = bytes de color disponibles
    mov     w25, #0                 // posicion dentro de la fila
    mov     x26, #0                 // bytes leidos
    mov     x27, #0                 // caracteres recuperados

caracter:
    add     x0, x26, #8
    cmp     x0, x19                 // quedan 8 bytes en la imagen?
    b.hi    invalido
    mov     w28, #0                 // w28 = caracter en construccion
    mov     w21, #0                 // numero de bit
bit:
    ldrb    w20, [x22, x25]
    and     w9, w20, #1             // extraer el LSB
    lsl     w9, w9, w21             // ponerlo en su posicion
    orr     w28, w28, w9

    cmp     x26, #3                 // imprimir solo el primer pixel
    b.hs    siguiente
    texto   t_byte
    numero  w26
    texto   t_dos
    numero  w20
    texto   t_and
    and     w0, w20, #1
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

    ldr     x0, =recuperado
    strb    w28, [x0, x27]
    cbz     w28, mostrar            // byte nulo = fin del mensaje
    add     x27, x27, #1
    cmp     x27, #MAX_MSG
    b.ls    caracter                // el caracter 101 solo puede ser el 0

invalido:
    texto   err_msg
    b       salir
mostrar:
    texto   titulo
    texto   recuperado
    texto   salto
salir:
    ldp     x19, x20, [sp, #16]
    ldp     x21, x22, [sp, #32]
    ldp     x23, x24, [sp, #48]
    ldp     x25, x26, [sp, #64]
    ldp     x27, x28, [sp, #80]
    ldp     x29, x30, [sp], #96
    ret
