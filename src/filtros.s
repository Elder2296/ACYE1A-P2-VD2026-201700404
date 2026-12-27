// filtros.s - Escala de grises y sepia (misma rutina, distinta matriz)
.global grises
.global sepia
.global negativo

.equ SYS_OPENAT, 56
.equ SYS_CLOSE,  57
.equ SYS_WRITE,  64
.equ MAX_IMG,    8388608

.section .rodata
// Cada fila: peso de R, peso de G, peso de B (escalados por 1024)
.balign 4
m_grises:   .word 306, 601, 117      // R'
            .word 306, 601, 117      // G'
            .word 306, 601, 117      // B'
m_sepia:    .word 402, 787, 194      // R'
            .word 357, 702, 172      // G'
            .word 279, 547, 134      // B'
suf_gris:   .asciz ".gris.bmp"
suf_sepia:  .asciz ".sepia.bmp"
suf_neg:    .asciz ".negativo.bmp"
t_255:      .asciz "\n255 - "
msg_ok:     .asciz "Listo. Imagen guardada en: "
err_salida: .asciz "Error: no se pudo guardar el archivo.\n"
t_ini:      .asciz "\nPrimer pixel (RGB): "
t_nuevo:    .asciz "Nuevo pixel (RGB): "
t_canal_r:  .asciz "\n-- Canal R' --\n"
t_canal_g:  .asciz "\n-- Canal G' --\n"
t_canal_b:  .asciz "\n-- Canal B' --\n"
t_por:      .asciz " x "
t_igual:    .asciz " = "
t_suma:     .asciz "Suma = "
t_red:      .asciz "Suma+512 = "
t_div:      .asciz ">> 10 = "
t_sat:      .asciz "Saturado = "
t_coma:     .asciz ", "
salto:      .asciz "\n"

.section .bss
copia:       .skip MAX_IMG
ruta_salida: .skip 272
digitos:     .skip 16

// Macros para imprimir
.macro  texto etiqueta
    ldr     x0, =\etiqueta
    bl      print_str
.endm
.macro  numero reg
    mov     w0, \reg
    bl      print_num
.endm

.section .text
grises:
    ldr     x0, =m_grises
    ldr     x1, =suf_gris
    b       aplicar
sepia:
    ldr     x0, =m_sepia
    ldr     x1, =suf_sepia
    b       aplicar

negativo:
    mov     x0, #0                  // sin matriz = negativo
    ldr     x1, =suf_neg
    b       aplicar

// aplicar(x0 = matriz, x1 = sufijo del archivo de salida)
aplicar:
    stp     x29, x30, [sp, #-96]!
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]
    mov     x19, x0                 // x19 = matriz
    mov     x20, x1                 // x20 = sufijo

    // 1. Copiar la imagen para no modificar la original
    ldr     x0, =imagen
    ldr     x21, =copia             // x21 = copia
    ldr     x2, =tam_archivo
    ldr     x22, [x2]               // x22 = tamano
    mov     x3, #0
