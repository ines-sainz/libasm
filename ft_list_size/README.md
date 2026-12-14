# ft_list_size

Implementación de la `ft_list_size` en lenguaje Ensamblador (x86-64, sintaxis Intel) para la librería `libasm`. Recorre una lista enlazada desde el primer nodo hasta el final, cuenta cuántos elementos contiene, y devuelve el contador.

## Traducción de C a Ensamblador

La siguiente tabla muestra la correspondencia conceptual entre la iteración de la lista en C y los accesos a memoria en Ensamblador:

| Concepto en C | Equivalente en Ensamblador (x86-64) | Explicación |
| --- | --- | --- |
| `t_list *lst` | `rdi` | Primer argumento (puntero al nodo actual). |
| `int i = 0;` | `xor rax, rax` | Inicialización del contador a 0 directamente en el registro de retorno. |
| `lst == NULL` | `test rdi, rdi` | Comprueba si el puntero actual apunta a nulo (0). |
| `if (!lst) break;` | `je return` | Si el puntero es nulo, sale del bucle iterativo. |
| `lst = lst->next;` | `mov rdi, [rdi + 8]` | Desplaza el puntero 8 bytes (tamaño de `data`) para leer el campo `next` y sobreescribe `rdi` con la dirección del siguiente nodo. |
| `i++;` | `inc rax` | Incrementa el contador de nodos iterados. |
| `return i;` | `ret` | El valor ya está en `rax`, simplemente retorna. |

---

## Conceptos Clave y Aprendizajes

### 1. Reutilización destructiva de Registros (`rdi`)

En funciones en las que necesitas conservar el puntero original, usas registros adicionales o guardabas en la pila. En `ft_list_size` como solo hay que devolver el tamaño no importa dónde acabe el puntero local `lst`. Se **sobreescribe directamente `rdi**` en cada iteración (`mov rdi, [rdi + 8]`). Esto es  eficiente porque evita el uso de registros intermediarios.

### 2. Uso directo del registro de retorno (`rax`)

Al inicializar `rax` a 0 al principio, el contador de la variable está en la variable de retorno. Esto evita instrucciones de transferencia al salir.

### 3. El desplazamiento en estructuras (`[rdi + 8]`)

Un puntero de 64 bits ocupa 8 bytes. Al saltar los primeros 8 bytes que son `data`, lees los siguientes 8 bytes `next` que es la dirección de memoria del próximo nodo.

---

## Código

```assembly
.intel_syntax noprefix
.global ft_list_size

ft_list_size:
    xor rax, rax            # Inicializa el contador a 0 (es el registro de retorno)

.loop:
    test rdi, rdi           # Comprueba si lst es NULL
    je .return              # Si es NULL (0), sale del bucle

    mov rdi, [rdi + 8]      # lst = lst->next (avanza al siguiente nodo)
    inc rax                 # Incrementa el contador
    
    jmp .loop               # Repite el bucle

.return:
    ret                     # Retorna el tamaño en rax

```

**Cambio `cmp rdi, 0` por `test rdi, rdi`:**
`test rdi` es una convención clásica de optimización de ensamblador.
`cmp rdi, 0` realiza una resta aritmética (`rdi - 0`), `test rdi, rdi` realiza una operación lógica AND a nivel de bits (`rdi & rdi`). Ambas configuran el *Zero Flag* (ZF) si el registro es nulo, pero `test` codifica en menos bytes de instrucción, no necesita alojar el número literal `0` en la memoria del programa, y los procesadores modernos lo ejecutan ligeramente más rápido.