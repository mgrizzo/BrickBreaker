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

global BallLaunched
global BallVelocityX
global BallVelocityY

BallX:         dd 440
BallY:         dd 440
BallSize:      dd 20

BallLaunched:  db 0

BallVelocityX: dd 4
BallVelocityY: dd -4

; ------------------------------------------------------------
; INPUTS
; ------------------------------------------------------------
extern KeyA
extern KeyD
extern KeyLeft
extern KeyRight
extern KeySpace

global GameUpdate

section .text


GameUpdate:

    ; ========================================
    ; PADDLE MOVEMENT
    ; ========================================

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

    jmp .update_ball


.left_pressed:

    ; If right is also pressed, don't move
    cmp byte [rel KeyD], 1
    je .update_ball

    cmp byte [rel KeyRight], 1
    je .update_ball

    ; Subtract speed
    mov eax, [rel PaddleX]
    sub eax, [rel PaddleSpeed]

    ; Left bound
    cmp eax, 0
    jge .store_left

    xor eax, eax

.store_left:
    mov [rel PaddleX], eax
    jmp .update_ball


.right_pressed:

    ; If left is also pressed, don't move
    cmp byte [rel KeyA], 1
    je .update_ball

    cmp byte [rel KeyLeft], 1
    je .update_ball

    ; Add speed
    mov eax, [rel PaddleX]
    add eax, [rel PaddleSpeed]

    ; Right bound
    mov edx, 900
    sub edx, [rel PaddleWidth]

    cmp eax, edx
    jbe .store_right

    mov eax, edx

.store_right:
    mov [rel PaddleX], eax
    jmp .update_ball


    ; ========================================
    ; BALL MOVEMENT
    ; ========================================

.update_ball:

    ; Is the ball already launched?
    cmp byte [rel BallLaunched], 1
    je .ball_moving

    ; ----------------------------------------
    ; Ball follows the paddle
    ; ----------------------------------------

    ; BallX = PaddleX + (PaddleWidth - BallSize) / 2

    mov eax, [rel PaddleWidth]
    sub eax, [rel BallSize]
    shr eax, 1

    add eax, [rel PaddleX]
    mov [rel BallX], eax

    ; BallY = PaddleY - BallSize

    mov eax, [rel PaddleY]
    sub eax, [rel BallSize]
    mov [rel BallY], eax

    ; ----------------------------------------
    ; Check SPACE
    ; ----------------------------------------

    cmp byte [rel KeySpace], 1
    jne .done

    ; Launch the ball
    mov byte [rel BallLaunched], 1


.ball_moving:

    
    ; ========================================
    ; UPDATE BALL POSITION
    ; ========================================

    ; Horizontal movement
    mov eax, [rel BallX]
    add eax, [rel BallVelocityX]
    mov [rel BallX], eax

    ; Vertical movement
    mov eax, [rel BallY]
    add eax, [rel BallVelocityY]
    mov [rel BallY], eax


    ; ========================================
    ; LEFT WALL
    ; ========================================

    cmp dword [rel BallX], 0
    jg .check_right_wall

    mov dword [rel BallX], 0

    mov eax, [rel BallVelocityX]
    neg eax
    mov [rel BallVelocityX], eax


.check_right_wall:

    ; ========================================
    ; RIGHT WALL
    ; ========================================

    mov eax, [rel BallX]
    add eax, [rel BallSize]

    cmp eax, 900
    jl .check_top_wall

    ; Correct position
    mov eax, 900
    sub eax, [rel BallSize]
    mov [rel BallX], eax

    ; Reverse horizontal velocity
    mov eax, [rel BallVelocityX]
    neg eax
    mov [rel BallVelocityX], eax


.check_top_wall:

    ; ========================================
    ; TOP WALL
    ; ========================================

    cmp dword [rel BallY], 0
    jg .check_bottom_wall

    mov dword [rel BallY], 0

    mov eax, [rel BallVelocityY]
    neg eax
    mov [rel BallVelocityY], eax


; ========================================
; BOTTOM WALL - GAME OVER
; ========================================

.check_bottom_wall:

    mov eax, [rel BallY]
    add eax, [rel BallSize]

    cmp eax, 600
    jl .done

    ; Ball lost
    mov byte [rel BallLaunched], 0

    ; Reset position above paddle
    mov eax, [rel PaddleWidth]
    sub eax, [rel BallSize]
    shr eax, 1
    add eax, [rel PaddleX]

    mov [rel BallX], eax

    mov eax, [rel PaddleY]
    sub eax, [rel BallSize]

    mov [rel BallY], eax

.done:
    ret