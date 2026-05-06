.MODEL SMALL
.STACK 100h

.DATA
    msg_in      DB 'Nhap 1 so (0-8): $'
    msg_out     DB 13, 10, 'Giai thua cua so do la: $'
    msg_err     DB 13, 10, 'Loi: So nhap vao phai tu 0 den 8!$'

.CODE
MAIN PROC
    ; 1. Khoi tao Data Segment
    MOV AX, @DATA
    MOV DS, AX

    ; 2. In thong bao nhap
    LEA DX, msg_in
    MOV AH, 09h
    INT 21h

    ; 3. Nhap 1 ky tu (tuong ung so tu 0 den 8)
    MOV AH, 01h
    INT 21h
    SUB AL, 30h         ; Tru 30h ('0') de chuyen ma ASCII thanh gia tri so
    
    ; Kiem tra dieu kien (0 <= n <= 8)
    CMP AL, 0
    JL  ERROR_INPUT     ; Neu n < 0 thi bao loi
    CMP AL, 8
    JG  ERROR_INPUT     ; Neu n > 8 thi bao loi

    ; 4. Thiet lap truoc khi tinh giai thua
    MOV AH, 0           ; Xoa AH de dua AX ve gia tri dung cua N (AX = N)
    MOV CX, AX          ; Chuyen N vao CX de lam bien dem cho vong lap nhan
    MOV AX, 1           ; Khoi tao ket qua AX = 1 (Giai thua ban dau)
    
    ; Kiem tra cac truong hop dac biet (0! = 1 va 1! = 1)
    CMP CX, 0
    JE  PRINT_TEXT      ; Neu N = 0, nhay ngay den phan in (AX dang la 1)
    CMP CX, 1
    JE  PRINT_TEXT      ; Neu N = 1, nhay ngay den phan in (AX dang la 1)

    ; 5. Vong lap tinh giai thua (AX = AX * CX)
CALC_FACT:
    MUL CX              ; Thuc hien nhan AX voi CX. Ket qua duoc luu vao DX:AX 
                        ; (vi ket qua <= 40320 nen toan bo gia tri nam tron trong AX, DX = 0)
    DEC CX              ; Giam CX di 1
    CMP CX, 1           ; Kiem tra neu CX van lon hon 1
    JG  CALC_FACT       ; Neu dung, quay lai CALC_FACT

    ; 6. In thong bao ket qua
PRINT_TEXT:
    PUSH AX             ; Cat AX (dang chua ket qua giai thua) vao Stack vi ham 09h lam thay doi AX
    LEA DX, msg_out
    MOV AH, 09h
    INT 21h
    POP AX              ; Lay lai ket qua giai thua tu Stack vao AX

    ; 7. Chuyen doi gia tri trong AX thanh cac ky tu thap phan va in ra man hinh
    MOV CX, 0           ; CX lam bien dem so luong chu so
    MOV BX, 10          ; So chia la 10 de tach lay tung chu so cuoi
    
DIV_LOOP:
    MOV DX, 0           ; Bat buoc phai xoa DX truoc khi chia 16-bit
    DIV BX              ; Chia DX:AX cho BX (10). Thuong luu vao AX, So du (chu so cuoi) luu vao DX
    PUSH DX             ; Dua so du vao Stack
    INC CX              ; Tang bien dem chu so
    CMP AX, 0           ; Kiem tra xem da chia het chua (Thuong = 0)
    JE  PRINT_NUM       ; Neu het roi thi bat dau in
    JMP DIV_LOOP        ; Chua het thi quay lai chia tiep

PRINT_NUM:
    POP DX              ; Lay tung chu so ra khoi Stack (thu tu lay ra se nguoc lai, tro thanh dung)
    ADD DL, 30h         ; Cong them 30h ('0') de tra ve ma ASCII
    MOV AH, 02h         ; Ham in 1 ky tu
    INT 21h
    LOOP PRINT_NUM      ; Lap lai cho den khi in het CX chu so
    JMP EXIT_PROG       ; Ket thuc chuong trinh bo qua phan bao loi

ERROR_INPUT:
    ; In ra thong bao loi
    LEA DX, msg_err
    MOV AH, 09h
    INT 21h

EXIT_PROG:
    ; 8. Ket thuc chuong trinh
    MOV AH, 4Ch
    INT 21h

MAIN ENDP
END MAIN