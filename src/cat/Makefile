CC = gcc
CFLAGS = -std=c11 -Wall -Wextra -Werror

CAT_TARGET = cat
CAT_SOURCES = cat.c

$(CAT_TARGET) : $(CAT_SOURCES)
	$(CC) $(CFLAGS) $(CAT_SOURCES) -o $(CAT_TARGET)

clean:
	rm -rf $(CAT_TARGET)