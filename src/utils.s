// utils.s - Entrada y salida con syscalls de Linux
.global print_str
.global leer_linea

.equ SYS_READ,  63
.equ SYS_WRITE, 64
.equ STDIN,     0
.equ STDOUT,    1

.section .text
// void print_str(x0 = cadena terminada en 0)
print_str:
    mov     x1, x0              // x1 = direccion del texto
    mov     x2, #0              // x2 = longitud
1:  ldrb    w3, [x1, x2]
    cbz     w3, 2f
    add     x2, x2, #1
    b       1b
2:  mov     x0, #STDOUT
    mov     x8, #SYS_WRITE
    svc     #0
    ret

// long leer_linea(x0 = buffer, x1 = tamano del buffer)
// Lee byte por byte hasta '\n', termina la cadena con 0 y descarta el sobrante.
// Devuelve la longitud guardada, o -1 si no habia nada que leer.
leer_linea:
    mov     x9, x0              // x9  = buffer
    sub     x10, x1, #1         // x10 = maximo (deja espacio para el 0)
    mov     x11, #0             // x11 = longitud
    sub     sp, sp, #16         // espacio temporal para 1 byte
3:  mov     x0, #STDIN
    mov     x1, sp
    mov     x2, #1
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, #0
    b.le    5f                  // fin de entrada o error
    ldrb    w12, [sp]
    cmp     w12, #'\n'
    b.eq    6f
    cmp     x11, x10
    b.ge    3b                  // buffer lleno: descartar
    strb    w12, [x9, x11]
    add     x11, x11, #1
    b       3b
5:  cbnz    x11, 6f
    mov     x0, #-1
    b       7f
6:  strb    wzr, [x9, x11]
    mov     x0, x11
7:  add     sp, sp, #16
    ret
