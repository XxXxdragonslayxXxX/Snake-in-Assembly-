.section .text 
.global apple_obst
.global barrier

# =========================================barrier===============================================
barrier:
    pushq %rbp # save point
    movq %rsp, %rbp # set new save point
    subq $16, %rsp # allocate space for local variables

    movl $80, -4(%rbp) # col = 80 
    movl $24, -8(%rbp) # row = 24 
    movl $0, -12(%rbp) # i = 0 

    jmp init_top_bot_border # jump to initialize top and bottom borders

top_border:
    movq stdscr(%rip), %rax # copy address of stdscr to rax
    movl -12(%rbp), %edx # copy i to edx
    movl $1, %esi # col position = 1
    movq %rax, %rdi # copy address of stdscr to rdi
    call wmove # move cursor to (1, i)
    cmpl $-1, %eax # check for failure

    je bot_border # jump to bot_border if wmove fails

    movq stdscr(%rip), %rax # copy address of stdscr to rax
    movl $'#, %esi # '#' for border
    movq %rax, %rdi # copy address of stdscr to rdi
    call waddch # draw top border 

bot_border:
    movl -8(%rbp), %eax # copy row to eax
    leal -1(%rax), %ecx # calculate row - 1
    movq stdscr(%rip), %rax # copy address of stdscr to rax
    movl -12(%rbp), %edx # copy i to edx
    movl %ecx, %esi # col position = row - 1
    movq %rax, %rdi # copy address of stdscr to rdi
    call wmove # move cursor to (row - 1, i)
    cmpl $-1, %eax # check for failure

    je incr_col_i # jump to incr_col_i if wmove fails

    movq stdscr(%rip), %rax # copy address of stdscr to rax
    movl $'#', %esi # '#' for border
    movq %rax, %rdi # copy address of stdscr to rdi
    call waddch # draw nottom border

incr_col_i:
    addl $1, -12(%rbp) # i++

init_top_bot_border:
    movl -12(%rbp), %eax # copy i to eax
    cmpl -4(%rbp), %eax # compare i with column count
    jl top_border # repeat if i is less than  col

    movl $2, -12(%rbp) # copy 2 ro i
    jmp init_left_right_borders # jump to initialize left and right borders

left_border:
    movq stdscr(%rip), %rax # copy address of stdscr to rax
    movl -12(%rbp), %ecx # copy i to ecx 
    movl $0, %edx # col position = 0
    movl %ecx, %esi # set row position
    movq %rax, %rdi # copy address of stdscr to rdi
    call wmove # move cursor to (i, 0)
    cmpl $-1, %eax # check for failure

    je right_border # jump to right_border if wmove fails

    movq stdscr(%rip), %rax # copy address of stdscr to rax
    movl $'#', %esi # '#' for border
    movq %rax, %rdi # copy address of stdscr to rdi
    call waddch # draw left border 

right_border:
    movl -4(%rbp), %eax # copy col to eax
    leal -1(%rax), %edx # calculate col - 1
    movq stdscr(%rip), %rax # copy address of stdscr to rax
    movl -12(%rbp), %ecx # copy i to ecx 
    movl %ecx, %esi # set row position
    movq %rax, %rdi # copy address of stdscr to rdi
    call wmove # move cursor to (i, col - 1)
    cmpl $-1, %eax # check for failure

    je incr_row_i # jump to incr_row_i if wmove fails

    movq stdscr(%rip), %rax # copy address of stdscr to rax
    movl $'#', %esi # '#' for border
    movq %rax, %rdi # copy address of stdscr to rdi
    call waddch # draw right border 

incr_row_i:
    addl $1, -12(%rbp) # i++

init_left_right_borders:
    movl -12(%rbp), %eax # copy i to eax
    cmpl -8(%rbp), %eax # compare i with row count
    jl left_border # repeat if i is less than  row

    call refresh # refresh the screen to show changes

    movq %rbp, %rsp # set new save point back to save point
    popq %rbp # return to save point
    ret # return from barrier


