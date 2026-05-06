             .MODEL SMALL
.STACK 100h

.DATA
    msg1 DB 'Nhap 1 ky tu viet thuong: $'
    msg2 DB 13, 10, 'Ky tu viet hoa cua no la: $'  ; 13, 10 dung de xuong dong
    char DB ?                                     ; Bien de luu ky tu tam thoi

.CODE
MAIN PROC
    ; 1. Khoi tao Data Segment
    MOV AX, @DATA
    MOV DS, AX

    ; 2. In ra man hinh thong bao nhap ky tu (msg1)
    MOV AH, 09h         ; Ham 09h cua ngat 21h de in chuoi
    LEA DX, msg1        ; Tai dia chi cua chuoi msg1 vao DX
    INT 21h             ; Goi ngat DOS

    ; 3. Nhap mot ky tu tu ban phim
    MOV AH, 01h         ; Ham 01h cua ngat 21h de nhap 1 ky tu (luu vao AL)
    INT 21h
    
    ; 4. Xu ly doi thuong thanh hoa
    ; Kiem tra neu ky tu nho hon 'a' hoac lon hon 'z' (tu chon, o day ta bo qua de tap trung vao phep tinh)
    SUB AL, 32          ; Tru ma ASCII di 32 (hoac SUB AL, 20h) de thanh in hoa
    MOV char, AL        ; Luu ky tu da chuyen doi vao bien char

    ; 5. In thong bao ket qua (msg2)
    MOV AH, 09h
    LEA DX, msg2
    INT 21h

    ; 6. In ky tu in hoa ra man hinh
    MOV AH, 02h         ; Ham 02h cua ngat 21h de in 1 ky tu nam trong DL
    MOV DL, char        ; Chuyen ky tu tu bien char vao DL
    INT 21h

    ; 7. Ket thuc chuong trinh va tra lai quyen dieu khien cho DOS
    MOV AH, 4Ch         ; Ham 4Ch de ket thuc chuong trinh
    INT 21h

MAIN ENDP
END MAIN