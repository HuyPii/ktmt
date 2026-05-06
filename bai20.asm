                    .MODEL SMALL
.STACK 100h

.DATA
    msg1    DB 'Nhap xau A (dai nhat): $'
    msg2    DB 13, 10, 'Nhap xau B (chuoi con): $'
    msg3    DB 13, 10, 'So lan xau B xuat hien trong xau A la: $'
    
    ; Cau truc Buffer de nhap xau A su dung ham 0Ah
    bufA    DB 100              ; Byte 0: Kich thuoc toi da cua xau (100 ky tu)
    lenA    DB ?                ; Byte 1: Chieu dai thuc te nhap vao (DOS tu dong dien)
    strA    DB 100 DUP('$')     ; Byte 2...: Noi dung xau A
    
    ; Cau truc Buffer de nhap xau B su dung ham 0Ah
    bufB    DB 100              ; Byte 0: Kich thuoc toi da
    lenB    DB ?                ; Byte 1: Chieu dai thuc te
    strB    DB 100 DUP('$')     ; Byte 2...: Noi dung xau B
    
    count   DW 0                ; Bien dem so lan xuat hien

.CODE
MAIN PROC
    ; 1. Khoi tao Data Segment
    MOV AX, @DATA
    MOV DS, AX

    ; 2. Nhap xau A tu ban phim
    LEA DX, msg1
    MOV AH, 09h
    INT 21h
    
    LEA DX, bufA        ; Load dia chi buffer xau A
    MOV AH, 0Ah         ; Ham 0Ah cua ngat 21h de nhap ca 1 chuoi
    INT 21h

    ; 3. Nhap xau B tu ban phim
    LEA DX, msg2
    MOV AH, 09h
    INT 21h
    
    LEA DX, bufB        ; Load dia chi buffer xau B
    MOV AH, 0Ah
    INT 21h

    ; 4. Chuan bi cac gia tri do dai cho thuat toan
    XOR CX, CX
    MOV CL, lenA        ; CX = Do dai xau A (n)
    XOR BX, BX
    MOV BL, lenB        ; BX = Do dai xau B (m)
    
    ; Kiem tra tinh hop le: Neu B rong, hoac chieu dai A < B thi so lan = 0
    CMP BX, 0
    JE  PRINT_RESULT    ; Neu m = 0, in ra 0 luon
    CMP CX, BX
    JL  PRINT_RESULT    ; Neu n < m, in ra 0 luon

    ; Tinh so vong lap toi da cho xau A: (n - m + 1)
    SUB CX, BX          ; CX = n - m
    INC CX              ; CX = n - m + 1 (So vi tri bat dau co the co)

    LEA SI, strA        ; Con tro SI dung de duyet xau A
    MOV count, 0        ; Khoi tao bien dem = 0

    ; 5. THUAT TOAN DUYET CHUOI (2 vong lap)
OUTER_LOOP:
    PUSH CX             ; Luu lai bien dem vong lap ngoai (vi tri cua A)
    PUSH SI             ; Luu lai vi tri bat dau cua A o lan kiem tra nay
    
    LEA DI, strB        ; Moi lan thu khop, con tro DI luon ve dau xau B
    MOV CX, BX          ; CX = m (chieu dai xau B) cho vong lap trong
    
INNER_LOOP:
    MOV AL, [SI]        ; Lay 1 ky tu cua A tai vi tri SI
    MOV DL, [DI]        ; Lay 1 ky tu cua B tai vi tri DI
    CMP AL, DL          ; So sanh 2 ky tu
    JNE MATCH_FAIL      ; Neu khac nhau thi thoat vong lap trong, thu vi tri khac
    
    INC SI              ; Neu giong nhau, tiep tuc tang con tro cua A
    INC DI              ; Tang con tro cua B
    LOOP INNER_LOOP     ; Tiep tuc lap cho den khi het chieu dai xau B (CX = 0)
    
    ; Neu thoat duoc khoi INNER_LOOP ma khong bi nhay den MATCH_FAIL -> Khop hoan toan
    INC count           ; Tang bien dem so lan xuat hien them 1
    
MATCH_FAIL:
    POP SI              ; Lay lai vi tri bat dau cua xau A luc nay
    INC SI              ; Dich di 1 ky tu de chuan bi kiem tra chuoi tiep theo
    POP CX              ; Lay lai bien dem vong lap ngoai
    LOOP OUTER_LOOP     ; Lap lai den khi chay het xau A

    ; 6. In ket qua
PRINT_RESULT:
    LEA DX, msg3
    MOV AH, 09h
    INT 21h

    MOV AX, count       ; Chuyen so lan dem duoc vao AX
    CALL PRINT_NUM      ; Goi chuong trinh con de in gia tri tu AX ra man hinh

    ; Ket thuc chuong trinh
    MOV AH, 4Ch
    INT 21h
MAIN ENDP

; ---------------------------------------------------------
; CHUONG TRINH CON: PRINT_NUM (In mot so luu trong thanh ghi AX ra man hinh)
; ---------------------------------------------------------
PRINT_NUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV CX, 0           ; Bien dem so luong chu so
    MOV BX, 10          ; Chia cho 10 de tach chu so

DIV_LOOP:
    MOV DX, 0
    DIV BX
    PUSH DX             ; Day so du (chu so hang don vi) vao Stack
    INC CX
    CMP AX, 0
    JE  PRINT_LOOP
    JMP DIV_LOOP

PRINT_LOOP:
    POP DX              ; Lay nguoc tu Stack ra de in
    ADD DL, 30h         ; Cong voi 30h de ra ma ASCII
    MOV AH, 02h
    INT 21h
    LOOP PRINT_LOOP

    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NUM ENDP

END MAIN