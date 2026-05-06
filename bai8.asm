                .MODEL SMALL
.STACK 100h

.DATA
    msg1 DB 'Nhap so thap phan (0 - 65535): $'
    msg2 DB 13, 10, 'So Hexa tuong ung la: $'

.CODE
MAIN PROC
    ; 1. Khoi tao Data Segment
    MOV AX, @DATA
    MOV DS, AX

    ; 2. In thong bao nhap
    MOV AH, 09h
    LEA DX, msg1
    INT 21h

    ; 3. Nhap so thap phan tu ban phim va luu vao BX
    XOR BX, BX          ; Khoi tao BX = 0 de luu ket qua
INPUT_LOOP:
    MOV AH, 01h         ; Ham nhap 1 ky tu vao AL
    INT 21h
    
    CMP AL, 13          ; Kiem tra xem co phai phim Enter (ma ASCII la 13) khong?
    JE END_INPUT        ; Neu la Enter thi ket thuc viec nhap
    
    SUB AL, 48          ; Tru 48 (hoac 30h) de chuyen tu ma ASCII sang gia tri so (0-9)
    MOV AH, 0           ; Xoa AH de AX chi chua gia tri cua chu so vua nhap
    PUSH AX             ; Cat AX vao Stack de bao toan gia tri
    
    ; Thuc hien phep tinh: BX = BX * 10
    MOV AX, BX          ; Dua BX vao AX de chuan bi nhan
    MOV CX, 10          ; He so nhan la 10
    MUL CX              ; AX = AX * 10
    MOV BX, AX          ; Luu tro lai ket qua vao BX
    
    ; Thuc hien phep tinh: BX = BX + chu_so_vua_nhap
    POP AX              ; Lay lai chu so vua nhap tu Stack vao AX
    ADD BX, AX          ; Cong vao BX
    
    JMP INPUT_LOOP      ; Tiep tuc vong lap cho den khi nhan Enter

END_INPUT:
    ; 4. In thong bao ket qua
    MOV AH, 09h
    LEA DX, msg2
    INT 21h

    ; 5. In so Hexa tu gia tri luu trong BX
    MOV CX, 4           ; Thanh ghi 16-bit co toi da 4 chu so Hexa, nen lap 4 lan
PRINT_HEX:
    ROL BX, 4           ; Xoay trai BX 4 bit de dua 4 bit cao nhat xuong thap nhat (BL)
    MOV DL, BL          ; Copy noi dung BL vao DL de xu ly in
    AND DL, 0Fh         ; Mask (che) 4 bit cao cua DL, chi giu lai 4 bit thap (gia tri tu 0-15)
    
    CMP DL, 9           ; So sanh chu so Hexa voi 9
    JBE NUM             ; Neu nho hon hoac bang 9 thi nhay den NUM
    ADD DL, 7           ; Neu lon hon 9 (A-F), cong them 7 de xu ly lech ma ASCII
    
NUM:
    ADD DL, 30h         ; Cong them 30h de chuyen thanh ma ASCII (0-9 hoac A-F)
    MOV AH, 02h         ; Ham in 1 ky tu
    INT 21h             ; In ky tu do ra man hinh
    
    LOOP PRINT_HEX      ; Giam CX, neu CX khac 0 thi quay lai PRINT_HEX de in ky tu tiep theo

    ; 6. Ket thuc chuong trinh
    MOV AH, 4Ch
    INT 21h

MAIN ENDP
END MAIN