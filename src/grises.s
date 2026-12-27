// grises.s - Escala de grises y guardado en un archivo nuevo
.global grises

.equ SYS_OPENAT, 56
.equ SYS_CLOSE,  57
.equ SYS_WRITE,  64
.equ MAX_IMG,    8388608

.section .rodata
sufijo:    .asciz ".gris.bmp"
msg_ok:    .asciz "Listo. Imagen guardada en: "
salto:     .asciz "\n"
err_salida: .asciz "Error: no se pudo guardar el archivo.\n"

.section .bss
copia:       .skip MAX_IMG
ruta_salida: .skip 272

.section .text
grises:
    stp     x29, x30, [sp, #-32]!
    stp     x19, x20, [sp, #16]
    bl      mostrar_grises
    // 1. Copiar la imagen para no modificar la original
    ldr     x0, =imagen
    ldr     x1, =copia
    ldr     x2, =tam_archivo
    ldr     x19, [x2]               // x19 = tamano
    mov     x3, #0
copiar:
    ldrb    w4, [x0, x3]
    strb    w4, [x1, x3]
    add     x3, x3, #1
    cmp     x3, x19
    b.lo    copiar

    // 2. Datos de la cabecera
    ldur    w5, [x1, #18]           // w5 = ancho
    ldur    w6, [x1, #22]           // w6 = alto
    cmp     w6, #0
    cneg    w6, w6, lt
    ldur    w7, [x1, #10]           // offset de pixeles
    add     x7, x1, x7              // x7 = inicio de la fila actual
    add     w8, w5, w5, lsl #1
    add     w8, w8, #3
    and     w8, w8, #~3             // w8 = stride

    mov     w12, #306               // peso del rojo
    mov     w13, #601               // peso del verde
    mov     w14, #117               // peso del azul

    // 3. Recorrer filas y pixeles
fila:
    mov     x9, x7                  // x9 = pixel actual
    mov     w10, w5                 // w10 = pixeles que faltan
pixel:
    ldrb    w2, [x9]                // B
    ldrb    w3, [x9, #1]            // G
    ldrb    w4, [x9, #2]            // R
    mul     w11, w4, w12            // 306*R
    madd    w11, w3, w13, w11       // + 601*G
    madd    w11, w2, w14, w11       // + 117*B
    add     w11, w11, #512          // redondeo
    lsr     w11, w11, #10           // dividir entre 1024
    strb    w11, [x9]               // mismo gris en B, G y R
    strb    w11, [x9, #1]
    strb    w11, [x9, #2]
    add     x9, x9, #3
    subs    w10, w10, #1
    b.ne    pixel
    add     x7, x7, x8              // siguiente fila (salta el relleno)
    subs    w6, w6, #1
    b.ne    fila

    // 4. Nombre de salida: ruta + ".gris.bmp"
    ldr     x0, =ruta
    ldr     x1, =ruta_salida
nombre:
    ldrb    w2, [x0], #1
    cbz     w2, agregar
    strb    w2, [x1], #1
    b       nombre
agregar:
    ldr     x0, =sufijo
otro:
    ldrb    w2, [x0], #1
    strb    w2, [x1], #1
    cbnz    w2, otro

    // 5. Crear el archivo y escribirlo
    mov     x0, #-100
    ldr     x1, =ruta_salida
    mov     x2, #577                // escribir | crear | vaciar
    mov     x3, #0644               // permisos
    mov     x8, #SYS_OPENAT
    svc     #0
    cmp     x0, #0
    b.lt    fallo
    mov     x20, x0                 // x20 = descriptor

    mov     x0, x20
    ldr     x1, =copia
    mov     x2, x19
    mov     x8, #SYS_WRITE
    svc     #0
    cmp     x0, x19
    mov     x19, x0

    mov     x0, x20
    mov     x8, #SYS_CLOSE
    svc     #0                      // svc conserva las banderas
    b.ne    fallo

    ldr     x0, =msg_ok
    bl      print_str
    ldr     x0, =ruta_salida
    bl      print_str
    ldr     x0, =salto
    bl      print_str
    b       listo
fallo:
    ldr     x0, =err_salida
    bl      print_str
listo:
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret
