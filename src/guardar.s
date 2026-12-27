// guardar.s - Copia de trabajo de la imagen y escritura del archivo nuevo
.global copiar_imagen
.global guardar
.global copia

.equ SYS_OPENAT, 56
.equ SYS_CLOSE,  57
.equ SYS_WRITE,  64
.equ MAX_IMG,    8388608

.section .rodata
msg_ok:     .asciz "Listo. Imagen guardada en: "
err_salida: .asciz "Error: no se pudo guardar el archivo.\n"
salto:      .asciz "\n"

.section .bss
copia:       .skip MAX_IMG
ruta_salida: .skip 272

.section .text
// void copiar_imagen(void): deja en 'copia' la imagen original
copiar_imagen:
    ldr     x0, =imagen
    ldr     x1, =copia
    ldr     x2, =tam_archivo
    ldr     x2, [x2]
    mov     x3, #0
1:  ldrb    w4, [x0, x3]
    strb    w4, [x1, x3]
    add     x3, x3, #1
    cmp     x3, x2
    b.lo    1b
    ret

// void guardar(x0 = sufijo): escribe 'copia' en ruta + sufijo
guardar:
    stp     x29, x30, [sp, #-48]!
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0                 // sufijo

    ldr     x0, =ruta
    ldr     x1, =ruta_salida
2:  ldrb    w2, [x0], #1
    cbz     w2, 3f
    strb    w2, [x1], #1
    b       2b
3:  ldrb    w2, [x19], #1
    strb    w2, [x1], #1
    cbnz    w2, 3b

    mov     x0, #-100
    ldr     x1, =ruta_salida
    mov     x2, #577                // escribir | crear | vaciar
    mov     x3, #0644
    mov     x8, #SYS_OPENAT
    svc     #0
    cmp     x0, #0
    b.lt    4f
    mov     x20, x0                 // descriptor
    ldr     x1, =tam_archivo
    ldr     x21, [x1]               // tamano
    ldr     x1, =copia
    mov     x2, x21
    mov     x8, #SYS_WRITE
    svc     #0
    mov     x22, x0                 // bytes escritos
    mov     x0, x20
    mov     x8, #SYS_CLOSE
    svc     #0
    cmp     x22, x21
    b.ne    4f
    ldr     x0, =msg_ok
    bl      print_str
    ldr     x0, =ruta_salida
    bl      print_str
    ldr     x0, =salto
    bl      print_str
    b       5f
4:  ldr     x0, =err_salida
    bl      print_str
5:  ldp     x19, x20, [sp, #16]
    ldp     x21, x22, [sp, #32]
    ldp     x29, x30, [sp], #48
    ret
