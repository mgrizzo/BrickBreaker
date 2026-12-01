default rel

global Render

extern __imp_CreateSolidBrush
extern __imp_FillRect
extern __imp_DeleteObject
extern __imp_Ellipse

extern PaddleX
extern PaddleY
extern PaddleWidth
extern PaddleHeight

extern BallX
extern BallY
extern BallSize

extern Bricks

section .text

; ------------------------------------------------------------
; Render(HDC hdc)
; ------------------------------------------------------------

Render:
    push r12
    push r13
    sub rsp, 48h

    ; Save HDC
    mov [rsp + 20h], rcx

    ; --------------------------------------------------------
    ; Background
    ; --------------------------------------------------------

    xor ecx, ecx
    call [rel __imp_CreateSolidBrush]

    mov [rsp + 28h], rax

    mov rcx, [rsp + 20h]
    lea rdx, [rel BackgroundRect]
    mov r8, [rsp + 28h]
    call [rel __imp_FillRect]

    mov rcx, [rsp + 28h]
    call [rel __imp_DeleteObject]

    ; --------------------------------------------------------
    ; White brush
    ; --------------------------------------------------------

    mov ecx, 0FFFFFFh
    call [rel __imp_CreateSolidBrush]

    mov [rsp + 28h], rax

    ; --------------------------------------------------------
    ; Draw bricks
    ; --------------------------------------------------------

    xor r12d, r12d

.row_loop:

    cmp r12d, 4
    jge .done_bricks

    xor r13d, r13d

.column_loop:

    cmp r13d, 8
    jge .next_row

    ; Calculate brick index: row * 8 + column
    mov eax, r12d
    imul eax, 8
    add eax, r13d

    ; Check if brick is alive
    lea rdx, [rel Bricks]

    cmp byte [rdx + rax], 0
    je .next_brick

    ; left = 50 + column * 100
    mov eax, r13d
    imul eax, 100
    add eax, 50
    mov [rsp + 30h], eax

    ; top = 50 + row * 30
    mov eax, r12d
    imul eax, 30
    add eax, 50
    mov [rsp + 34h], eax

    ; right = left + 90
    add eax, 0 ; no-op
    mov eax, [rsp + 30h]
    add eax, 90
    mov [rsp + 38h], eax

    ; bottom = top + 20
    mov eax, [rsp + 34h]
    add eax, 20
    mov [rsp + 3Ch], eax

    ; FillRect(hdc, &brick, brush)
    mov rcx, [rsp + 20h]
    lea rdx, [rsp + 30h]
    mov r8, [rsp + 28h]
    call [rel __imp_FillRect]


.next_brick:

    inc r13d
    jmp .column_loop


.next_row:
    inc r12d
    jmp .row_loop


.done_bricks:

    ; --------------------------------------------------------
    ; Draw paddle
    ; --------------------------------------------------------

    ; left = PaddleX
    mov eax, [rel PaddleX]
    mov [rsp + 30h], eax

    ; top = PaddleY
    mov eax, [rel PaddleY]
    mov [rsp + 34h], eax

    ; right = PaddleX + PaddleWidth
    mov eax, [rel PaddleX]
    add eax, [rel PaddleWidth]
    mov [rsp + 38h], eax

    ; bottom = PaddleY + PaddleHeight
    mov eax, [rel PaddleY]
    add eax, [rel PaddleHeight]
    mov [rsp + 3Ch], eax

    mov rcx, [rsp + 20h]
    lea rdx, [rsp + 30h]
    mov r8, [rsp + 28h]
    call [rel __imp_FillRect]

    ; --------------------------------------------------------
    ; Draw ball
    ; --------------------------------------------------------

    ; left = BallX
    mov edx, [rel BallX]

    ; top = BallY
    mov r8d, [rel BallY]

    ; right = BallX + BallSize
    mov eax, [rel BallX]
    add eax, [rel BallSize]
    mov r9d, eax

    ; bottom = BallY + BallSize
    mov eax, [rel BallY]
    add eax, [rel BallSize]

    sub rsp, 28h
    mov [rsp + 20h], eax

    mov rcx, [rsp + 48h]

    call [rel __imp_Ellipse]

    add rsp, 28h

    ; --------------------------------------------------------
    ; Cleanup
    ; --------------------------------------------------------

    mov rcx, [rsp + 28h]
    call [rel __imp_DeleteObject]

    add rsp, 48h
    pop r13
    pop r12
    ret

section .data

BackgroundRect:
    dd 0, 0, 900, 600