section .data
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234

    ; Addressing modes
    numbers   dq 10, 20, 30, 40, 50

    ; Bitwise operations
    bit_a     db 0x3C
    bit_b     db 0x0F

section .bss
    rax_final       resq 1

    ; Addressing modes
    direct_result   resq 1
    indirect_result resq 1
    indexed_result  resq 1
    elem1_result    resq 1
    elem2_result    resq 1
    elem4_result    resq 1
    combined_result resq 1

    ; Flags
    flags_zero      resq 1
    flags_borrow    resq 1
    flags_overflow  resq 1

    ; Bitwise operations
    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

section .text
global main

main:
    mov rbp, rsp

    ; Part 1
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al,  [byte_data]
    mov dx,  [word_data]

    mov rax, 0x123456789ABCDEF0
    movzx esi, al
    movzx edi, ah
    movzx r8d, ax
    mov   r9d, eax

    mov al, 0x55
    mov ax, 0x1122
    mov eax, 0xAABBCCDD

    mov [rax_final], rax

    ; Part 2
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    mov rax, [numbers]
    mov [direct_result], rax

    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_result], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [indexed_result], rax

    mov rax, [rbx + 8]
    mov [elem1_result], rax
    mov rax, [rbx + 16]
    mov [elem2_result], rax
    mov rcx, 4
    mov rax, [rbx + rcx*8]
    mov [elem4_result], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8 + 8]
    mov [combined_result], rax

    ; Part 3
    mov rax, 25
    sub rax, 25
    pushfq
    pop qword [flags_zero]

    mov ax, 3
    sub ax, 5
    pushfq
    pop qword [flags_borrow]

    mov al, 127
    add al, 1
    pushfq
    pop qword [flags_overflow]

    ; Part 4
    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al

    mov al, [bit_a]
    or  al, [bit_b]
    mov [or_result], al

    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al

    mov al, [bit_a]
    not al
    mov [not_result], al

    xor rax, rax
    ret