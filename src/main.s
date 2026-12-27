// main.s - Punto de entrada: pide la ruta y muestra el menu
.global _start

.equ SYS_EXIT, 93
.equ MAX_RUTA, 256

.section .rodata
msg_ruta:    .asciz "Ingrese la ruta absoluta del BMP: "
msg_err_abs: .asciz "Error: la ruta debe ser absoluta (empezar con '/').\n"

.section .bss
.global ruta
ruta:        .skip MAX_RUTA

.section .text
_start:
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
    // PENDIENTE: abrir el archivo, validar la cabecera y cargar la imagen
    bl      cargar
    cmp     x0, #0
    b.ne    pedir_ruta      // si falló, pedir otra ruta
    bl      menu

salir:
    mov     x0, #0
    mov     x8, #SYS_EXIT
    svc     #0
