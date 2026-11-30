global WndProc

extern __imp_DefWindowProcA
extern __imp_PostQuitMessage

section .text

WndProc:

    sub rsp, 28h

    ; WM_DESTROY = 2
    cmp edx, 2
    je .destroy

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