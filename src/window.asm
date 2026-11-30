default rel

global WndProc

extern __imp_DefWindowProcA
extern __imp_PostQuitMessage
extern __imp_BeginPaint
extern __imp_EndPaint

extern Render

section .text

WndProc:

    sub rsp, 28h

    ; WM_DESTROY = 2
    cmp edx, 2
    je .destroy

    ; WM_PAINT = 0Fh
    cmp edx, 0Fh
    je .paint

    ; Default Windows event handling
    call [rel __imp_DefWindowProcA]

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