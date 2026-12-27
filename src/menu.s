// menu.s - Menu principal
.global menu

.section .rodata
txt_menu:
    .ascii  "\n==== MENU PRINCIPAL ====\n"
    .ascii  "1. Aplicar filtro sepia\n"
    .ascii  "2. Aplicar escala de grises\n"
    .ascii  "3. Aplicar negativo fotografico\n"
    .ascii  "4. Ocultar mensaje en la imagen\n"
    .ascii  "5. Extraer mensaje de la imagen\n"
    .ascii  "6. Salir\n"
    .ascii  "========================\n"
    .asciz  "Seleccione una opcion: "

msg_sepia:    .asciz "[sepia: pendiente]\n"
msg_grises:   .asciz "[grises: pendiente]\n"
msg_negativo: .asciz "[negativo: pendiente]\n"
msg_ocultar:  .asciz "[ocultar: pendiente]\n"
msg_extraer:  .asciz "[extraer: pendiente]\n"
msg_salir:    .asciz "Saliendo...\n"
msg_invalida: .asciz "Opcion invalida.\n"

.section .bss
opcion:       .skip 8

.section .text
// void menu(void): repite hasta elegir 6 (o fin de entrada)
menu:
    stp     x29, x30, [sp, #-16]!   // guardar frame pointer y retorno
    mov     x29, sp

ciclo:
    ldr     x0, =txt_menu
    bl      print_str

    ldr     x0, =opcion
    mov     x1, #8
    bl      leer_linea
    cmp     x0, #0
    b.lt    fin                     // fin de entrada (Ctrl+D)
    cmp     x0, #1                  // debe ser exactamente 1 caracter
    b.ne    invalida

    ldr     x1, =opcion
    ldrb    w2, [x1]
    cmp     w2, #'1'
    b.eq    op_sepia
    cmp     w2, #'2'
    b.eq    op_grises
    cmp     w2, #'3'
    b.eq    op_negativo
    cmp     w2, #'4'
    b.eq    op_ocultar
    cmp     w2, #'5'
    b.eq    op_extraer
    cmp     w2, #'6'
    b.eq    op_salir

invalida:
    ldr     x0, =msg_invalida
    bl      print_str
    b       ciclo

// Aqui despues cambiaras cada mensaje por un "bl" a tu rutina
op_sepia:
    ldr     x0, =msg_sepia
    bl      print_str
    b       ciclo
op_grises:
    bl      grises
    b       ciclo
op_negativo:
    ldr     x0, =msg_negativo
    bl      print_str
    b       ciclo
op_ocultar:
    ldr     x0, =msg_ocultar
    bl      print_str
    b       ciclo
op_extraer:
    ldr     x0, =msg_extraer
    bl      print_str
    b       ciclo
op_salir:
    ldr     x0, =msg_salir
    bl      print_str

fin:
    ldp     x29, x30, [sp], #16
    ret
