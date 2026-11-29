INCLUDE Irvine32.inc
ExitProcess proto,dwExitCode:dword

.data
squareChar BYTE 254
boundary BYTE "----------------", 0

.code 
main PROC 
call makeBoundary
invoke ExitProcess,0
main ENDP


makeBoundary PROC
mov ecx, 16
mov al, '-'
mov dh, 0
mov dl, 0

L1:
call Gotoxy
call WriteChar
add dl, 15
call Gotoxy
call WriteChar
sub dl, 15
inc dh
LOOP L1
call Gotoxy
mov edx, OFFSET boundary
call WriteString
ret
makeBoundary ENDP
end main