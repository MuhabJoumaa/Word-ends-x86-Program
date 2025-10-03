.MODEL SMALL
.STACK 100h

.DATA
    text        db 255, ?, 254 dup(0)    ; Buffer: max length (255), actual length, and space for the text
    count       dw 0                      ; Counter for words with double letters
    input_msg   db "Enter text: $"        ; Input message
    new_line    db 0Dh, 0Ah, '$'          ; New line characters
    output_msg  db 0Dh, 0Ah, "The number of two adjacent words end with the same letter is: $"

.CODE
start:
    mov ax, @DATA
    mov ds, ax
    mov es, ax

    ; Input text
    mov ah, 9
    lea dx, input_msg
    int 21h
    call ReadString

    ; Remove extra spaces
    lea si, text + 2
    call RemoveExtraSpaces

    ; Update actual length
    sub di, si                            ; DI now contains the length of the cleared text
    mov [text+1], dl                      ; Update the actual length in the text buffer

    ; Process text
    lea si, text + 2                      ; Skip the first two bytes: max length and actual length
    lea di, count
    push di
    push si
    call ProcessText

    ; Output result
    mov ah, 9
    lea dx, output_msg
    int 21h

    ; Print counter
    call WriteInteger

    ; End program
    mov ax, 4C00h
    int 21h

ReadString PROC
    lea dx, text
    mov ah, 0Ah
    int 21h
    ret
ReadString ENDP

RemoveExtraSpaces PROC
    push si
    push di
    push cx
    push bx
    push dx
    
    mov dx, si
    mov di, dx
    mov al, ' '
    mov cx, 254
    cld
    repe scasb
    dec di
    mov si, di
    mov di, dx
    
shift:
    lodsb
    stosb
    cmp al, '$'
    jne shift
    
    mov si, dx
    mov di, si
    xor bl, bl
    
remove_loop:
    lodsb
    cmp al, '.'
    je end_removing
    cmp al, ' '
    jne not_space
    cmp bl, 0
    je copy_space
    jmp remove_loop
    
not_space:
    mov bl, 0
    mov [di], al
    inc di
    jmp remove_loop
    
copy_space:
    mov bl, 1
    mov [di], al
    inc di
    jmp remove_loop
    
end_removing:
    mov [di], '.'
    mov [di + 1], '$'
    pop dx
    pop bx
    pop cx
    pop di
    pop si
    ret
RemoveExtraSpaces ENDP

ProcessText PROC
    push si
    push di
    push cx
    push bx
    xor cx, cx
    
process_loop:
    xor bx, bx
    
find_first_end:
    lodsb
    cmp al, '.'
    je end_processing
    cmp al, ' '
    je find_second_end
    mov bl, al
    jmp find_first_end
    
find_second_end:
    lodsb
    cmp al, '.'
    je found_last_second_end
    cmp al, ' '
    je found_second_end
    mov bh, al
    jmp find_second_end
    
found_second_end:
    cmp bl, bh
    mov bl, bh
    jne find_second_end
    inc cx
    jmp find_second_end
    
found_last_second_end:
    cmp bl, bh
    jne end_processing
    inc cx
    
end_processing:
    mov [di], cx
    pop bx
    pop cx
    pop di
    pop si
    ret
ProcessText ENDP

WriteInteger PROC
    ; Load the count value into AX
    mov ax, count
    call ConvertAndPrintInteger
    ret
WriteInteger ENDP

ConvertAndPrintInteger PROC
    push ax
    push bx
    push cx
    push dx
    
    ; Convert number to digits
    mov cx, 0
    mov bx, 10
    
convert_digit:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne convert_digit
    
print_digit:
    pop dx
    add dl, '0'
    mov ah, 2
    int 21h
    loop print_digit
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ConvertAndPrintInteger ENDP

WriteChar PROC
    push dx
    mov ah, 2
    mov dl, al
    int 21h
    pop dx
    ret
WriteChar ENDP

WriteNewLine PROC
    push ax
    push dx
    mov ah, 9
    lea dx, new_line
    int 21h
    pop dx
    pop ax
    ret
WriteNewLine ENDP

END start
