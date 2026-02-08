ASM = gcc
ASMFLAGS = -no-pie
LIBS = -lncurses

EXEC = snake

all: $(EXEC)

$(EXEC): main.o playfield.o snake.o
	$(ASM) $(ASMFLAGS) main.o playfield.o snake.o $(LIBS) -o $(EXEC) 

main.o: main.s
	$(ASM) -c main.s -o main.o $(ASMFLAGS)

playfield.o: playfield.s
	$(ASM) -c playfield.s -o playfield.o $(ASMFLAGS)

snake.o: snake.s
	$(ASM) -c snake.s -o snake.o $(ASMFLAGS)


clean:
	rm -f $(EXEC) *.o

rebuild: clean all
