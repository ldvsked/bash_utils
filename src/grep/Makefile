CC = gcc
CFLAGS = -std=c11 -Wall -Wextra -Werror -D_GNU_SOURCE

GREP_TARGET = s21_grep
GREP_SOURCES = grep.c

$(GREP_TARGET) : $(GREP_SOURCES)
	$(CC) $(CFLAGS) $(GREP_SOURCES) -o $(GREP_TARGET)

clean:
	rm -rf $(GREP_TARGET)