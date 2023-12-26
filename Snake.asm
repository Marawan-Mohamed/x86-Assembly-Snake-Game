global _start

STDIN equ 0
STDOUT equ 1
ROWS equ 30
COLS equ 60
MAX_SNAKE_LENGTH equ 1800
TCGETS equ 0x5401
TCSETS equ 0x5402
sleepDuration equ 100

section .data
    eatSound db 0x7
    terminalPrintInRed db 1bH, "[38;5;196m", 0x0
    terminalPrintInYellow db 1bH, "[38;5;11m", 0x0
    terminalRestoreFormat db 1bH, "[0m", 0x0
    gameOverMessage db "Game Over!", 0x0
    goHomePosition db 1bH, "[H", 0x0
    escapeSequanceStart db 1bh, "[", 0x0
    escapeSequanceDown db "B", 0x0
    escapeSequanceRight db "C", 0x0
    escapeSequanceHideCurser db 1bH, "[?25l", 0x0
    escapeSequanceShowCurser db 1bH, "[?25h", 0x0
    escapeSequanceClearTerminal db 1bH, "[2J", 0x0
    escapeSequanceEraseLine db 1bH, "[2K", 0x0
    escapeSequanceSetSize0 db 1bH, "[8;", 0x0
    escapeSequanceSetSize1 db ";", 0x0
    escapeSequanceSetSize2 db "t", 0x0
    cornerTopLeft db "┌", 0x0
    cornerTopRight db "┐", 0x0
    cornerBottomLeft db "└", 0x0
    cornerBottomRight db "┘", 0x0
    movingSpace db " ", 0x0
    edgeHorizontal db "─", 0x0
    edgeVertical db "│", 0x0
    snakeBody db "█", 0x0
    appleShape db "❤", 0x0
    scoreString db "Score : ", 0x0
    newLine db 0aH

section .bss
    quite RESD 1
    randomSeed RESD 1

section .text

_start:
    dec esp

    call terminalInit

    _startLoop0:
        mov eax, [quite]
        cmp eax, 0
        jne _startLoop0Exit

        call startGame
        call game

        mov eax, [quite]
        cmp eax, 0
        jne _startBranch0Exit

        mov eax, COLS
        shr eax, 1
        sub eax, 4
        mov ebx, ROWS
        shr ebx, 1
        add ebx, 2
        push eax
        push ebx
        call moveToLocation
        add esp, 4

        mov eax, 0x04
        mov ebx, STDOUT
        mov ecx, gameOverMessage
        mov edx, 10
        int 0x80

        mov eax, 0x03
        mov ebx, STDIN
        mov ecx, esp
        mov edx, 1
        int 0x80

        mov eax, [esp]
        cmp eax, 'q'
        je _startBranch1
        cmp eax, 'Q'
        jne _startBranch1Exit
        _startBranch1:
            mov eax, 1
            mov [quite], eax
        _startBranch1Exit:

        _startBranch0Exit:
        jmp _startLoop0

    _startLoop0Exit:

    call terminalRestore
    mov eax, 1
    mov ebx, 0
    int 0x80

startGame:
    push ebp
    mov ebp, esp
    sub esp, 16

    mov eax, 0
    push eax
    push eax
    call moveToLocation
    add esp, 8

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceEraseLine
    mov edx, 4
    int 0x80

    mov eax, 0
    push eax
    call voidUpdateScore
    add esp, 4

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, cornerTopLeft
    mov edx, 3
    int 0x80

    mov ecx, COLS
    startGameLoop0:
        mov [esp], ecx

        mov eax, 0x04
        mov ebx, STDOUT
        mov ecx, edgeHorizontal
        mov edx, 3
        int 0x80

        mov ecx, [esp]
        loop startGameLoop0
    
    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, cornerTopRight
    mov edx, 3
    int 0x80

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, newLine
    mov edx, 1
    int 0x80

    mov ecx, ROWS
    startGameLoop1:
        mov [esp], ecx

        mov eax, 0x04
        mov ebx, STDOUT
        mov ecx, edgeVertical
        mov edx, 3
        int 0x80

        mov ecx, COLS
        startGameLoop2:
            mov [esp + 4], ecx
            
            mov eax, 0x04
            mov ebx, STDOUT
            mov ecx, movingSpace
            mov edx, 1
            int 0x80

            mov ecx, [esp + 4]
            loop startGameLoop2
        
        mov eax, 0x04
        mov ebx, STDOUT
        mov ecx, edgeVertical
        mov edx, 3
        int 0x80

        mov eax, 0x04
        mov ebx, STDOUT
        mov ecx, newLine
        mov edx, 1
        int 0x80

        mov ecx, [esp]
        loop startGameLoop1
    


    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, cornerBottomLeft
    mov edx, 3
    int 0x80

    mov ecx, COLS
    startGameLoop3:
        mov [esp], ecx

        mov eax, 0x04
        mov ebx, STDOUT
        mov ecx, edgeHorizontal
        mov edx, 3
        int 0x80

        mov ecx, [esp]
        loop startGameLoop3
    
    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, cornerBottomRight
    mov edx, 3
    int 0x80

    ; set random seed
    mov eax, 0x0d
    mov ebx, esp
    add ebx, 8
    int 0x80
    mov eax, [esp + 8]
    mov [randomSeed], eax

    mov esp, ebp
    pop ebp
    ret

