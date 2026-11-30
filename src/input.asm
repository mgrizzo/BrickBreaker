default rel

global InputKeyDown
global InputKeyUp

global KeyA
global KeyD
global KeyLeft
global KeyRight

global KeySpace

section .bss

KeyA:       resb 1
KeyD:       resb 1
KeyLeft:    resb 1
KeyRight:   resb 1

KeySpace:   resb 1

section .text

; ------------------------------------------------------------
; InputKeyDown(int virtualKey)
; ECX = Virtual Key Code
; ------------------------------------------------------------

InputKeyDown:

    cmp ecx, 41h         ; A
    je .press_a

    cmp ecx, 44h         ; D
    je .press_d

    cmp ecx, 25h         ; VK_LEFT
    je .press_left

    cmp ecx, 27h         ; VK_RIGHT
    je .press_right

    cmp ecx, 20h         ; VK_SPACE
    je .press_space

    ret

.press_a:
    mov byte [rel KeyA], 1
    ret

.press_d:
    mov byte [rel KeyD], 1
    ret

.press_left:
    mov byte [rel KeyLeft], 1
    ret

.press_right:
    mov byte [rel KeyRight], 1
    ret
.press_space:
    mov byte [rel KeySpace], 1
    ret

; ------------------------------------------------------------
; InputKeyUp(int virtualKey)
; ECX = Virtual Key Code
; ------------------------------------------------------------

InputKeyUp:

    cmp ecx, 41h         ; A
    je .release_a

    cmp ecx, 44h         ; D
    je .release_d

    cmp ecx, 25h         ; VK_LEFT
    je .release_left

    cmp ecx, 27h         ; VK_RIGHT
    je .release_right

    cmp ecx, 20h         ; VK_SPACE
    je .release_space

    ret

.release_a:
    mov byte [rel KeyA], 0
    ret

.release_d:
    mov byte [rel KeyD], 0
    ret

.release_left:
    mov byte [rel KeyLeft], 0
    ret

.release_right:
    mov byte [rel KeyRight], 0
    ret
.release_space:
    mov byte [rel KeySpace], 0
    ret