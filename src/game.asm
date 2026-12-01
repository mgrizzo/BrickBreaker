default rel

section .data

extern __imp_PostQuitMessage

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
; BRICKS
; ------------------------------------------------------------

global Bricks
global BricksRemaining

Bricks:          times 32 db 1
BricksRemaining: dd 32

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
    jg .check_bricks

    mov dword [rel BallY], 0

    mov eax, [rel BallVelocityY]
    neg eax
    mov [rel BallVelocityY], eax

    ; ========================================
    ; BRICK COLLISION
    ; ========================================

.check_bricks:

    xor r8d, r8d                ; Brick index = 0

.brick_loop:

    cmp r8d, 32
    jge .check_paddle

    ; Check if brick is alive

    lea rdx, [rel Bricks]

    cmp byte [rdx + r8], 0
    je .next_brick


    ; Calculate row and column
    ; index / 8 = row
    ; remainder = column

    mov eax, r8d
    xor edx, edx
    mov ecx, 8
    div ecx

    ; Calculate brick top
    ; top = 50 + row * 30

    imul eax, 30
    add eax, 50
    mov r9d, eax

    ; Calculate brick left
    ; left = 50 + column * 100

    imul edx, 100
    add edx, 50
    mov r10d, edx


    ; ----------------------------------------
    ; CHECK HORIZONTAL OVERLAP
    ; ----------------------------------------

    ; Ball right > brick left

    mov eax, [rel BallX]
    add eax, [rel BallSize]

    cmp eax, r10d
    jbe .next_brick

    ; Ball left < brick right

    mov ecx, r10d
    add ecx, 90

    mov eax, [rel BallX]

    cmp eax, ecx
    jae .next_brick


    ; ----------------------------------------
    ; CHECK VERTICAL OVERLAP
    ; ----------------------------------------

    ; Ball bottom > brick top

    mov eax, [rel BallY]
    add eax, [rel BallSize]

    cmp eax, r9d
    jbe .next_brick

    ; Ball top < brick bottom

    mov ecx, r9d
    add ecx, 20

    mov eax, [rel BallY]

    cmp eax, ecx
    jae .next_brick


    ; ----------------------------------------
    ; COLLISION DETECTED
    ; ----------------------------------------

    ; Destroy brick

    lea rdx, [rel Bricks]
    mov byte [rdx + r8], 0

    ; Decrease remaining bricks

    dec dword [rel BricksRemaining]


    ; ----------------------------------------
    ; COLLISION RESPONSE
    ; ----------------------------------------

    ; Ball moving downward?

    cmp dword [rel BallVelocityY], 0
    jg .hit_from_above

    ; Ball hit brick from below

    mov eax, r9d
    add eax, 20
    mov [rel BallY], eax

    jmp .reverse_ball


.hit_from_above:

    ; Place ball above brick

    mov eax, r9d
    sub eax, [rel BallSize]
    mov [rel BallY], eax


.reverse_ball:

    ; Reverse vertical velocity

    neg dword [rel BallVelocityY]

    ; Only one brick per update

    jmp .check_paddle


.next_brick:

    inc r8d
    jmp .brick_loop


; ========================================
; BOTTOM WALL - GAME OVER
; ========================================
.check_bottom_wall:

    mov eax, [rel BallY]
    add eax, [rel BallSize]

    cmp eax, 600
    jl .done

    ; Game Over: terminate the message loop
    sub rsp, 28h

    xor ecx, ecx
    call [rel __imp_PostQuitMessage]

    add rsp, 28h
    ret


; ========================================
; PADDLE COLLISION
; ========================================

.check_paddle:

    ; Ball must be moving downward
    cmp dword [rel BallVelocityY], 0
    jle .check_bottom_wall

    ; Check vertical overlap

    ; Ball bottom
    mov eax, [rel BallY]
    add eax, [rel BallSize]

    cmp eax, [rel PaddleY]
    jbe .check_bottom_wall

    ; Paddle bottom
    mov eax, [rel PaddleY]
    add eax, [rel PaddleHeight]

    cmp [rel BallY], eax
    jae .check_bottom_wall


    ; Check horizontal overlap

    ; Ball right
    mov eax, [rel BallX]
    add eax, [rel BallSize]

    cmp eax, [rel PaddleX]
    jbe .check_bottom_wall

    ; Paddle right
    mov eax, [rel PaddleX]
    add eax, [rel PaddleWidth]

    cmp [rel BallX], eax
    jae .check_bottom_wall
    
    ; ========================================
    ; COLLISION RESPONSE
    ; ========================================

    ; Place ball above paddle
    mov eax, [rel PaddleY]
    sub eax, [rel BallSize]
    mov [rel BallY], eax


    ; Calculate ball center X
    mov eax, [rel BallX]
    mov edx, [rel BallSize]
    shr edx, 1
    add eax, edx


    ; Calculate paddle center X
    mov edx, [rel PaddleX]
    mov ecx, [rel PaddleWidth]
    shr ecx, 1
    add edx, ecx


    ; Calculate impact offset
    sub eax, edx

    ; Scale horizontal velocity
    imul eax, 6

    ; Divide by half paddle width
    cdq
    mov ecx, [rel PaddleWidth]
    shr ecx, 1
    idiv ecx


    ; Clamp horizontal velocity to [-6, +6]
    cmp eax, 6
    jle .check_min_velocity

    mov eax, 6

    .check_min_velocity:

    cmp eax, -6
    jge .store_velocity

    mov eax, -6


    .store_velocity:

    ; Store horizontal velocity
    mov [rel BallVelocityX], eax

    ; Always bounce upward
    mov dword [rel BallVelocityY], -4

    jmp .check_bottom_wall

.done:
    ret