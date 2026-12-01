default rel

global WndProc

extern __imp_DefWindowProcA
extern __imp_PostQuitMessage
extern __imp_BeginPaint
extern __imp_EndPaint
extern __imp_SetTimer
extern __imp_InvalidateRect

extern GameUpdate
extern Render

extern InputKeyDown
extern InputKeyUp

section .text


WndProc:

    sub rsp, 28h

    ; WM_CREATE = 1
    cmp edx, 1
    je .create

    ; WM_DESTROY = 2
    cmp edx, 2
    je .destroy

    ; WM_PAINT = 0Fh
    cmp edx, 0Fh
    je .paint

    ; WM_KEYDOWN = 100h
    cmp edx, 100h
    je .key_down

    ; WM_KEYUP = 101h
    cmp edx, 101h
    je .key_up

    ; WM_TIMER = 113h
    cmp edx, 113h
    je .timer

    ; Default Windows event handling
    call [rel __imp_DefWindowProcA]

    add rsp, 28h
    ret

.create:

    ; SetTimer(hwnd, 1, 16, NULL)
    mov r8d, 16
    mov r9, 0
    mov edx, 1

    call [rel __imp_SetTimer]

    xor eax, eax
    add rsp, 28h
    ret

.destroy:

    xor ecx, ecx
    call [rel __imp_PostQuitMessage]

    xor eax, eax

    add rsp, 28h
    ret


.paint:

    sub rsp, 70h

    ; Save hwnd
    mov [rsp + 68h], rcx

    ; BeginPaint(hwnd, &ps)
    lea rdx, [rsp + 20h]
    mov rcx, [rsp + 68h]
    call [rel __imp_BeginPaint]

    ; Render(hdc)
    mov rcx, rax
    call Render

    ; EndPaint(hwnd, &ps)
    lea rdx, [rsp + 20h]
    mov rcx, [rsp + 68h]
    call [rel __imp_EndPaint]

    add rsp, 70h
    add rsp, 28h

    xor eax, eax
    ret


.key_down:

    ; InputKeyDown(wParam)
    mov ecx, r8d
    call InputKeyDown

    xor eax, eax
    add rsp, 28h
    ret


.key_up:

    ; InputKeyUp(wParam)
    mov ecx, r8d
    call InputKeyUp

    xor eax, eax
    add rsp, 28h
    ret

.timer:

    ; Save hwnd
    mov [rsp + 20h], rcx

    ; Update game logic
    call GameUpdate

    ; InvalidateRect(hwnd, NULL, FALSE)
    mov rcx, [rsp + 20h]
    xor edx, edx
    xor r8d, r8d

    call [rel __imp_InvalidateRect]

    xor eax, eax
    add rsp, 28h
    ret