game:
    push ebp
    mov ebp, esp
    mov eax, MAX_SNAKE_LENGTH
    shl eax, 3
    sub esp, eax
    sub esp, 27

    mov eax, 0
    mov [esp + 0], eax
    mov [esp + 4], eax
    mov [esp + 8], eax
    mov [esp + 16], eax
    mov [esp + 20], eax
    mov [esp + 24], al
    mov [esp + 26], al
    mov eax, -1
    mov [esp + 12], eax
    mov al, 1
    mov [esp + 25], al

    mov eax, MAX_SNAKE_LENGTH
    shl eax, 2
    add eax, 27
    add eax, esp
    mov ebx, [esp + 4]
    mov ecx, COLS
    shr ecx, 1
    mov eax[ebx * 4], ecx

    mov eax, 27
    add eax, esp
    mov ebx, [esp + 4]
    mov ecx, ROWS
    shr ecx, 1
    mov eax[ebx * 4], ecx

    gameLoop0:
        mov eax, [quite]
        cmp eax, 0
        jne gameLoop0Exit

        gameLoop1:
            mov eax, [esp + 12]
            cmp eax, 0
            jge gameLoop1Exit

            call rand
            xor edx, edx
            mov esi, COLS
            idiv esi
            mov [esp + 12], edx

            call rand
            xor edx, edx
            mov esi, ROWS
            idiv esi
            mov [esp + 16], edx

            mov eax, [esp + 8]
            mov [esp + 20], eax
            gameLoop2:
                mov eax, [esp + 20]
                mov ebx, [esp + 4]
                cmp eax, ebx
                je gameLoop2Exit

                mov ecx, MAX_SNAKE_LENGTH
                shl ecx, 2
                add ecx, 27
                mov eax, [esp + 20]
                shl eax, 2
                add ecx, eax
                mov ebx, [esp + ecx]
                mov ecx, 27
                add ecx, eax
                mov edx, [esp + ecx]

                mov eax, [esp + 12]
                mov ecx, [esp + 16]

                cmp ebx, eax
                jne gameBranch0Exit
                cmp edx, ecx
                jne gameBranch0Exit

                mov eax, -1
                mov [esp + 12], eax
                jmp gameLoop2Exit

                gameBranch0Exit:
                mov eax, [esp + 20]
                inc eax
                xor edx, edx
                mov esi, MAX_SNAKE_LENGTH
                idiv esi
                mov [esp + 20], edx
                jmp gameLoop2
            gameLoop2Exit:
            jmp gameLoop1
        gameLoop1Exit:
        
        mov eax, [esp + 12]
        mov ebx, [esp + 16]
        push eax
        push ebx
        call voidDrawApple
        add esp, 8

        mov eax, [esp + 4]
        shl eax, 2
        mov ecx, MAX_SNAKE_LENGTH
        shl ecx, 2
        add ecx, 27
        add ecx, eax
        mov ebx, [esp + ecx]

        mov eax, [esp + 4]
        shl eax, 2
        mov ecx, 27
        add ecx, eax
        mov edx, [esp + ecx]

        mov eax, [esp + 12]
        mov ecx, [esp + 16]

        cmp ebx, eax
        jne gameBranch1Else
        cmp edx, ecx
        jne gameBranch1Else

        mov eax, 0x04
        mov ebx, STDOUT
        mov ecx, eatSound
        mov edx, 1
        int 0x80
        
        mov eax, [esp + 12]
        mov ebx, [esp + 16]
        push eax
        push ebx
        call voidDeleteApple
        add esp, 8

        mov eax, -1
        mov [esp + 12], eax
        inc dword [esp]

        push dword [esp]
        call voidUpdateScore
        add esp, 4
        jmp gameBranch1Exit
        gameBranch1Else:

            mov eax, [esp + 8]
            shl eax, 2
            mov ecx, MAX_SNAKE_LENGTH
            shl ecx, 2
            add ecx, 27
            add ecx, eax
            mov ebx, [esp + ecx]

            mov ecx, 27
            add ecx, eax
            mov edx, [esp + ecx]

            inc ebx
            add edx, 2
            push ebx
            push edx
            call moveToLocation
            add esp, 8

            mov eax, 0x04
            mov ebx, STDOUT
            mov ecx, movingSpace
            mov edx, 1
            int 0x80

            mov eax, [esp + 8]
            inc eax
            xor edx, edx
            mov esi, MAX_SNAKE_LENGTH
            idiv esi
            mov [esp + 8], edx
        gameBranch1Exit:

        mov eax, [esp + 4]
        inc eax
        xor edx, edx
        mov ecx, MAX_SNAKE_LENGTH
        idiv ecx
        mov edi, edx

        shl ecx, 2
        add ecx, 27
        add ecx, esp
        mov ebx, ecx

        mov eax, [esp + 4] 

        mov ecx, [ebx + eax * 4]
        mov eax, ecx
        movsx ecx, byte [esp + 25]
        add eax, ecx
        mov ecx, COLS
        add eax, ecx
        xor edx, edx
        idiv ecx
        mov [ebx + edi * 4], edx

        mov ebx, 27
        add ebx, esp

        mov eax, [esp + 4]
        mov eax, [ebx + eax * 4]
        movsx ecx, byte [esp + 26]
        add eax, ecx
        mov ecx, ROWS
        add eax, ecx
        xor edx, edx
        idiv ecx
        mov [ebx + edi * 4], edx

        mov [esp + 4], edi

        mov ecx, MAX_SNAKE_LENGTH
        shl ecx, 2
        add ecx, 27
        shl edi, 2
        add ecx, edi
        mov ebx, [esp + ecx]
        inc ebx

        mov ecx, 27
        add ecx, edi
        mov edx, [esp + ecx]
        add edx, 2
        push ebx
        push edx
        call moveToLocation
        add esp, 8

        mov eax, 0x04
        mov ebx, STDOUT
        mov ecx, snakeBody
        mov edx, 3
        int 0x80

        mov eax, MAX_SNAKE_LENGTH
        shl eax, 2
        add eax, 27
        add eax, esp

        mov ebx, 27
        add ebx, esp

        mov ecx, [esp + 4]
        mov edx, [esp + 8]
        push eax
        push ebx
        push ecx
        push edx
        call checkLose
        add esp, 16
        
        cmp al, 0
        jne gameLoop0Exit

        ;input

        call charReadInput
        mov [esp + 24], al

        cmp al, 'w'
        je gameSwitch0Case0
        cmp al, 'W'
        jne gameSwitch0Case1Test
        gameSwitch0Case0:
            mov bl, [esp + 26]
            cmp bl, 1
            je gameSwitch0Exit
            mov bl, -1
            mov [esp + 26], bl
            mov bl, 0
            mov [esp + 25], bl
            
            jmp gameSwitch0Exit
        gameSwitch0Case1Test:
        cmp al, 's'
        je gameSwitch0Case1
        cmp al, 'S'
        jne gameSwitch0Case2Test
        gameSwitch0Case1:
            mov bl, [esp + 26]
            cmp bl, -1
            je gameSwitch0Exit
            mov bl, 1
            mov [esp + 26], bl
            mov bl, 0
            mov [esp + 25], bl

            jmp gameSwitch0Exit
        gameSwitch0Case2Test:
        cmp al, 'd'
        je gameSwitch0Case2
        cmp al, 'D'
        jne gameSwitch0Case3Test
        gameSwitch0Case2:
            mov bl, [esp + 25]
            cmp bl, -1
            je gameSwitch0Exit
            mov bl, 0
            mov [esp + 26], bl
            mov bl, 1
            mov [esp + 25], bl

            jmp gameSwitch0Exit
        gameSwitch0Case3Test:
        cmp al, 'a'
        je gameSwitch0Case3
        cmp al, 'A'
        jne gameSwitch0Case4Test
        gameSwitch0Case3:
            mov bl, [esp + 25]
            cmp bl, 1
            je gameSwitch0Exit
            mov bl, 0
            mov [esp + 26], bl
            mov bl, -1
            mov [esp + 25], bl

            jmp gameSwitch0Exit
        gameSwitch0Case4Test:
        cmp al, 'q'
        je gameSwitch0Case4
        cmp al, 'Q'
        jne gameSwitch0Exit
        gameSwitch0Case4:
            mov ebx, 1
            mov [quite], ebx
            jmp gameSwitch0Exit

        gameSwitch0Exit:

        mov eax, sleepDuration
        push eax
        call mSleep
        add esp, 4
        
        jmp gameLoop0
    gameLoop0Exit:

    mov esp, ebp
    pop ebp
    ret

