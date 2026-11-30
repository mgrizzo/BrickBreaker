default rel

global Render

extern __imp_CreateSolidBrush
extern __imp_FillRect
extern __imp_DeleteObject

section .text

; ------------------------------------------------------------
; Render(HDC hdc)
; RCX = HDC
; ------------------------------------------------------------

Render:
    sub rsp, 38h

    ; Save HDC
    mov [rsp + 20h], rcx

    ; CreateSolidBrush(RGB(40, 120, 220))
    mov ecx, 0D87828h
    call [rel __imp_CreateSolidBrush]

    ; Save brush handle
    mov [rsp + 28h], rax

    ; FillRect(hdc, &rect, brush)
    mov rcx, [rsp + 20h]
    lea rdx, [rel Rect]
    mov r8, [rsp + 28h]
    call [rel __imp_FillRect]

    ; DeleteObject(brush)
    mov rcx, [rsp + 28h]
    call [rel __imp_DeleteObject]

    add rsp, 38h
    ret

section .data

; RECT structure:
; left, top, right, bottom

Rect:
    dd 350
    dd 200
    dd 550
    dd 400