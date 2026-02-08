.section .data
snake_delay: .int 300
.align 4
score: .string "Your Score was %d\n"
level: .string "You made it to level %d\n"
snake_segment: .string "Snake's Segment: %d\n"
display_score: .string "Score: %d"
display_level: .string "Level: %d"
display_snake_segment: .string	"Snake's Segment: %d"

.section .text
.global main

# ===========================================main============================================
main:
    pushq %rbp # save point
    movq %rsp, %rbp # set new save point
    subq $32, %rsp # make space for variables 

    movl $0, %eax # clear eax 
    call initialize # initialize ncurses and setup game

    movl $0, %eax # clear eax
    call game_loop # start the main game loop

    movq %rbp, %rsp # set new save point back to save point
    popq %rbp # return to save point 
    ret # Return from main

# ==================================initialize=========================================
initialize:
    pushq %rbp # save point
	movq %rsp, %rbp # set new save point

    call initscr # initialize ncurses screen
    movq stdscr(%rip), %rax # copy the adress of stdscr into rax 
	movq %rax, %rdi	# copy the the adress of stdsrc into rdi 
	call wclear # call clear 
    movl $0, %edi # set cursor visibility to 0
    call curs_set # apply cursor visibility setting
    call cbreak # set cbreak mode
    call noecho # disable echo

    movl snake_delay(%rip), %edx # copy the speed of the snake to edx 
	movq stdscr(%rip), %rax	# copy the adress of stdscr to rax 
	movl %edx, %esi	# copy speed of the snake to edx 
	movq %rax, %rdi	# copy the addr of stdscr into rdi 
	call wtimeout # call timeout 
	call start_color 

	# yellow, black 
	movl $0, %edx	
	movl $3, %esi
	movl $1, %edi
	call init_pair

	# red, black 
	movl $0, %edx 
	movl $1, %esi 
	movl $2, %edi 
	call init_pair

	# black, blue 
	movl $4, %edx
	movl $0, %esi
	movl $3, %edi
	call init_pair

	# magenta, black 
	movl $0, %edx
	movl $5, %esi
	movl $4, %edi
	call init_pair

	# red, black 
	movl $0, %edx
	movl $1, %esi
	movl $5, %edi
	call init_pair

	movl $0, %edi # clear edi 
	call time # call time 

	movl %eax, %edi # copy eax to edi 
	call srand # call rand for apples and obstacles 

    movq %rbp, %rsp # set new save point back to save point
    popq %rbp # return to save point 
    ret # Return to initialize 

# ===================================game_loop=========================================
game_loop:
    push %rbp # copy base pointer
    mov %rsp, %rbp # set up stack frame
    subq $4000, %rsp # allocate space on the stack

    movl $11, -8(%rbp) # row = 11
    movl $40, -16(%rbp) # col = 40
    movl $1, -24(%rbp) # move_x_direction = 1
    movl $0, -32(%rbp) # move_y_direction = 0
    movl $3, -40(%rbp) # snake_head = 3
    movl $24, -48(%rbp) # max_row = 24
    movl $80, -56(%rbp) # max_col = 80
    movl $0, -64(%rbp) # eaten_apples = 0
    movl $1, -72(%rbp) # level = 1
    movl $4, -80(%rbp) # num_apples = 4
    movl $1, -88(%rbp) # num_of_obstacles = 1
    movl $0, -96(%rbp) # score_counter = 0
    movl $0, -104(%rbp) # wait_input = 0
    movl $0, -112(%rbp) # i = 0

	 jmp init_snake_position # jump to initialize snake position

horizontal_pos:
    movl -16(%rbp), %eax # get column value
    subl -112(%rbp), %eax # subtract i from column
    movl %eax, %edx # store result in edx
    movl -112(%rbp), %eax # get i value
    cltq # sign extend i to rax
    movl %edx, -12800(%rbp,%rax,4) # store calculated x in snake array
    movl -112(%rbp), %eax # get i value
    cltq # sign extend i to rax
    movl -8(%rbp), %edx # get row value
    movl %edx, -13600(%rbp,%rax,4) # store calculated y in snake array
    addl $1, -112(%rbp) # increment i by 1

init_snake_position:
    movl -112(%rbp), %eax # get i value
    cmpl -40(%rbp), %eax # compare i with snake_head
    jl horizontal_pos # if i is less than snake_head, jump to horizontal_pos

    movl -80(%rbp), %edi # copy num_apples into edi 
    leaq -14400(%rbp), %rcx # load address for apple_x
    leaq -14800(%rbp), %rdx # load address for apple_y
    leaq -15600(%rbp), %rsi # load address for obstacles_x
    leaq -16400(%rbp), %rax # load address for obstacles_y
    movl %edi, %r8d # copy num_apples in r8d
    movq %rax, %rdi # set rdi to point to apple_obst
    call apple_obst # call apple_obst function

    jmp check_inp # jump to check input	

