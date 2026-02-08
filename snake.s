.section .data
exit_message: .string "Done, press any key to quit"

.section .text 
.global display_end_message

# ==========================================display_end_message=============================================
display_end_message:
    pushq %rbp # save the base pointer
    movq %rsp, %rbp # set new save point

    movq stdscr(%rip), %rax # load pointer to the ncurses standard screen
    movl $-1, %esi # set timeout to wait indefinitely
    movq %rax, %rdi # pass stdscr as the first argument
    call wtimeout # call timeout 

    # collor the text red 
    movq stdscr(%rip), %rax	
	movl $0, %edx	
	movl $1280, %esi	
	movq %rax, %rdi	
	call wattr_on

    leaq exit_message(%rip), %rax # load the address of the exit message
    movq %rax, %rdx # pass the message as the third argument
    movl $25, %esi # row =0
    movl $1, %edi # col = 1
    movl $0, %eax # clear eax before calling mvprintw
    call mvprintw # print the exit message at position (1, 0)

    # turn off color 
    movq stdscr(%rip), %rax	
	movl $0, %edx
	movl $1280, %esi	
	movq %rax, %rdi	
	call wattr_off

    movq stdscr(%rip), %rax # reload pointer to the ncurses standard screen
    movq %rax, %rdi # pass stdscr as the first argument
    call wrefresh # call refresh to refresh the screen 

    movq stdscr(%rip), %rax # reload pointer to the ncurses standard screen
    movq %rax, %rdi # pass stdscr as the first argument
    call wgetch # wait for the user to press a key

    call endwin # end ncurses 

    movq %rbp, %rsp # set new save point back to save point
    popq %rbp # return to previous base pointer
    ret # return to call 