copiar:
    ldrb    w4, [x0, x3]
    strb    w4, [x21, x3]
    add     x3, x3, #1
    cmp     x3, x22
    b.lo    copiar

    // 2. Datos de la cabecera
    ldur    w23, [x21, #18]         // w23 = ancho
    ldur    w24, [x21, #22]         // w24 = alto
    cmp     w24, #0
    cneg    w24, w24, lt
    ldur    w0, [x21, #10]          // offset de pixeles
    add     x25, x21, x0            // x25 = fila actual
    add     w26, w23, w23, lsl #1
    add     w26, w26, #3
    and     w26, w26, #~3           // w26 = stride

    mov     x0, x25                 // imprimir calculo del primer pixel
    mov     x1, x19
    cbnz    x19, con_matriz
    bl      mostrar_negativo
    b       fila
con_matriz:
    bl      mostrar_pasos

    // 3. Recorrer filas y pixeles
fila:
    mov     x27, x25                // x27 = pixel actual
    mov     w28, w23                // w28 = pixeles que faltan
pixel:
    ldrb    w4, [x27]               // B original
    ldrb    w3, [x27, #1]           // G original
    ldrb    w2, [x27, #2]           // R original
    cbnz    x19, lineal
    eor     w4, w4, #0xFF           // 255 - B
    eor     w3, w3, #0xFF           // 255 - G
    eor     w2, w2, #0xFF           // 255 - R
    strb    w4, [x27]
    strb    w3, [x27, #1]
    strb    w2, [x27, #2]
    b       avanzar
lineal:
    mov     x1, x19                 // fila R'
    bl      canal
    strb    w0, [x27, #2]
    add     x1, x19, #12            // fila G'
    bl      canal
    strb    w0, [x27, #1]
    add     x1, x19, #24            // fila B'
    bl      canal
    strb    w0, [x27]
avanzar:
    add     x27, x27, #3
    subs    w28, w28, #1
    b.ne    pixel
    add     x25, x25, x26           // siguiente fila (salta el relleno)
    subs    w24, w24, #1
    b.ne    fila

    // 4. Nombre de salida: ruta + sufijo
    ldr     x0, =ruta
    ldr     x1, =ruta_salida
nombre:
    ldrb    w2, [x0], #1
    cbz     w2, agregar
    strb    w2, [x1], #1
    b       nombre
agregar:
    ldrb    w2, [x20], #1
    strb    w2, [x1], #1
    cbnz    w2, agregar

    // 5. Crear el archivo y escribirlo
    mov     x0, #-100
    ldr     x1, =ruta_salida
    mov     x2, #577                // escribir | crear | vaciar
    mov     x3, #0644
    mov     x8, #SYS_OPENAT
    svc     #0
    cmp     x0, #0
    b.lt    fallo
    mov     x23, x0                 // descriptor
    ldr     x1, =copia
    mov     x2, x22
    mov     x8, #SYS_WRITE
    svc     #0
    mov     x24, x0                 // bytes escritos
    mov     x0, x23
    mov     x8, #SYS_CLOSE
    svc     #0
    cmp     x24, x22
    b.ne    fallo
    texto   msg_ok
    texto   ruta_salida
    texto   salto
    b       listo
fallo:
    texto   err_salida
listo:
    ldp     x19, x20, [sp, #16]
    ldp     x21, x22, [sp, #32]
    ldp     x23, x24, [sp, #48]
    ldp     x25, x26, [sp, #64]
    ldp     x27, x28, [sp, #80]
    ldp     x29, x30, [sp], #96
    ret

// canal(x1 = fila de la matriz, w2 = R, w3 = G, w4 = B) -> w0 = nuevo valor
canal:
    ldp     w5, w6, [x1]            // peso R, peso G
    ldr     w7, [x1, #8]            // peso B
    mul     w0, w5, w2
    madd    w0, w6, w3, w0
    madd    w0, w7, w4, w0
    add     w0, w0, #512            // redondeo
    lsr     w0, w0, #10             // dividir entre 1024
    mov     w5, #255
    cmp     w0, w5
    csel    w0, w5, w0, hi          // saturar a 255
    ret

// mostrar_pasos(x0 = primer pixel, x1 = matriz)
mostrar_pasos:
    stp     x29, x30, [sp, #-80]!
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    mov     x19, x1                 // fila actual de la matriz
    ldrb    w20, [x0, #2]           // R
    ldrb    w21, [x0, #1]           // G
    ldrb    w22, [x0]               // B

    texto   t_ini
    numero  w20
    texto   t_coma
    numero  w21
    texto   t_coma
    numero  w22

    mov     w23, #0                 // canal: 0 = R', 1 = G', 2 = B'
    mov     x26, #0                 // resultados, un byte por canal
por_canal:
    ldr     x0, =t_canal_r
    ldr     x1, =t_canal_g
    cmp     w23, #1
    csel    x0, x1, x0, eq
    ldr     x1, =t_canal_b
    cmp     w23, #2
    csel    x0, x1, x0, eq
    bl      print_str

    mov     w24, #0                 // w24 = suma
    mov     w25, w20
    bl      termino
    mov     w25, w21
    bl      termino
    mov     w25, w22
    bl      termino

    texto   t_suma
    numero  w24
    texto   salto
    add     w24, w24, #512
    texto   t_red
    numero  w24
    texto   salto
    lsr     w24, w24, #10
    texto   t_div
    numero  w24
    texto   salto
    mov     w0, #255
    cmp     w24, w0
    csel    w24, w0, w24, hi
    texto   t_sat
    numero  w24
    texto   salto

    lsl     w1, w23, #3
    lsl     x0, x24, x1
    orr     x26, x26, x0
    add     w23, w23, #1
    cmp     w23, #3
    b.lt    por_canal

    texto   t_nuevo
    and     w0, w26, #0xFF
    bl      print_num
    texto   t_coma
    ubfx    w0, w26, #8, #8
    bl      print_num
    texto   t_coma
    ubfx    w0, w26, #16, #8
    bl      print_num
    texto   salto

    ldp     x19, x20, [sp, #16]
    ldp     x21, x22, [sp, #32]
    ldp     x23, x24, [sp, #48]
    ldp     x25, x26, [sp, #64]
    ldp     x29, x30, [sp], #80
    ret

// mostrar_negativo(x0 = primer pixel)
mostrar_negativo:
    stp     x29, x30, [sp, #-48]!
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    ldrb    w19, [x0, #2]           // R
    ldrb    w20, [x0, #1]           // G
    ldrb    w21, [x0]               // B

    texto   t_ini
    numero  w19
    texto   t_coma
    numero  w20
    texto   t_coma
    numero  w21

    eor     w19, w19, #0xFF
    eor     w20, w20, #0xFF
    eor     w21, w21, #0xFF

    // "255 - original = nuevo" (original = 255 - nuevo)
    .irp    reg, w19, w20, w21
    texto   t_255
    mov     w22, #255
    sub     w22, w22, \reg
    numero  w22
    texto   t_igual
    numero  \reg
    .endr

    texto   salto
    texto   t_nuevo
    numero  w19
    texto   t_coma
    numero  w20
    texto   t_coma
    numero  w21
    texto   salto

    ldp     x19, x20, [sp, #16]
    ldp     x21, x22, [sp, #32]
    ldp     x29, x30, [sp], #48
    ret

// Imprime "peso x valor = producto" y lo suma en w24 (usa x19 y w25)
termino:
    stp     x29, x30, [sp, #-16]!
    ldr     w0, [x19]
    bl      print_num
    texto   t_por
    numero  w25
    texto   t_igual
    ldr     w0, [x19], #4           // leer peso y avanzar
    mul     w25, w0, w25
    add     w24, w24, w25
    numero  w25
    texto   salto
    ldp     x29, x30, [sp], #16
    ret

// print_num(w0 = numero sin signo)
print_num:
    stp     x29, x30, [sp, #-16]!
    ldr     x1, =digitos
    add     x1, x1, #15
    mov     w2, #10
1:  udiv    w3, w0, w2
    msub    w4, w3, w2, w0
    add     w4, w4, #'0'
    strb    w4, [x1, #-1]!
    mov     w0, w3
    cbnz    w0, 1b
    mov     x0, x1
    bl      print_str
    ldp     x29, x30, [sp], #16
    ret
