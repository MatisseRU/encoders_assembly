# by default (when the key (dl) or offset (cl for bitshifters) is equal to zero)
# the functions will copy the input and place it in the output.
# No need for STRCPY or any of such. Simply use one of the presented functions and pass 0 as the key.

.intel_syntax noprefix

.section .data
newline_char: .ascii "\n"
newline_len = . - newline_char

.section .bss


.section .text
.global encode_xor_func
.global encode_caesar_offset_func
.global encode_bit_shift_right_offset_func
.global encode_bit_shift_left_offset_func
# rax is the char *input_buff,
# rbx is the char *output_buff,
# ecx is the dword buffer_len (same in/out len),
# dl is the byte key_xor
encode_xor_func:
    push rbp
    mov rbp, rsp

    # char *input_buff pointer (rax)
    # located at rbp - 16
    sub rsp, 16
    mov qword ptr [rbp - 16], rax
    # char *output_buff pointer (rbx)
    # located at rbp - 32
    sub rsp, 16
    mov qword ptr [rbp - 32], rbx
    # dword buffer_len (ecx)
    # located at rbp - 48
    sub rsp, 16
    mov dword ptr [rbp - 48], ecx
    # byte key_xor
    # located at rbp - 64 (dl)
    sub rsp, 16
    mov byte ptr [rbp - 64], dl

    # encode loop
    xor r8, r8
    mov r8d, dword ptr [rbp - 48]
    xor r9, r9
.encode_xor_loop:
    cmp r9d, r8d
    je ._exit_encode_xor_func

    mov r10, qword ptr [rbp - 16]
    mov r11, qword ptr [rbp - 32]
    mov al, byte ptr [r10 + r9]
    xor al, dl
    mov byte ptr [r11 + r9], al

    inc r9d
    jmp .encode_xor_loop

._exit_encode_xor_func:
    mov rsp, rbp
    pop rbp
    ret

# rax is the input_buffer,
# rbx is the output_buffer,
# ecx is the buffer_len,
# dl is the byte offset
encode_caesar_offset_func:
    push rbp
    mov rbp, rsp

    # char *input_buffer pointer (rax)
    # located at rbp - 16
    sub rsp, 16
    mov qword ptr [rbp - 16], rax
    # char *output_buffer pointer (rbx)
    # located at rbp - 32
    sub rsp, 16
    mov qword ptr [rbp - 32], rbx
    # dword buffer_len (ecx)
    # located at rbp - 48
    sub rsp, 16
    mov dword [rbp - 48], ecx
    # byte offset (dl)
    # located at rbp - 64
    sub rsp, 16
    mov byte ptr [rbp - 64], dl

    # converting loop
    xor r8, r8
    xor r10, r10
    xor r11, r11
    mov r11d, ecx
.encode_caesar_offset_loop:
    cmp r10, r11
    je ._exit_encode_caesar_offset_func
    mov r8b, byte ptr [rax + r10]
    add r8b, dl
    mov byte ptr [rbx + r10], r8b
    inc r10
    jmp .encode_caesar_offset_loop
._exit_encode_caesar_offset_func:
    mov rsp, rbp
    pop rbp
    ret

# rax is the input_buffer,
# rbx is the output_buffer,
# edx is the buffer_len,
# cl is the byte offset
encode_bit_shift_right_offset_func:
    push rbp
    mov rbp, rsp

    # save the char *input_buffer pointer (rax)
    # located at rbp - 16
    sub rsp, 16
    mov qword ptr [rbp - 16], rax
    # save the char *output_buffer pointer (rbx)
    # located at rbp - 32
    sub rsp, 16
    mov qword ptr [rbp - 32], rbx
    # save the dword buffer_len (edx)
    # located at rbp - 48
    sub rsp, 16
    mov dword ptr [rbp - 48], edx
    # save the byte offset (cl)
    # located at rbp - 64
    sub rsp, 16
    mov byte ptr [rbp - 64], cl

    # converting loop
    xor r8, r8
    xor r10, r10
    xor r11, r11
    mov r11d, edx
.encode_bit_shift_right_offset_loop:
    cmp r10, r11
    je ._exit_encode_bit_shift_right_offset_func
    mov r8b, byte ptr [rax + r10]
    shr r8b, cl
    mov byte ptr [rbx + r10], r8b
    inc r10
    jmp .encode_bit_shift_right_offset_loop

._exit_encode_bit_shift_right_offset_func:
    mov rsp, rbp
    pop rbp
    ret

# rax is the input_buffer,
# rbx is the output_buffer,
# edx is the buffer_len,
# cl is the byte offset
encode_bit_shift_left_offset_func:
    push rbp
    mov rbp, rsp

    # save the char *input_buffer pointer (rax)
    # located at rbp - 16
    sub rsp, 16
    mov qword ptr [rbp - 16], rax
    # save the char *output_buffer pointer (rbx)
    # located at rbp - 32
    sub rsp, 16
    mov qword ptr [rbp - 32], rbx
    # save the dword buffer_len (edx)
    # located at rbp - 48
    sub rsp, 16
    mov dword ptr [rbp - 48], edx
    # save the byte offset (cl)
    # located at rbp - 64
    sub rsp, 16
    mov byte ptr [rbp - 64], cl

    # converting loop
    xor r8, r8
    xor r10, r10
    xor r11, r11
    mov r11d, edx
.encode_bit_shift_left_offset_loop:
    cmp r10, r11
    je ._exit_encode_bit_shift_left_offset_func
    mov r8b, byte ptr [rax + r10]
    shl r8b, cl
    mov byte ptr [rbx + r10], r8b
    inc r10
    jmp .encode_bit_shift_left_offset_loop

._exit_encode_bit_shift_left_offset_func:
    mov rsp, rbp
    pop rbp
    ret
