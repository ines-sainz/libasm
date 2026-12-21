# Entrada: rdi contiene el file descriptor desde el que se va a leer (int)
# Entrada: rsi contiene el buffer donde se guardarán los bytes leídos (void*)
# Entrada: rdx contiene la cantidad máxima de bytes a leer (size_t)
# Salida:  rax contiene el número de bytes leídos o -1 si falla (ssize_t), guardando el código en errno

.intel_syntax noprefix
.global ft_read
.extern __errno_location

ft_read:

	mov rax, 0
	syscall

	cmp rax, 0
	jl .error
	
	ret

.error:
    neg rax
    push rax
    
    call __errno_location
    
    pop rdi
    mov [rax], rdi
    
    mov rax, -1
    ret

.section .note.GNU-stack,"",@progbits