# reposible for movment inputs
case_movements:
    cmpl $'w', -120(%rbp)    
    je up                                   

    cmpl $'s', -120(%rbp)    
    je down              
                     
    cmpl $'d', -120(%rbp)   
    je right                                 

    cmpl $'a', -120(%rbp)    
    je left

    cmpl $'0', -120(%rbp)   
    je exit     
                     
    jmp wait_for_input 

# up movement 
up:
    movl $0, -24(%rbp)	
	movl $-1, -32(%rbp)	
	movl $1, -104(%rbp)	

	jmp	wait_for_input	

# down movement 
down:
	movl $0, -24(%rbp)	
	movl $1, -32(%rbp)	
	movl $1, -104(%rbp)	

	jmp	wait_for_input	

# lwft movement 
left:
	movl $-1, -24(%rbp)	
	movl $0, -32(%rbp)	
	movl $1, -104(%rbp)	

	jmp	wait_for_input	

# right movement 
right:
	movl $1, -24(%rbp)	
	movl $0, -32(%rbp)	
	movl $1, -104(%rbp)

	jmp	wait_for_input	

# prints the score, level, and snake_segment then exit the game 
exit:
	call endwin

	movl -96(%rbp), %eax	
	movl %eax, %esi	
	leaq score(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	movl -72(%rbp), %eax	
	movl %eax, %esi	
	leaq level(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax
	call printf

	movl -40(%rbp), %eax	
	movl %eax, %esi
	leaq snake_segment (%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	jmp	exit_game_loop	

wait_for_input:
    cmpl $0, -104(%rbp) # check if wait_input is 0
    je  bot_barrier_check # if wait_input is 0, jump to bot_barrier_check

    movl -40(%rbp), %eax # load snake_head
    subl $1, %eax # subtract 1 from snake_head
    movl %eax, -17200(%rbp) # store updated snake_head value

    jmp forl_snake # jump to forl_snake

updt_snake_position:
    movl -17200(%rbp), %eax # load updated snake_head
    subl $1, %eax # subtract 1 from snake_head
    cltq # sign-extend to quadword
    movl -12800(%rbp,%rax,4), %edx # load snake body segment data

    movl -17200(%rbp), %eax # load updated snake_head again
    cltq # sign-extend to quadword
    movl %edx, -12800(%rbp,%rax,4) # store the updated segment data

    movl -17200(%rbp), %eax # load updated snake_head again
    subl $1, %eax # subtract 1 from snake_head
    cltq # sign-extend to quadword
    movl -13600(%rbp,%rax,4), %edx # load snake body segment data

    movl -17200(%rbp), %eax # load updated snake_head again
    cltq # sign-extend to quadword
    movl %edx, -13600(%rbp,%rax,4) # store the updated segment data

    subl $1, -17200(%rbp) # i--

forl_snake:
    cmpl $0, -17200(%rbp) # check if snake_head is greater than 0
    jg updt_snake_position # if greater, jump to updt_snake_position

    movl -32(%rbp), %eax # load move_y_direction
    addl %eax, -8(%rbp) # update row position

    movl -24(%rbp), %eax # load move_x_direction
    addl %eax, -16(%rbp) # update column position

# check bot boundries 
bot_barrier_check:
	cmpl $1, -8(%rbp)	
	jg	top_barrier_check

	movl $0, %eax	
	call display_end_message
    
    movl -96(%rbp), %eax	
	movl %eax, %esi	
	leaq score(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	movl -72(%rbp), %eax	
	movl %eax, %esi	
	leaq level(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax
	call printf

	movl -40(%rbp), %eax	
	movl %eax, %esi
	leaq snake_segment (%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	jmp	exit_game_loop	

# check top boundries 
top_barrier_check:
	movl -48(%rbp), %eax	
	subl $1, %eax	

	cmpl %eax, -8(%rbp)	
	jl	left_barrier_check 	

	movl $0, %eax
	call display_end_message

    movl -96(%rbp), %eax	
	movl %eax, %esi	
	leaq score(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	movl -72(%rbp), %eax	
	movl %eax, %esi	
	leaq level(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax
	call printf

	movl -40(%rbp), %eax	
	movl %eax, %esi
	leaq snake_segment (%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	jmp	exit_game_loop	

# check left boundries 
left_barrier_check:
	cmpl $0, -16(%rbp)	
	jg	right_barrier_check 	

	movl $0, %eax	
	call display_end_message	

	movl -96(%rbp), %eax	
	movl %eax, %esi	
	leaq score(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	movl -72(%rbp), %eax	
	movl %eax, %esi	
	leaq level(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax
	call printf

	movl -40(%rbp), %eax	
	movl %eax, %esi
	leaq snake_segment (%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	jmp	exit_game_loop	

# check right boundries 
right_barrier_check:
	movl -56(%rbp), %eax	
	subl $1, %eax	#, _7

	cmpl %eax, -16(%rbp)
	jl	updt_snake_x_position 	

	movl $0, %eax	
	call display_end_message	

	movl -96(%rbp), %eax	
	movl %eax, %esi	
	leaq score(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	movl -72(%rbp), %eax	
	movl %eax, %esi	
	leaq level(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax
	call printf

	movl -40(%rbp), %eax	
	movl %eax, %esi
	leaq snake_segment (%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	jmp	exit_game_loop	

# make sure when the head move the new direction still sets head to 0
updt_snake_x_position:
	movl -16(%rbp), %eax	
	movl %eax, -12800(%rbp)	

	movl -8(%rbp), %eax	
	movl %eax, -13600(%rbp)

	movl $0, -18000(%rbp)
	jmp	forl_apple 	

# checks if the snake eats an apple 
apple_collision:
	movl -18000(%rbp), %eax	
	cltq
	movl -15600(%rbp,%rax,4), %eax	

	cmpl %eax, -8(%rbp)
	jne	incr_apple_i	

	movl -18000(%rbp), %eax	
	cltq
	movl -16400(%rbp,%rax,4), %eax	

	cmpl %eax, -16(%rbp)	
	jne	incr_apple_i

	addl $1, -40(%rbp)	

	movl -18000(%rbp), %eax	
	cltq
	movl $-1, -16400(%rbp,%rax,4)	

	movl -18000(%rbp), %eax	
	cltq
	movl $-1, -15600(%rbp,%rax,4)	

	addl $1, -64(%rbp)	

	movl -72(%rbp), %eax	
	addl %eax, -96(%rbp)	
	
	# when the snake eats an apple it makes a beep 
	# on the example I can't hear a beep when I eat an apple 
	call beep

	movl snake_delay(%rip), %eax    
    movl $98, %ecx                 
    imull %ecx, %eax               
    movl $100, %ecx              
    cltd                           
    idivl %ecx                      
    movl %eax, snake_delay(%rip)  

	movl %eax, snake_delay(%rip)	
	movl snake_delay(%rip), %edx
	movq stdscr(%rip), %rax	
	movl %edx, %esi	
	movq %rax, %rdi	
	call wtimeout	

incr_apple_i:
    addl $1, -18000(%rbp) # increment apple index

forl_apple:
    movl -18000(%rbp), %eax # load apple index counter

    cmpl -80(%rbp), %eax # compare with total number of apples
    jl apple_collision # if there are more apples, check for collision

    movl $0, -18800(%rbp) # reset obstacle index
    jmp forl_obstacles # jump to obstacle collision handling

# check if snake collides with obstackles 
obstacle_collision:
	movl -18800(%rbp), %eax	
	
	movl -14400(%rbp,%rax,4), %eax	

	cmpl %eax, -8(%rbp)	
	jne	incr_obstacles_i

	movl -18800(%rbp), %eax 
	
	movl -14800(%rbp,%rax,4), %eax	

	cmpl %eax, -16(%rbp)	
	jne	incr_obstacles_i	

	movl $0, %eax	
	call display_end_message	

	movl -96(%rbp), %eax	
	movl %eax, %esi	
	leaq score(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	movl -72(%rbp), %eax	
	movl %eax, %esi	
	leaq level(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax
	call printf

	movl -40(%rbp), %eax	
	movl %eax, %esi
	leaq snake_segment (%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	jmp	exit_game_loop	

incr_obstacles_i:
	addl $1, -18800(%rbp)	

forl_obstacles:
	movl -18800(%rbp), %eax

	cmpl -88(%rbp), %eax	
	jl	obstacle_collision	

	movl $1, -19600(%rbp)
	jmp	forl_snake_head


# cheack if the snake collides with itself 
snake_body_collision:
	movl -12800(%rbp), %edx	
	movl -19600(%rbp), %eax	
	cltq
	movl -12800(%rbp,%rax,4), %eax	

	cmpl %eax, %edx	
	jne	incr_snake_head_i	

	movl -13600(%rbp), %edx	

	movl -19600(%rbp), %eax	
	cltq
	movl -13600(%rbp,%rax,4), %eax	

	cmpl	%eax, %edx	
	jne	incr_snake_head_i	

	movl $0, %eax	
	call display_end_message	

	movl -96(%rbp), %eax	
	movl %eax, %esi	
	leaq score(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	movl -72(%rbp), %eax	
	movl %eax, %esi	
	leaq level(%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax
	call printf

	movl -40(%rbp), %eax	
	movl %eax, %esi
	leaq snake_segment (%rip), %rax	
	movq %rax, %rdi	
	movl $0, %eax	
	call printf

	jmp	exit_game_loop	

incr_snake_head_i:	
    addl $1, -19600(%rbp) # i++

forl_snake_head:	
    movl -19600(%rbp), %eax # load snake head index into %eax	
    
    cmpl -40(%rbp), %eax # compare snake head index with max snake length	
    jl snake_body_collision # if index is less, jump to snake_body_collision	

    movl -64(%rbp), %eax # load snake head x position into %eax	

    cmpl -80(%rbp), %eax # compare with screen width	
    jne clear # if not equal, jump to clear	

    addl $1, -72(%rbp) # increment snake body length by 1	
    movl -72(%rbp), %eax # load current snake length into %eax	
    addl $3, %eax # add 3 to snake length to grow	
    movl %eax, -80(%rbp) # store new snake length	

    movl -72(%rbp), %eax # load new snake length into %eax	
    movl %eax, -88(%rbp) # store new snake segment's x position	

    movl -80(%rbp), %edi # copy num_apples into edi 	
    leaq -14400(%rbp), %rcx # load address of apples x into %rcx	
    leaq -14800(%rbp), %rdx # load address of obstacles x into %rdx	
    leaq -15600(%rbp), %rsi # load address of apples y position into %rsi	
    leaq -16400(%rbp), %rax # load address of obstacles y position into %rax	
    movl %edi, %r8d # move snake length into %r8d	
    movq %rax, %rdi # move address of obstacles y position into %rdi	
    call apple_obst # call apple_obst 

    movl $0, -64(%rbp) # copy 0 to eaten apples(reset eaten apples to 0)

# call clear, and display the headers: score, level, and sanke's segment 
clear:
	movq stdscr(%rip), %rax	
	movq %rax, %rdi	
	call wclear

	movl $0, %eax	
	call barrier
	
	# colro text magenta 
	movq stdscr(%rip), %rax
	movl $0, %edx
	movl $1024, %esi	
	movq %rax, %rdi	
	call wattr_on	

	movl -96(%rbp), %eax
	movl %eax, %ecx	
	leaq display_score(%rip), %rax	
	movq %rax, %rdx	
	movl $32, %esi	
	movl $0, %edi	
	movl $0, %eax	
	call mvprintw	

	movl -72(%rbp), %eax	
	movl %eax, %ecx	
	leaq display_level(%rip), %rax	
	movq %rax, %rdx	
	movl $0, %esi	
	movl $0, %edi	
	movl $0, %eax	
	call mvprintw

	movl -40(%rbp), %eax	
	movl %eax, %ecx	
	leaq display_snake_segment(%rip), %rax
	movq %rax, %rdx	
	movl $61, %esi	
	movl $0, %edi	
	movl $0, %eax	
	call mvprintw

	# turn off color 
	movq stdscr(%rip), %rax	
	movl $0, %edx	
	movl $1024, %esi	
	movq %rax, %rdi	
	call wattr_off

	movl $0, -20400(%rbp)	

	jmp	forl_num_of_apples

# draw apples 
draw_apples:
	# color apples red 
	movq stdscr(%rip), %rax	
	movl $0, %edx	
	movl $512, %esi	
	movq %rax, %rdi	
	call wattr_on	

	movl -20400(%rbp), %eax
	cltq
	movl -16400(%rbp,%rax,4), %edx
	movl -20400(%rbp), %eax	
	cltq
	movl -15600(%rbp,%rax,4), %ecx
	movq stdscr(%rip), %rax	
	movl %ecx, %esi	
	movq %rax, %rdi	
	call wmove

	cmpl $-1, %eax	
	je incr_num_of_apple_i	

	movq stdscr(%rip), %rax
	movl $'@', %esi	
	movq %rax, %rdi	
	call waddch

incr_num_of_apple_i:
	# turn off color 
	movq stdscr(%rip), %rax	
	movl $0, %edx
	movl $512, %esi	
	movq %rax, %rdi	
	call wattr_off

	addl $1, -20400(%rbp)	

forl_num_of_apples:
	movl -20400(%rbp), %eax	

	cmpl -80(%rbp), %eax	
	jl draw_apples

	movl $0, -20800(%rbp)	
	jmp	forl_num_of_obstacles	

# draws the obstacles 
draw_obstacles:
	# color obstacles highleted blue 
	movq stdscr(%rip), %rax	
	movl $0, %edx
	movl $768, %esi	
	movq %rax, %rdi	
	call wattr_on

	movl -20800(%rbp), %eax	
	cltq
	movl -14800(%rbp,%rax,4), %edx	
	movl -20800(%rbp), %eax	
	cltq
	movl -14400(%rbp,%rax,4), %ecx	
	movq stdscr(%rip), %rax	
	movl %ecx, %esi	
	movq %rax, %rdi	
	call wmove

	cmpl $-1, %eax
	je incr_num_of_obstacles_i		

	movq stdscr(%rip), %rax	
	movl $'X', %esi	
	movq %rax, %rdi	
	call waddch

incr_num_of_obstacles_i:
	# turn off color 
	movq stdscr(%rip), %rax	
	movl $0, %edx	
	movl $768, %esi	
	movq %rax, %rdi	
	call wattr_off
	
	addl $1, -20800(%rbp)	

forl_num_of_obstacles:
	movl -20800(%rbp), %eax	

	cmpl -88(%rbp), %eax	
	jl	draw_obstacles	

	movl $0, -21600(%rbp)	#, i
	jmp	forl_draw_snake	

# draw the snake head 
draw_snake:
	cmpl $0, -21600(%rbp)	
	jne	draw_snake_tail 	

	# color the snake yellow 
	movq stdscr(%rip), %rax	
	movl $0, %edx	
	movl $256, %esi	
	movq %rax, %rdi	
	call wattr_on

	movl -21600(%rbp), %eax	
	cltq
	movl -12800(%rbp,%rax,4), %edx	
	movl -21600(%rbp), %eax	
	cltq
	movl -13600(%rbp,%rax,4), %ecx	
	movq stdscr(%rip), %rax	
	movl %ecx, %esi	
	movq %rax, %rdi	
	call wmove	

	cmpl $-1, %eax
	je incr_snake_head_i2	

	movq stdscr(%rip), %rax
	movl $'O', %esi	
	movq %rax, %rdi	
	call waddch

incr_snake_head_i2:
	# turn off color 
	movq stdscr(%rip), %rax
	movl $0, %edx	
	movl $256, %esi	
	movq %rax, %rdi	
	call wattr_off

	jmp	incr_snake_head_i4

# draw the tail of the snake 
draw_snake_tail:
	# color the snak etail yellow
	movq stdscr(%rip), %rax	
	movl $0, %edx
	movl $256, %esi	
	movq %rax, %rdi	
	call wattr_on

	movl -21600(%rbp), %eax	
	cltq
	movl -12800(%rbp,%rax,4), %edx	
	movl -21600(%rbp), %eax	
	cltq
	movl -13600(%rbp,%rax,4), %ecx
	movq stdscr(%rip), %rax	
	movl %ecx, %esi	
	movq %rax, %rdi	
	call wmove

	cmpl $-1, %eax	
	je	incr_snake_head_i3	

	movq stdscr(%rip), %rax	
	movl $'*', %esi	
	movq %rax, %rdi	
	call waddch

incr_snake_head_i3:
	# turn off color 
	movq stdscr(%rip), %rax	
	movl $0, %edx
	movl $256, %esi	
	movq %rax, %rdi	
	call wattr_off

incr_snake_head_i4:
	addl $1, -21600(%rbp) # increment snake head index by 1	

forl_draw_snake:
    movl -21600(%rbp), %eax # load snake head index into %eax	

    cmpl -40(%rbp), %eax # compare snake head index with max snake length	
    jl draw_snake # if less, jump to draw snake	

    movq stdscr(%rip), %rax # load stdscr into %rax	
    movq %rax, %rdi # copy stdscr to %di	
    call wrefresh # refresh screen	

check_inp:
    movq stdscr(%rip), %rax # load stdscr into %rax	
    movq %rax, %rdi # copy stdscr to rdi	
    call wgetch # wait for user input	
    movl %eax, -120(%rbp) # copy user input in rbp	

    cmpl $'0', -120(%rbp) # compare 0
    jne case_movements # if not '0', jump to case movements	

exit_game_loop:
	# beep 3 times before exiting the game 
	call beep
	call beep
	call beep

    movq %rbp, %rsp # set new save point back to save point
    popq %rbp # return to save point 
    ret # Return to wehre it was called 