checkLose:
    push ebp
    mov ebp, esp
    sub esp, 5
    xor dl, dl
    mov [esp], dl

    mov eax, [ebp + 8]
    mov [esp + 1], eax
    checkLoseLoop0:
        mov eax, [esp + 1]
        mov ebx, [ebp + 12]
        cmp eax, ebx
        je checkLoseLoop0Exit

        mov esi, eax
        shl esi, 2
        mov edi, [ebp + 12]
        mov ebx, [ebp + 20]
        mov edx, [ebp + 16]
        shl edi, 2

        mov eax, [ebx + esi]
        mov ecx, [ebx + edi]
        cmp eax, ecx
        jne checkLoseBranch0Exit
        mov eax, [edx + esi]
        mov ecx, [edx + edi]
        cmp eax, ecx 
        jne checkLoseBranch0Exit

        mov dl, 1
        mov [esp], dl
        jmp checkLoseLoop0Exit
        
        checkLoseBranch0Exit:
        mov eax, [esp + 1]
        inc eax
        xor edx, edx
        mov ecx, MAX_SNAKE_LENGTH
        idiv ecx
        mov [esp + 1], edx
        jmp checkLoseLoop0
    checkLoseLoop0Exit:

    mov al, [esp]
    mov esp, ebp
    pop ebp
    ret

