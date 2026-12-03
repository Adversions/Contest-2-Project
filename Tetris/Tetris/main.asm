INCLUDE Irvine32.inc
ExitProcess proto,dwExitCode:dword

.data
squareChar BYTE 254                     ; The square char used to make pieces
boundary BYTE "----------------", 0     ; Bottom boundary wall 
map BYTE 272 DUP(0)                     ; map array representing every point on the map
prevMap BYTE 272 DUP(255)               ; prevMap array representing the previous map 
frameCounter DWORD 0                    ; Counts the frames
activePiece SWORD 16 DUP(?)             ; Holds teh active piece that is moving down
activeSize DWORD ?                      ; Holds the size of the active piece
obj1array SWORD 7, -9, -25, -41         ; array representing the positions of each squareChar in one object
obj2array SWORD 7, 8, -9, -8            
obj3array SWORD 7, -9, -25, -24
obj4array SWORD 6, 7, 8, -9
canMove DWORD 0                         ; if the objects can no longer move down (canMov = 1)
color DWORD 0                           ; Holds the current color of the piece moving down
gameOver BYTE 0                         ; if the game is over (gameOver = 1)

.code 
main PROC 
call Randomize
call Clrscr
call makeBoundary                       ; Makes teh boundary walls
call randomColor                        ; Chooses a random color for the current piece moving down
call randomObject                       ; Chooses a random object to tbe the active piece

gameLoop:
mov ecx, activeSize
Erase:                                  ; Loops through actice piece array and removes char at each position in the map array
movsx eax, activePiece[ecx * 2 - 2]
.IF SDWORD PTR eax >= 0
    mov map[eax], 0
.ENDIF
LOOP Erase

call ReadKey                            ; Reads key input
jz noKeyPressed 
call move

noKeyPressed:                           ; If no key is pressed, checks if 20 frames have passed before moving the piece down
inc frameCounter
.IF frameCounter >= 20
    call HitBottom                      ; Checks if the piece can move down
    .IF canMove == 0                    
        mov frameCounter, 0
        mov ecx, activeSize
        Fall:
        add activePiece[ecx * 2 - 2], 16
        LOOP Fall
    .ELSE
        call ClearRows
        call IsOver
        mov canMove, 0
        call randomColor
        call randomObject
    .ENDIF
.ENDIF

mov ecx, activeSize
L1:                                     ; Loops through the active piece array and placing a char at the position in map array
movsx eax, activePiece[ecx * 2 - 2]
.IF SDWORD PTR eax >= 0
    mov map[eax], 1
.ENDIF
LOOP L1

.IF gameOver == 1                       ; Checks if the game is over. If so, jumps to GamEnd
    jmp GameEnd 
.ENDIF

call UpdateScreen                       ; Updates the screen by placing character depending on what in the map array
mov eax, 50
call Delay                              ; 50ms delay for each frame
jmp gameLoop

GameEnd:
mov eax, lightGray
call SetTextColor
call Clrscr
invoke ExitProcess,0
main ENDP

; Checks if the game is over and sets the GameOver variable
IsOver PROC
mov ecx, activeSize

L1:                                     ; Loops through the active piece array and check if any block is abover the map
movsx eax, activePiece[ecx * 2 - 2]
.IF SDWORD PTR eax < 0
    mov gameOver, 1
    ret
.ENDIF
LOOP L1
ret
IsOver ENDP

; Chooses a random color for the current moving active piece
randomColor PROC
mov eax, 4
call RandomRange                        ; Chooses a random number (0-3) and sets the color variable depending on it

.IF eax == 0
    mov color, yellow+(blue*16)         ; Yellow text, Blue background
.ELSEIF eax == 1   
    mov color, red+(blue*16)            ; Red text, blue background
.ELSEIF eax == 2
    mov color, green+(blue*16)          ; Green text, blue background
.ELSE
    mov color, white+(blue*16)          ; white text, blue background
.ENDIF
ret
randomColor ENDP


; Loops through every position on the map and checks if there are any full rows
; If so, remove the row and moves all the above rows down one
ClearRows PROC
mov ebx, 15                            ; Starts off a row 15(the bottom row)

checkRow:
cmp ebx, 0                             ; checks if ebx < 0 (above the map)
jl Done

mov eax, ebx
shl eax, 4
lea esi, map[eax + 1]

mov ecx, 14                             ; 14 columns in a row

ScanCols:                               ; Loops through each column and if there is a zero, then the row cannot be full (0 represents an empty space)
cmp BYTE PTR [esi], 0
je NotFull
inc esi
LOOP ScanCols

mov edx, ebx
PullDown:                               ; Pulls down the every row above if a row is cleared
cmp edx, 0                              ; Checks if we have reached the top row when moving rows down
jle ClearTop                            ; if we are at the top row, there is no row above it so it must be filled with 0's

mov eax, edx
shl eax, 4
lea edi, map[eax + 1]
lea esi, map[eax - 16 + 1]

mov ecx, 14
cld
rep movsb                               ; Copies the above row into the below row

dec edx
jmp PullDown

ClearTop:
lea edi, map[1]
mov ecx, 14
mov al, 0
cld
rep stosb

jmp CheckRow

NotFull:                                 ; If the current row is not ful, moves on to the row above
dec ebx
jmp CheckRow

Done:
ret
ClearRows ENDP

; Checks if the active piece can no longer move downward
HitBottom PROC
mov ecx, activeSize
mov bl, BYTE PTR color