# ===========================================apple_obst=============================================
apple_obst:
    push %rbp # save the base pointer
    mov %rsp, %rbp # set new save point
	
	subq $64, %rsp # allocate space for local variables	
	movq %rdi, -24(%rbp) # apple_x 
	movq %rsi, -32(%rbp) # apple_y 
	movq %rdx, -40(%rbp) # obstacles_x 
	movq %rcx, -48(%rbp) # obstacles_y 	
	movl %r8d, -52(%rbp) # num_apples 
    movq %r9, -60(%rbp)

    movl $80, -4(%rbp) # col = 80
	movl $24, -8(%rbp) # row = 24 
	movl $0, -16(%rbp) # i = 0 

	jmp apple_spawn_control # jump to apple spawning control loop

spawn_rand_apple_1:
	call rand # generate random number
	movl -8(%rbp), %edx # copy row into edx	
	leal -4(%rdx), %ecx # calculate row - 4 	
	cltd # sign-extend edx for division

	idivl %ecx # divide to scale randomness
	movl -16(%rbp), %eax # copy apple counter i into eax	
	cltq # sign-extend eax to 64 bits

	leaq 0(,%rax,4), %rcx # calculate offset for apple_y[i]	
	movq -32(%rbp), %rax # copy pointer to apple_y
	addq %rcx, %rax # calculate address of apple_y[i]	
	addl $2, %edx # adjust row to ensure placement is within the border
	movl %edx, (%rax) # store apple_y[i]

	call rand # generate random number for apple_x
	movl -4(%rbp), %edx # copy col into edx
	leal -4(%rdx), %ecx # calculate col - 4 
	cltd # sign-extend edx for division

	idivl %ecx # divide to scale randomness
	movl -16(%rbp), %eax # copy apple counter i into eax	
	cltq # sign-extend eax to 64 bits

	leaq 0(,%rax,4), %rcx # calculate offset for apple_x[i]	
	movq -24(%rbp), %rax # copy pointer to apple_x
	addq %rcx, %rax # calculate address of apple_x[i]
	addl $2, %edx # adjust col to ensure placement is within the border
	movl %edx, (%rax) # store apple_x[i]

	addl $1, -16(%rbp) # i++

apple_spawn_control:
	movl -16(%rbp), %eax # copy apple counter i	
	cmpl -52(%rbp), %eax # compare i with num_apples 
	jl spawn_rand_apple_1 # if i is less than num_apples, spawn the next apple

	movl $0, -12(%rbp) # reset i = 0 for obstacles

	jmp forl_num_of_apples_2 # jump to obstacle spawning control loop

obstacles_spawn_control:
	call rand # generate random number
	movl -8(%rbp), %edx # copy row into edx	
	leal -4(%rdx), %ecx # calculate row - 4 	
	cltd # sign-extend edx for division

	idivl %ecx # divide to scale randomness
	movl -12(%rbp), %eax # copy obstacle counter i into eax	
	cltq # sign-extend eax to 64 bits

	leaq 0(,%rax,4), %rcx # calculate offset for obstacles_y[i]	
	movq -48(%rbp), %rax # copy pointer to obstacles_y
	addq %rcx, %rax # calculate address of obstacles_y[i]	
	addl $2, %edx # adjust row to ensure placement is within the border
	movl %edx, (%rax) # store obstacles_y[i]

	call rand # generate random number for obstacles_x
	movl -4(%rbp), %edx # copy col into edx	
	leal -4(%rdx), %ecx # calculate col - 4 for range adjustment	
	cltd # sign-extend edx for division

	idivl %ecx # divide to scale randomness
	movl -12(%rbp), %eax # copy obstacle counter i into eax	
	cltq # sign-extend eax to 64 bits

	leaq 0(,%rax,4), %rcx # calculate offset for obstacles_x[i]	
	movq -40(%rbp), %rax # copy pointer to obstacles_x
	addq %rcx, %rax # calculate address of obstacles_x[i]
	addl $2, %edx # adjust col to ensure placement is within the border
	movl %edx, (%rax) # store obstacles_x[i]

	addl $1, -12(%rbp) # i++

forl_num_of_apples_2:
	movl -12(%rbp), %eax # copy obstacle counter i	
	cmpl -52(%rbp), %eax # compare i with num_apples	
	jl obstacles_spawn_control # if i is less than  num_apples, spawn the next obstacle

exit_barrier_procedure:
    movq %rbp, %rsp # set new save point back to save point
    popq %rbp # return to save point
    ret # return from call 
