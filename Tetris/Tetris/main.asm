INCLUDE Irvine32.inc
ExitProcess proto,dwExitCode:dword

.data
squareChar BYTE 254
boundary BYTE "----------------", 0
map BYTE 272 DUP(0)
activePiece SWORD 16 DUP(?)
activeSize DWORD ?
obj1array SWORD 7, -9, -25, -41

.code 
main PROC 
call Randomize
call makeBoundary
call randomObject

gameLoop:
mov ecx, activeSize

L1:
movsx eax, activePiece[ecx * 2 - 2]
.IF SDWORD PTR eax >= 0
    mov map[eax], 1
.ENDIF

LOOP L1

call UpdateScreen
mov eax, 1000
call Delay

mov ecx, activeSize
L2:
movsx eax, activePiece[ecx * 2 - 2]
.IF SDWORD PTR eax >=0
    mov map[eax], 0
.ENDIF
add activePiece[ecx * 2 - 2], 16
LOOP L2
jmp gameLoop
invoke ExitProcess,0
main ENDP

randomObject PROC
mov eax, 1
call RandomRange

.IF eax == 0
    mov ecx, LENGTHOF obj1array 
    mov activeSize, ecx
    mov esi, OFFSET obj1array
    mov edi, OFFSET activePiece
    cld
    rep movsw
.ENDIF
ret
randomObject ENDP

UpdateScreen PROC
mov ecx, LENGTHOF map

L1:
lea eax, [ecx - 1]
mov ebx, eax
shr eax, 4
mov dh, al
and ebx, 0Fh
mov dl, bl
.IF map[ecx - 1] == 0
    call Gotoxy
    mov al, ' '
    call WriteChar
.ELSEIF map[ecx - 1] == 1
    call Gotoxy
    mov al, squareChar
    call WriteChar
.ENDIF
LOOP L1
ret
UpdateScreen ENDP

makeBoundary PROC
mov ecx, 16
mov al, '-'
mov dh, 0
mov dl, 0
mov esi, OFFSET map

L1:
call Gotoxy
call WriteChar
add dl, 15
call Gotoxy
call WriteChar
movzx ebx, dh
imul ebx, ebx, 16
mov BYTE PTR [esi + ebx], 2
mov BYTE PTR [esi + ebx + 15], 2

sub dl, 15
inc dh
LOOP L1
call Gotoxy
mov edx, OFFSET boundary
call WriteString

mov edi, OFFSET map + 256
mov ecx, 16
mov al, 2
cld
rep stosb
ret
makeBoundary ENDP
end main