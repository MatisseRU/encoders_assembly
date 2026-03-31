.intel_syntax noprefix
.global _start

.section .data
newline_char: .ascii "\n"
newline_len = . - newline_char

welcome_string: .ascii "Enter a text to encode (16000 chars max) :"
welcome_len = . - welcome_string

escape_str: .ascii "STOP\n"
escape_len = .- escape_str

key_xor: .byte 0x00
key_caesar: .byte 0x20
key_bitshift_right: .byte 0x02
key_bitshift_left: .byte 0x00

input_buff_len: .quad 16000

.section .bss
# input buffer of char buff[16000]
input_buff: .skip 16000
# encoded output buffer of char buff[16000]
output_buff: .skip 16000

.section .text

_start:
    push rbp
    mov rbp, rsp

    # input strlen counter qword 16 bytes alligned
    # counter at rbp - 16
    sub rsp, 16
    mov qword ptr [rbp - 16], 0

    # print string
    mov rax, 1
    mov rdi, 1
    lea rsi, welcome_string
    mov rdx, welcome_len
    syscall
    # newline
    mov rax, 1
    mov rdi, 1
    lea rsi, newline_char
    mov rdx, newline_len
    syscall

    # get user input loop until HALT is entered
.start_reading_loop:
    mov rax, 0
    mov rdi, 0
    lea rsi, input_buff
    mov r15, qword ptr [rbp - 16]
    add rsi, r15
    mov rdx, input_buff_len
    sub rdx, qword ptr [rbp - 16]
    syscall
    mov r10, qword ptr [rbp - 16]
    add r10, rax
    mov qword ptr [rbp - 16], r10
    # test if HALT was written
    mov r12, escape_len
.find_break_loop:
    cmp r12, 0
    je .break_reading_loop
    xor r8, r8
    xor r9, r9
    mov r13, r10
    sub r13, r12
    # dec r13
    mov r8b, byte ptr [input_buff + r13]
    mov r13, escape_len
    sub r13, r12
    mov r9b, byte ptr [escape_str + r13]
    cmp r8b, r9b
    jne .break_find_break_loop
    dec r12
    jmp .find_break_loop
.break_find_break_loop:
    jmp .start_reading_loop
.break_reading_loop:
    # apply xor encoding
    lea rax, input_buff
    lea rbx, output_buff
    xor rcx, rcx
    mov ecx, r10d
    xor rdx, rdx
    mov dl, key_xor
    call encode_xor_func

    # apply right bit shifting (divide by 2**n)
    lea rax, output_buff
    lea rbx, output_buff
    mov edx, dword ptr [rbp - 16]
    mov cl, key_bitshift_right
    call encode_bit_shift_right_offset_func

    # apply left bit shifting (multiply by 2**n)
    lea rax, output_buff
    lea rbx, output_buff
    mov edx, dword ptr [rbp - 16]
    mov cl, key_bitshift_left
    call encode_bit_shift_left_offset_func    

    # apply caesar offseting
    lea rax, output_buff
    lea rbx, output_buff
    mov ecx, dword ptr [rbp - 16]
    mov dl, key_caesar
    call encode_caesar_offset_func


    # print result
    mov rax, 1
    mov rdi, 1
    lea rsi, output_buff
    mov rdx, qword ptr [rbp - 16]
    syscall
    # newline
    mov rax, 1
    mov rdi, 1
    lea rsi, newline_char
    mov rdx, newline_len
    syscall

._exit:
    mov rsp, rbp
    pop rbp
    mov rax, 60
    xor rdi, rdi
    syscall
    ret
