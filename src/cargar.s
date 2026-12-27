// cargar.s - Abre, lee y valida el BMP
.global cargar
.global imagen
.global tam_archivo

.equ SYS_OPENAT, 56
.equ SYS_CLOSE,  57
.equ SYS_READ,   63
.equ MAX_IMG,    8388608            // 8 MB

.section .rodata
err_abrir: .asciz "Error: no se pudo abrir el archivo.\n"
err_bmp:   .asciz "Error: no es un BMP valido de 24 bits sin compresion.\n"

.section .bss
imagen:      .skip MAX_IMG
.balign 8
tam_archivo: .skip 8

.section .text
// long cargar(void): usa la etiqueta 'ruta'. Devuelve 0 si todo bien, -1 si falla
cargar:
    stp     x29, x30, [sp, #-32]!
    stp     x19, x20, [sp, #16]

    mov     x0, #-100               // carpeta actual
    ldr     x1, =ruta
    mov     x2, #0                  // solo lectura
    mov     x8, #SYS_OPENAT
    svc     #0
    cmp     x0, #0
    b.lt    falla_abrir
    mov     x19, x0                 // x19 = descriptor del archivo
    mov     x20, #0                 // x20 = bytes leidos

leer:
    mov     x0, x19
    ldr     x1, =imagen
    add     x1, x1, x20
    ldr     x2, =MAX_IMG
    sub     x2, x2, x20
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, #0
    b.le    cerrar                  // 0 = fin del archivo
    add     x20, x20, x0
    b       leer

cerrar:
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0

    ldr     x1, =tam_archivo
    str     x20, [x1]

    // Validaciones de la cabecera
    cmp     x20, #54
    b.lt    falla_bmp
    ldr     x1, =imagen
    ldrh    w2, [x1]
    mov     w3, #0x4D42             // "BM"
    cmp     w2, w3
    b.ne    falla_bmp
    ldrh    w2, [x1, #28]           // bits por pixel
    cmp     w2, #24
    b.ne    falla_bmp
    ldur    w2, [x1, #30]           // compresion
    cbnz    w2, falla_bmp
    ldur    w3, [x1, #18]           // ancho
    cmp     w3, #0
    b.le    falla_bmp
    ldur    w4, [x1, #22]           // alto (negativo = de arriba hacia abajo)
    cmp     w4, #0
    b.eq    falla_bmp
    cneg    w4, w4, lt              // valor absoluto

    // Los pixeles deben caber dentro de lo que se leyo
    ldur    w5, [x1, #10]           // offset de pixeles
    cmp     w5, #54
    b.lo    falla_bmp
    add     x6, x3, x3, lsl #1      // ancho * 3
    add     x6, x6, #3
    and     x6, x6, #~3             // stride (multiplo de 4)
    umull   x7, w6, w4              // stride * alto
    add     x7, x7, x5
    cmp     x7, x20
    b.hi    falla_bmp

    mov     x0, #0
    b       fin

falla_abrir:
    ldr     x0, =err_abrir
    bl      print_str
    mov     x0, #-1
    b       fin
falla_bmp:
    ldr     x0, =err_bmp
    bl      print_str
    mov     x0, #-1
fin:
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret
