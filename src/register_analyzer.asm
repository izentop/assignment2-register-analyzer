section .data
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234
    numbers   dq 10, 20, 30, 40, 50

section .bss
    rax_final       resq 1
    direct_result   resq 1
    indirect_result resq 1
    indexed_result  resq 1
    elem1_result    resq 1
    elem2_result    resq 1
    elem4_result    resq 1
    combined_result resq 1

section .text
global main

main:
    mov rbp, rsp
    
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

    xor rax, rax
    ret
