#!/bin/bash

S21_GREP="../../grep/s21_grep"

echo "=== Running grep tests ==="

test() {
    local num=$1
    local desc=$2
    local s21_cmd=$3
    local grep_cmd=$4
    local error_test=$5  # 1 - тест с ошибками (только коды возврата), 0 - обычный тест
    
    echo "Test $num: $desc"
    
    # Run commands and capture output AND exit codes
    local s21_output
    s21_output=$(eval "$s21_cmd" 2>&1)
    local s21_exit=$?
    
    local grep_output
    grep_output=$(eval "$grep_cmd" 2>&1)
    local grep_exit=$?
    
    # For error tests, only compare exit codes
    if [ "$error_test" = "1" ]; then
        if [ "$s21_exit" -eq "$grep_exit" ]; then
            echo -e "\033[32mPASS\033[0m"
        else
            echo -e "\033[31mFAIL\033[0m"
            echo "Exit codes differ: s21_grep=$s21_exit, grep=$grep_exit"
            echo "s21_grep output: $s21_output"
            echo "grep output: $grep_output"
        fi
    else
        # For normal tests, compare outputs as before
        if diff <(echo "$s21_output") <(echo "$grep_output") > /dev/null; then
            echo -e "\033[32mPASS\033[0m"
        else
            echo -e "\033[31mFAIL\033[0m"
            echo "s21_grep: $s21_output"
            echo "grep:     $grep_output"
        fi
    fi
    echo
}

# Базовый поиск с шаблоном (два файла)
test 1 "Basic pattern search (two files)" "$S21_GREP \"hello\" test.txt test1.txt" "grep \"hello\" test.txt test1.txt" 0

# Флаг -e с тремя паттернами
test 2 "Flag -e with three patterns" "$S21_GREP -e \"hello\" -e \"banana\" -e \"ha\" test.txt" "grep -e \"hello\" -e \"banana\" -e \"ha\" test.txt" 0

# Флаг -i (игнорирование регистра) - два файла
test 3 "Flag -i ignore case (two files)" "$S21_GREP -i \"HELLO\" test.txt test1.txt" "grep -i \"HELLO\" test.txt test1.txt" 0

# Флаг -v (инвертирование поиска) - два файла
test 4 "Flag -v invert match (two files)" "$S21_GREP -v \"hello\" test.txt test1.txt" "grep -v \"hello\" test.txt test1.txt" 0

# Флаг -c (только количество совпадений) - два файла
test 5 "Flag -c count matches (two files)" "$S21_GREP -c \"hello\" test.txt test1.txt" "grep -c \"hello\" test.txt test1.txt" 0

# Флаг -c (только количество совпадений) - один файл
test 6 "Flag -c count matches (one file)" "$S21_GREP -c \"hello\" test.txt" "grep -c \"hello\" test.txt" 0

# Флаг -l (только имена файлов) - два файла
test 7 "Flag -l file names only (two files)" "$S21_GREP -l \"h\" test.txt test1.txt" "grep -l \"h\" test.txt test1.txt" 0

# Флаг -n (номера строк) - два файла
test 8 "Flag -n line numbers (two files)" "$S21_GREP -n \"hello\" test.txt test1.txt" "grep -n \"hello\" test.txt test1.txt" 0

# Флаг -h (без имен файлов) - два файла
test 9 "Flag -h no file names (two files)" "$S21_GREP -h \"hello\" test.txt test1.txt" "grep -h \"hello\" test.txt test1.txt" 0

# Флаг -s (подавление ошибок) - существующий + несуществующий файл (только коды возврата)
test 10 "Flag -s suppress errors (existing + non-existing)" "$S21_GREP -s \"hello\" test.txt nonexistent.txt" "grep -s \"hello\" test.txt nonexistent.txt" 1

# Флаг -f (шаблоны из файла) - два файла
test 11 "Flag -f patterns from file (two files)" "$S21_GREP -f pattern.txt test.txt test1.txt" "grep -f pattern.txt test.txt test1.txt" 0

# Флаг -o (только совпадающие части) - один файл
test 12 "Flag -o only matching parts (one file)" "$S21_GREP -o \"hello\" test.txt" "grep -o \"hello\" test.txt" 0

# Регулярные выражения - начало строки ^ - два файла
test 13 "Regex ^ (start of line) (two files)" "$S21_GREP \"^hello\" test.txt test1.txt" "grep \"^hello\" test.txt test1.txt" 0

# Регулярные выражения - конец строки $ - два файла
test 14 "Regex $ (end of line) (two files)" "$S21_GREP \"ha$\" test.txt test1.txt" "grep \"ha$\" test.txt test1.txt" 0

# Регулярные выражения - любой символ . - два файла
test 15 "Regex . (any character) (two files)" "$S21_GREP \"h.llo\" test.txt test1.txt" "grep \"h.llo\" test.txt test1.txt" 0

# Несуществующий файл (только коды возврата)
test 16 "Non-existent file" "$S21_GREP \"hello\" nonexistent.txt" "grep \"hello\" nonexistent.txt" 1

# Несуществующий файл с флагом -i (только коды возврата)
test 17 "Non-existent file with -i" "$S21_GREP -i \"hello\" nonexistent.txt" "grep -i \"hello\" nonexistent.txt" 1

# Несуществующий файл с флагом -n (только коды возврата)
test 18 "Non-existent file with -n" "$S21_GREP -n \"hello\" nonexistent.txt" "grep -n \"hello\" nonexistent.txt" 1

# Несуществующий файл для -f (только коды возврата)
test 19 "Non-existent pattern file for -f" "$S21_GREP -f nonexistent.txt test.txt" "grep -f nonexistent.txt test.txt" 1

# Существующий + несуществующий файл (только коды возврата)
test 20 "Existing + non-existent file" "$S21_GREP \"hello\" test.txt nonexistent.txt" "grep \"hello\" test.txt nonexistent.txt" 1

echo "=== Tests completed ==="