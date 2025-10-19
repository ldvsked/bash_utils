#!/bin/bash

S21_CAT="../../cat/s21_cat"

echo "=== Running cat tests ==="

test() {
    local num=$1
    local desc=$2
    local s21_cmd=$3
    local cat_cmd=$4
    local error_test=$5  # 1 - тест с ошибками (только коды возврата), 0 - обычный тест
    
    echo "Test $num: $desc"
    
    # Run commands and capture output AND exit codes
    local s21_output
    s21_output=$(eval "$s21_cmd" 2>&1)
    local s21_exit=$?

    local cat_output  
    cat_output=$(eval "$cat_cmd" 2>&1)
    local cat_exit=$?
    
    # For error tests, only compare exit codes
    if [ "$error_test" = "1" ]; then
        if [ "$s21_exit" -eq "$cat_exit" ]; then
            echo -e "\033[32mPASS\033[0m"
        else
            echo -e "\033[31mFAIL\033[0m"
            echo "Exit codes differ: s21_cat=$s21_exit, cat=$cat_exit"
        fi
    else
        # For normal tests, compare outputs as before
        if diff <(echo "$s21_output") <(echo "$cat_output") > /dev/null; then
            echo -e "\033[32mPASS\033[0m"
        else
            echo -e "\033[31mFAIL\033[0m"
            echo "s21_cat: $s21_output"
            echo "cat:     $cat_output"
        fi
    fi
    echo
}

# Single flags with one file
test 1 "Flag -b one file" "$S21_CAT -b test.txt" "cat -b test.txt" 0
test 2 "Flag -e one file" "$S21_CAT -e test.txt" "cat -e test.txt" 0
test 3 "Flag -s one file" "$S21_CAT -s test.txt" "cat -s test.txt" 0
test 4 "Flag -t one file" "$S21_CAT -t test.txt" "cat -t test.txt" 0
test 5 "Flag -n one file" "$S21_CAT -n test.txt" "cat -n test.txt" 0

# Single flags with two files
test 6 "Flag -b two files" "$S21_CAT -b test.txt test1.txt" "cat -b test.txt test1.txt" 0
test 7 "Flag -n two files" "$S21_CAT -n test.txt test1.txt" "cat -n test.txt test1.txt" 0

# With non-existent file (только коды возврата)
test 8 "Flag -b with non-existent file" "$S21_CAT -b nonexistent.txt" "cat -b nonexistent.txt" 1
test 9 "Flag -n existent + non-existent" "$S21_CAT -n test.txt nonexistent.txt" "cat -n test.txt nonexistent.txt" 1

# With non-existent flag (только коды возврата)
test 10 "Non-existent flag" "$S21_CAT -x test.txt" "cat -x test.txt" 1

# Paired flags
test 11 "Flags -b -e" "$S21_CAT -b -e test.txt" "cat -b -e test.txt" 0
test 12 "Flags -n -s" "$S21_CAT -n -s test.txt" "cat -n -s test.txt" 0
test 13 "Flags -t -e" "$S21_CAT -t -e test.txt" "cat -t -e test.txt" 0

# Three flags
test 14 "Flags -b -e -n" "$S21_CAT -b -e -n test.txt" "cat -b -e -n test.txt" 0
test 15 "Flags -s -t -n" "$S21_CAT -s -t -n test.txt" "cat -s -t -n test.txt" 0

# Four flags
test 16 "Flags -b -e -s -t" "$S21_CAT -b -e -s -t test.txt" "cat -b -e -s -t test.txt" 0

# All flags separately
test 17 "All flags separately" "$S21_CAT -b -e -s -t -n test.txt" "cat -b -e -s -t -n test.txt" 0

# All flags combined
test 18 "All flags combined -bestn" "$S21_CAT -bestn test.txt" "cat -bestn test.txt" 0

# Combination with non-existent file (только коды возврата)
test 19 "Multiple flags with non-existent file" "$S21_CAT -be test.txt nonexistent.txt" "cat -be test.txt nonexistent.txt" 1

# Combination with non-existent flag (только коды возврата)
test 20 "Valid + invalid flags" "$S21_CAT -b -x test.txt" "cat -b -x test.txt" 1

echo "=== Tests completed ==="