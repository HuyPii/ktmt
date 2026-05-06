.MODEL SMALL
.STACK 100h

.DATA
    msg1    DB 'Nhap so thu nhat: $'
    msg2    DB 13, 10, 'Nhap so thu hai: $'
    msg3    DB 13, 10, 'Tong hai so la: $'
    num1    DW ?    ; Bien luu so thu nhat
    num2    DW ?    ; Bien luu so thu hai

.CODE
MAIN PROC
    ; 1. Khoi tao Data Segment
    MOV AX, @DATA
    MOV DS, AX

    ; 2. In thong bao va nhap so thu nhat
    LEA DX, msg1
    MOV AH, 09h
    INT 21h
    CALL INPUT_NUM      ; Goi chuong trinh con nhap so. Ket qua tra ve trong BX
    MOV num1, BX        ; Luu BX vao num1

    ; 3. In thong bao va nhap so thu hai
    LEA DX, msg2
    MOV AH, 09h
    INT 21h
    CALL INPUT_NUM      ; Ket qua tra ve trong BX
    MOV num2, BX        ; Luu BX vao num2

    ; 4. In thong bao ket qua
    LEA DX, msg3
    MOV AH, 09h
    INT 21h

    ; 5. Tinh tong 2 so
    MOV AX, num1
    ADD AX, num2        ; AX = num1 + num2

    ; 6. Goi chuong trinh con de in gia tri trong AX ra man hinh
    CALL PRINT_NUM

    ; 7. Ket thuc chuong trinh
    MOV AH, 4Ch
    INT 21h
MAIN ENDP

; ---------------------------------------------------------
; CHUONG TRINH CON: INPUT_NUM
; Chuc nang: Nhan nhieu ky tu tu ban phim va ghep thanh 1 so.
; Ket qua: So duoc tinh toan va luu vao thanh ghi BX.
; ---------------------------------------------------------
INPUT_NUM PROC
    PUSH AX             ; Cat cac thanh ghi vao Stack de khong lam hong du lieu
    PUSH CX
    PUSH DX

    XOR BX, BX          ; BX = 0. Dung BX de luu ket qua cong don

READ_CHAR:
    MOV AH, 01h         ; Nhap 1 ky tu
    INT 21h

    CMP AL, 13          ; Kiem tra xem nguoi dung co nhan Enter (ma ASCII 13) khong?
    JE  DONE_INPUT      ; Neu nhan Enter thi ket thuc nhap
    
    SUB AL, 30h         ; Chuyen tu ma ASCII sang gia tri so (0-9)
    MOV AH, 0           ; Xoa AH de AX chi chua chu so vua nhap
    PUSH AX             ; Cat chu so vua nhap vao stack
    
    ; Thuc hien: BX = BX * 10
    MOV AX, BX          
    MOV CX, 10
    MUL CX              ; AX = AX * 10
    MOV BX, AX          ; Chuyen ket qua tro lai BX
    
    ; Thuc hien: BX = BX + chu_so_vua_nhap
    POP AX              ; Lay chu so vua nhap ra tu stack
    ADD BX, AX          ; Cong chu so do vao BX

    JMP READ_CHAR       ; Lap lai viec doc ky tu tiep theo

DONE_INPUT:
    POP DX              ; Khoi phuc cac thanh ghi
    POP CX
    POP AX
    RET                 ; Tro ve chuong trinh chinh
INPUT_NUM ENDP

; ---------------------------------------------------------
; CHUONG TRINH CON: PRINT_NUM
; Chuc nang: Tach cac chu so cua thanh ghi AX va in ra man hinh.
; ---------------------------------------------------------
PRINT_NUM PROC
    PUSH AX             ; Cat cac thanh ghi vao Stack
    PUSH BX
    PUSH CX
    PUSH DX

    MOV CX, 0           ; CX lam bien dem so luong chu so
    MOV BX, 10          ; He so chia la 10

DIV_LOOP:
    MOV DX, 0           ; Xoa DX truoc khi chia 16-bit
    DIV BX              ; Chia AX cho 10. Thuong luu o AX, So du luu o DX
    PUSH DX             ; Cat so du (chu so cuoi) vao Stack
    INC CX              ; Tang bien dem
    
    CMP AX, 0           ; Kiem tra thuong da bang 0 chua?
    JE  PRINT_LOOP      ; Neu roi thi chuyen sang in
    JMP DIV_LOOP        ; Chua thi quay lai chia tiep

PRINT_LOOP:
    POP DX              ; Lay lan luot tung chu so ra
    ADD DL, 30h         ; Chuyen thanh ma ASCII
    MOV AH, 02h         ; In 1 ky tu
    INT 21h
    LOOP PRINT_LOOP     ; Lap lai den khi CX = 0

    POP DX              ; Khoi phuc cac thanh ghi
    POP CX
    POP BX
    POP AX
    RET                 ; Tro ve chuong trinh chinh
PRINT_NUM ENDP

END MAIN