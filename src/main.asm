default rel

; ===========================================
; Brick Breaker - Windows x86-64
; ===========================================

global WinMain
global WndProc

extern __imp_GetModuleHandleA
extern __imp_RegisterClassExA
extern __imp_CreateWindowExA
extern __imp_ShowWindow
extern __imp_UpdateWindow

extern __imp_GetMessageA
extern __imp_TranslateMessage
extern __imp_DispatchMessageA
extern __imp_DefWindowProcA
extern __imp_PostQuitMessage

; -------------------------------------
; DATA
; -------------------------------------

section .data

    className db "BrickBreakerWindow", 0
    windowTitle db "Brick Breaker", 0

section .bss

    align 8
    wc  resb 80     ; WNDCLASSEXW/ A structure (x64)
    msg resb 48     ; MSG structure (x64)

    hInstance resq 1
    hWnd      resq 1

; -------------------------------------
; CODE
; -------------------------------------
section .text

; =====================================
; WinMain
; =====================================
WinMain:
    ; Reserve shadow space and align stack
    push rdi
    sub rsp, 20h

    ; Get application instance
    xor ecx, ecx
    call [__imp_GetModuleHandleA]

    mov [hInstance], rax

    ; Initialize WNDCLASSEX
    lea rdi, [wc]
    xor eax, eax
    mov ecx, 20
    rep stosd

    mov dword [wc], 80
    mov dword [wc + 4], 3

    lea rax, [WndProc]
    mov [wc + 8], rax

    mov qword [wc + 48], 6

    lea rax, [className]
    mov [wc + 64], rax

    ; Register window class
    lea rcx, [wc]
    call [__imp_RegisterClassExA]

    test eax, eax
    jz .error

    ; Create window
    sub rsp, 60h

    xor ecx, ecx
    lea rdx, [className]
    lea r8, [windowTitle]

    mov r9d, 00CF0000h

    mov qword [rsp + 20h], 80000000h
    mov qword [rsp + 28h], 80000000h
    mov qword [rsp + 30h], 900
    mov qword [rsp + 38h], 600
    mov qword [rsp + 40h], 0
    mov qword [rsp + 48h], 0

    mov rax, [hInstance]
    mov [rsp + 50h], rax

    mov qword [rsp + 58h], 0

    call [__imp_CreateWindowExA]

    add rsp, 60h

    test rax, rax
    jz .error

    mov [hWnd], rax

    ; Show window
    mov rcx, rax
    mov edx, 5
    call [__imp_ShowWindow]

    ; Update window
    mov rcx, [hWnd]
    call [__imp_UpdateWindow]

; ------------------------------------------------------------
; Windows message loop
; ------------------------------------------------------------

.message_loop:

    lea rcx, [msg]
    xor edx, edx
    xor r8d, r8d
    xor r9d, r9d

    call [__imp_GetMessageA]

    test eax, eax
    jle .exit

    lea rcx, [msg]
    call [__imp_TranslateMessage]

    lea rcx, [msg]
    call [__imp_DispatchMessageA]

    jmp .message_loop

.exit:

    xor eax, eax
    add rsp, 20h
    pop rdi
    ret

.error:

    mov eax, 1
    add rsp, 20h
    pop rdi
    ret


; ============================================================
; WndProc - Windows Window Procedure
; ============================================================

WndProc:

    sub rsp, 28h

    ; WM_DESTROY = 2
    cmp edx, 2
    je .destroy

    ; Default Windows event handling
    call [__imp_DefWindowProcA]

    add rsp, 28h
    ret

.destroy:

    xor ecx, ecx
    call [__imp_PostQuitMessage]

    xor eax, eax

    add rsp, 28h
    ret