terminalInit:
    push ebp
    mov ebp, esp

    sub esp, 64

    mov eax, 0x36
    mov ebx, STDIN
    mov ecx, TCGETS
    mov edx, esp
    int 0x80

    mov eax, [esp + 12]
    and eax, 0xFFFFFFF5
    mov [esp + 12], eax
    
    mov eax, 36H
    mov ebx, STDIN
    mov ecx, TCSETS
    mov edx, esp
    int 0x80

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceHideCurser
    mov edx, 6
    int 0x80

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceClearTerminal
    mov edx, 4
    int 0x80

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceSetSize0
    mov edx, 4
    int 0x80

    mov eax, ROWS
    add eax, 3
    push eax
    call printInt32
    add esp, 4

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceSetSize1
    mov edx, 1
    int 0x80

    mov eax, COLS
    add eax, 2
    push eax
    call printInt32
    add esp, 4

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceSetSize2
    mov edx, 1
    int 0x80

    mov eax, 0
    push eax
    push eax
    call moveToLocation
    add esp, 8
    
    mov esp, ebp
    pop ebp
    ret


terminalRestore:
    push ebp
    mov ebp, esp

    sub esp, 64

    mov eax, 0x36
    mov ebx, STDIN
    mov ecx, TCGETS
    mov edx, esp
    int 0x80

    mov eax, [esp + 12]
    or eax, 0x0000000A
    mov [esp + 12], eax
    
    mov eax, 36H
    mov ebx, STDIN
    mov ecx, TCSETS
    mov edx, esp
    int 0x80

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceShowCurser
    mov edx, 6
    int 0x80

    mov eax, 0
    push eax
    push eax
    call moveToLocation
    add esp, 8

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceClearTerminal
    mov edx, 4
    int 0x80

    mov esp, ebp
    pop ebp
    ret

charReadInput:
    push ebp
    mov ebp, esp
    sub esp, 64
    sub esp, 64
    sub esp, 1

    mov eax, 0x36
    mov ebx, STDIN
    mov ecx, TCGETS
    mov edx, esp
    add edx, 65
    int 0x80

    mov esi, esp
    add esi, 65
    mov edi, esp
    add edi, 1
    mov ecx, 64
    reb MOVSB

    mov al, 0
    mov ecx, esp
    add ecx, 1
    mov ecx[23], al
    mov ecx[22], al

    mov eax, 0x36
    mov ebx, STDIN
    mov ecx, TCSETS
    mov edx, esp
    add edx, 1
    int 0x80

    mov eax, 0x03
    mov ebx, STDIN
    mov ecx, esp
    mov edx, 1
    int 0x80

    mov eax, 0x36
    mov ebx, STDIN
    mov ecx, TCSETS
    mov edx, esp
    add edx, 65
    int 0x80

    mov al, [esp]
    mov esp, ebp
    pop ebp
    ret


