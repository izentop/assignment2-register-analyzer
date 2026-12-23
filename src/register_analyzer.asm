section .data
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234

section .bss
    rax_final       resq 1              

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

    xor rax, rax  
    ret