L1:                                     ; Loops through every position in the active piece and checks if there is a boudnary or anther blcok below it
movsx eax, activePiece[ecx * 2 - 2]
add eax, 16
.IF SDWORD PTR eax >= 0
    .IF map[eax] == 2 || map[eax] >= 18 ; 2 represnts a boudnary and any number greater than or equal to 18 represents a piece
        mov canMove, 1
        mov ecx, activeSize
        L2:                             ; Loops through active piece array and puts the color as the char in that position in the map array
        movsx eax, activePiece[ecx * 2 - 2]
        .IF SDWORD PTR eax >= 0
            mov map[eax], bl
        .ENDIF
        LOOP L2
        ret
    .ENDIF
.ENDIF
LOOP L1
ret
HitBottom ENDP

; Moves the active to the left, to the right, or down depending on key input
move PROC
.IF ah == 4Bh                           ; Left arrow key pressed
    mov ecx, activeSize
    CheckLeft:                          ; Checks if the left col is free to move to
    movsx eax, activePiece[ecx * 2 - 2]
    dec eax
    .IF SDWORD PTR eax >= 0            
        .IF map[eax] !=0                ; if the left col has anything other than a 0 (open space), then it can move left
            ret
        .ENDIF
    .ELSE
        mov ebx, eax
        add ebx, 160
        and ebx, 0Fh
        .IF ebx == 0 || ebx == 15
            ret
        .ENDIF
    .ENDIF

    LOOP CheckLeft                      ; Loops through each position in the active piece array
    
    mov ecx, activeSize
    L1:                                 ; Loops through the active piece array and moves each position 1 to the left
    dec activePiece[ecx * 2 - 2]
    LOOP L1

.ELSEIF ah == 4Dh                       ; Right arrow key pressed
    mov ecx, activeSize
    CheckRight:                         ; Checks if right col is free to move to
    movsx eax, activePiece[ecx * 2 - 2]
    inc eax
    .IF SDWORD PTR eax >= 0
        .IF map[eax] != 0               ; If the right col has anything other than a 0 (open space), then it can't move right
            ret
        .ENDIF
    .ELSE
        mov ebx, eax
        add ebx, 160
        and ebx, 0Fh
        .IF ebx == 0 || ebx == 15
            ret
        .ENDIF
    .ENDIF
    LOOP CheckRight                     ; Loops through each position in the active piece array
        
    mov ecx, ActiveSize
    L2:                                 ; Loops through active piece array and moves each positon 1 to the right
    inc activePiece[ecx * 2 - 2]
    LOOP L2

.ELSEIF ah == 50h                       ; Down arrow key pressed
    call HitBottom
    .IF canMove == 0
        mov frameCounter, 0
        mov ecx, activeSize
        Fall:
        add activePiece[ecx * 2 - 2], 16
        LOOP Fall
    .ELSE
        call ClearRows
        call IsOver
        mov canMove, 0
        call randomColor
        call randomObject
    .ENDIF
.ENDIF
ret
move ENDP

; Chooses a random objects to be the active piece
randomObject PROC
mov eax, 4                               ; Random number from 0 to 3
call RandomRange

.IF eax == 0                             ; If 0, chooses object 1
    mov ecx, LENGTHOF obj1array 
    mov activeSize, ecx
    mov esi, OFFSET obj1array
    mov edi, OFFSET activePiece
    cld
    rep movsw
.ELSEIF eax == 1                         ; if 1, chooses object 2
    mov ecx, LENGTHOF obj2array
    mov activeSize, ecx
    mov esi, OFFSET obj2array
    mov edi, OFFSET activePiece
    cld
    rep movsw
.ELSEIF eax == 2                        ; if 2, chooses object 3
    mov ecx, LENGTHOF obj3array
    mov activeSize, ecx
    mov esi, OFFSET obj3array
    mov edi, OFFSET activePiece
    cld
    rep movsw
.ELSEIF eax == 3                        ; if 3, chooses object 4
    mov ecx, LENGTHOF obj4array
    mov activeSize, ecx
    mov esi, OFFSET obj4array
    mov edi, OFFSET activePiece
    cld
    rep movsw
.ENDIF
ret
randomObject ENDP

; Updates the screen after every frame
UpdateScreen PROC
mov ecx, LENGTHOF map

L1:                                     ; Loops through every position on the map
mov al, map[ecx - 1]
cmp al, prevMap[ecx - 1]                ; Checks if the map matches the previous map at this position, so there is no need to update it            
je SkipCell                     
mov prevMap[ecx - 1], al                ; updates prevMap if there are changes

lea eax, [ecx - 1]
mov ebx, eax
shr eax, 4
mov dh, al
and ebx, 0Fh
mov dl, bl
.IF map[ecx - 1] == 0                   ; if there is a 0 at this position, draw a ' ' char
    mov eax, white+(blue*16)            ; sets the color
    call setTextColor
    call Gotoxy
    mov al, ' '
    call WriteChar
.ELSEIF map[ecx - 1] == 1               ; if there is a 1 at this position, draw the part of the active piece
    movzx eax, BYTE PTR color           ; sets the color
    call SetTextColor
    call Gotoxy
    mov al, squareChar
    call WriteChar
.ELSEIF map[ecx - 1] >= 18              ; if there is a number >= 18, draw the part of a piece that has already been placed
    movzx eax, map[ecx - 1]             ; sets the colow
    call SetTextColor
    call Gotoxy
    mov al, squareChar
    call WriteChar
.ENDIF

SkipCell:
dec ecx
jnz L1
ret
UpdateScreen ENDP

; Creats the boundary walls
makeBoundary PROC
mov ecx, 16
mov al, '-'
mov dh, 0
mov dl, 0
mov esi, OFFSET map

L1:                                     ; Loops through every row and adds a '-' char to each side column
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
call WriteString                       ; Adds the bottom boundary

mov edi, OFFSET map + 256
mov ecx, 16
mov al, 2
cld
rep stosb                              ; Adds 2's to each position on the bottom row
ret
makeBoundary ENDP
end main