voidUpdateScore:
    push ebp
    mov ebp, esp

    mov eax, 0
    push eax
    push eax
    call moveToLocation
    add esp, 8

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, terminalPrintInYellow
    mov edx, 10
    int 0x80

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, scoreString
    mov edx, 8
    int 0x80

    mov eax, [ebp + 4 * 2]
    push eax
    call printInt32
    add esp, 4

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, newLine
    mov edx, 1
    int 0x80


    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, terminalRestoreFormat
    mov edx, 4
    int 0x80

    mov esp, ebp
    pop ebp
    ret

voidDrawApple:
    push ebp
    mov ebp, esp

    mov eax, [ebp + 4 * 3]
    mov ebx, [ebp + 4 * 2]
    inc eax
    add ebx, 2

    push eax
    push ebx
    call moveToLocation
    add esp, 8

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, terminalPrintInRed
    mov edx, 11
    int 0x80

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, appleShape
    mov edx, 3
    int 0x80

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, terminalRestoreFormat
    mov edx, 4
    int 0x80

    mov esp, ebp
    pop ebp
    ret


voidDeleteApple:
    push ebp
    mov ebp, esp

    mov eax, [ebp + 4 * 3]
    mov ebx, [ebp + 4 * 2]
    inc eax
    add ebx, 2

    push eax
    push ebx
    call moveToLocation
    add esp, 8

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, snakeBody
    mov edx, 3
    int 0x80

    mov esp, ebp
    pop ebp
    ret


moveToLocation:
    push ebp
    mov ebp, esp

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, goHomePosition
    mov edx, 3
    int 0x80

    mov esi, [ebp + 4 * 2]
    cmp esi, 0
    je moveToLocationBranch0Exit

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceStart
    mov edx, 2
    int 0x80

    push esi
    call printInt32
    add esp, 4

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceDown
    mov edx, 1
    int 0x80

    moveToLocationBranch0Exit:

    mov esi, [ebp + 4 * 3]
    cmp esi, 0
    je moveToLocationBranch1Exit

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceStart
    mov edx, 2
    int 0x80

    push esi
    call printInt32
    add esp, 4

    mov eax, 0x04
    mov ebx, STDOUT
    mov ecx, escapeSequanceRight
    mov edx, 1
    int 0x80

    moveToLocationBranch1Exit:

    mov esp, ebp
    pop ebp
    ret



printInt32:
    push ebp
    mov ebp, esp

    mov eax, [ebp + 8]
    mov ecx, 0
    mov ebx, 0
    mov esi, 10
    
    cmp eax, 0
    jge printIntBranch1
    mov ebx, 1
    neg eax
    printIntBranch1:
    
    printIntLoop0:
        mov edx, 0
        idiv esi
        add dl, '0'
        dec esp
        mov [esp], dl
        inc ecx
        cmp eax, 0
        jne printIntLoop0
    
    cmp ebx, 1
    jne printIntBranch2
    dec esp
    mov [esp], byte'-'
    inc ecx
    printIntBranch2:
    
    mov edx, ecx
    mov ecx, esp
    mov ebx, STDOUT
    mov eax, 4
    int 0x80

    mov esp, ebp
    pop ebp
    ret

srand:
    push ebp
    mov ebp, esp

    mov eax, [esp + 8]
    mov [randomSeed], eax

    mov esp, ebp
    pop ebp
    ret

rand:
    push ebp
    mov ebp, esp

    mov eax, [randomSeed]
    imul eax, 1103515245 ; eax = eax * 1103515245
    add eax, 12345
    and eax, 0x7FFFFFFF
    mov [randomSeed], eax

    mov esp, ebp
    pop ebp
    ret

mSleep:
    push ebp
    mov ebp, esp
    sub esp, 16

    xor edx, edx ; edx ^= edx
    mov eax, [ebp + 8]
    mov ecx, 1000
    idiv ecx

    mov [esp], eax
    mov ecx, 1000000
    imul edx, ecx
    mov [esp + 4], edx

    mov eax, 0xa2
    mov ebx, esp
    mov ecx, esp
    add ecx, 8
    int 0x80

    mov esp, ebp
    pop ebp
    ret