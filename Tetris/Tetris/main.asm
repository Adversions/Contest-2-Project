INCLUDE Irvine32.inc
ExitProcess proto,dwExitCode:dword

.data
squareChar BYTE 254
boundary BYTE "----------------", 0

.code 
main PROC 

invoke ExitProcess,0
main ENDP
end main

makeBoundary PROC

makeBoundary ENDP