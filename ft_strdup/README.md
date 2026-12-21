# ft_strdup

Implementación de `ft_strdup` en lenguaje Ensamblador (x86-64, sintaxis Intel). Duplica una cadena de caracteres: calcula su longitud, reserva la memoria necesaria con `malloc` (incluyendo el carácter nulo), copia el contenido y devuelve el nuevo puntero. Si `malloc` falla, gestiona el error devolviendo `NULL` y configurando `errno`.

## Código

Se llaman funciones tanto creadas por mi como del sistema. Al poner a cero un registro de 32 bits (`eax`), automáticamente se ponen a cero los 64 bits del registro `rax`. Con `test` comparamos el valor para ver si el resultado es 0. Cuando hacemos `mov dword ptr [rax] 12` estamos moviendo a un int de 4 bytes (`12`) en vez de 8 bytes.

```assembly
.intel_syntax noprefix
.global ft_strdup
.extern ft_strlen
.extern ft_strcpy
.extern malloc
.extern __errno_location

ft_strdup:
    push rbx                # Alinea la pila a 16 bytes y guarda el valor original de rbx
    mov rbx, rdi            # Guardamos el puntero a la cadena original en rbx

    call ft_strlen          # rdi ya tiene el puntero. rax = longitud de la cadena
    inc rax                 # sumamos 1 para el '\0'

    mov rdi, rax            # Pasamos (len + 1) como argumento para malloc
    call malloc             # Llamamos a malloc. En rax se guarda el puntero a la cadena o 0 si falla

    test rax, rax           # Comprobamos si malloc devolvió 0
    je .error               # Si rax es 0, devolvemos error

    mov rdi, rax            # rdi tuene el puntero que devuelve malloc (rdi = dest)
    mov rsi, rbx            # Recuperamos el puntero original que guardamos en rbx (rsi = origen)
    call ft_strcpy          # ft_strcpy devuelve en rax el puntero destino (rdi)

    pop rbx                 # Restauramos el valor original del registro callee-saved
    ret                     # Retornamos la nueva cadena duplicada

.error:
    call __errno_location   # Obtiene la dirección de memoria de errno, la deja en rax
    mov dword ptr [rax], 12 # 12 es ENOMEM. Se usa dword ptr porque errno es un int de 4 bytes

    xor eax, eax            # limpiamos eax, se limpia rax también

    pop rbx                 # Restauramos la pila y el registro original de rbx
    ret                     # Retornamos NULL, 0

```

* **Lógica:** `mov dword ptr [rax], 12` el 12 es ENOMEM que es el error a devolver en caso de que malloc devuelva null. Usar `dword ptr` provoca que en vez de estar moviendo 8 bytes, movamos 4 bytes que es el tamaño de un int.

* **Pros:** optimización de operaciones y gestión de errores cuando malloc falla.

---

## Conceptos Clave

### 1. Registros 'Callee-saved' (`rbx`)

Entre los registros volátiles (`Caller-saved`) están `rdi`, `rsi`, `rax`, `rcx` y `rdx`. Al llamar a `malloc` se puede destruir el valor original. Para evitar esto se guardan los valores en registros no volátiles `Callee-saved` como `rbx`. Al estar modificando el registro `rbx` en la función y ser no volátil, tienes que restaurar el valor original guardándolo y restaurándolo de la pila con `push` y `pop`.

### 2. Alineación de la Pila (Stack Alignment)

Si no lo haces tienes un Segmentation Fault al llamar a `malloc` porque las instrucciones vectoriales (SSE) insternas de la libc crashean. La pila (RSP) tiene que ser múltiplo de 16 bytes antes de ejecutar una instrucción `call`.

### 3. Tamaños de variables de C

Errno en C es un int que ocupan en una arquitectura de 64 bits 4 bytes. Para no mover 8 bytes y sobreescribirlo con memoria basura movemos solo los 4 bytes del int con `dword ptr`.

### 4. Instrucción Test

`test rax, rax` es la forma eficiente de comprobar si un registro es 0. Hace un AND a nivel de bits sin modificar el registro. Ocupa menos espacio de memoria y la CPU lo procesa más rápido que la instrucción `cmp`.
