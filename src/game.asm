default rel

section .data

; ------------------------------------------------------------
; PADDLE
; ------------------------------------------------------------

global PaddleX
global PaddleY
global PaddleWidth
global PaddleHeight
global PaddleSpeed

PaddleX:       dd 390
PaddleY:       dd 510
PaddleWidth:   dd 120
PaddleHeight:  dd 10
PaddleSpeed:   dd 7


; ------------------------------------------------------------
; BALL
; ------------------------------------------------------------

global BallX
global BallY
global BallSize

BallX:         dd 440
BallY:         dd 440
BallSize:      dd 20

; ------------------------------------------------------------
; INPUTS
; ------------------------------------------------------------
extern KeyA
extern KeyD
extern KeyLeft
extern KeyRight

global GameUpdate

section .text

GameUpdate:

    ; Checks left movement
    cmp byte [rel KeyA], 1
    je .left_pressed

    cmp byte [rel KeyLeft], 1
    je .left_pressed

    ; Checks right movement
    cmp byte [rel KeyD], 1
    je .right_pressed

    cmp byte [rel KeyRight], 1
    je .right_pressed

    ret

.left_pressed:

    ; Even if right is pressed, don't move
    cmp byte [rel KeyD], 1
    je .done

    cmp byte [rel KeyRight], 1
    je .done

    ; Subtracts speed
    mov eax, [rel PaddleX]
    sub eax, [rel PaddleSpeed]

    ; Left bound: X >= 0
    cmp eax, 0
    jge .store_left

    xor eax, eax

.store_left:
    mov [rel PaddleX], eax
    ret

.right_pressed:
    ; Even if left is pressed, don't move
    cmp byte [rel KeyA], 1
    je .done

    cmp byte [rel KeyLeft], 1
    je .done

    ; Adds speed
    mov eax, [rel PaddleX]
    add eax, [rel PaddleSpeed]

    ; Right bound: X <= 9000 - PaddleWidth
    mov edx, 900
    sub edx, [rel PaddleWidth]

    cmp eax, edx
    jbe .store_right

    mov eax, edx

.store_right:
    mov [rel PaddleX], eax
    ret

.done:
    ret