# Entrada: rdi contiene el puntero a la cadena de origen (const char*)
# Salida:  rax contiene el puntero a la nueva cadena duplicada (char*) o NULL (0) si falla, guardando ENOMEM (12) en errno

.intel_syntax noprefix
.global ft_strdup
.extern ft_strlen
.extern ft_strcpy
.extern malloc
.extern __errno_location

ft_strdup:
	push rbx
	mov rbx, rdi

	call ft_strlen
	inc rax

	mov rdi, rax
	call malloc

	test rax, rax
	jz error

	mov rdi, rax
	mov rsi, rbx
	call ft_strcpy

	pop rbx
	ret

error:
	mov rdi, 12
	call __errno_location
	mov [rax], rdi # mov dword ptr [rax], edi (12 es un int, mueves solo 4 bytes en vez de 8)
	xor eax, eax # (eax = últimos 32 bits de rax) los pone a 0 y la CPU pone el resto (más rápido y habitual en compiladores)

	pop rbx # el push rbx al entrar deja el rsp alineado a 16 bytes antes de cada call (asumiendo entrada alineada según la ABI System V AMD64).
	ret

.section .note.GNU-stack,"",@progbits
