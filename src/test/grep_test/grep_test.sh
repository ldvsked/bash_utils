#!/bin/bash

GREP="../../grep/grep"

echo "=== Running grep tests ==="

test() {
    local num=$1
    local desc=$2
    local cmd=$3
    local grep_orig_cmd=$4
    local error_test=$5  # 1 - тест с ошибками (только коды возврата), 0 - обычный тест
    
    echo "Test $num: $desc"
    
    # Run commands and capture output AND exit codes
    local output
    output=$(eval "$cmd" 2>&1)
    local exit=$?
    
    local grep_output
    grep_output=$(eval "$grep_orig_cmd" 2>&1)
    local grep_exit=$?
    
    # For error tests, only compare exit codes
    if [ "$error_test" = "1" ]; then
        if [ "$exit" -eq "$grep_exit" ]; then
            echo -e "\033[32mPASS\033[0m"
        else
            echo -e "\033[31mFAIL\033[0m"
            echo "Exit codes differ: grep=$exit, grep_orig=$grep_exit"
            echo "grep output: $output"
            echo "grep_orig output: $grep_output"
        fi
    else
        # For normal tests, compare outputs as before
        if diff <(echo "$output") <(echo "$grep_output") > /dev/null; then
            echo -e "\033[32mPASS\033[0m"
        else
            echo -e "\033[31mFAIL\033[0m"
            echo "grep: $output"
            echo "grep_orig:     $grep_output"
        fi
    fi
    echo
}

# Базовый поиск с шаблоном (два файла)
test 1 "Basic pattern search (two files)" "$GREP \"hello\" test.txt test1.txt" "grep \"hello\" test.txt test1.txt" 0

# Флаг -e с тремя паттернами
test 2 "Flag -e with three patterns" "$GREP -e \"hello\" -e \"banana\" -e \"ha\" test.txt" "grep -e \"hello\" -e \"banana\" -e \"ha\" test.txt" 0

# Флаг -i (игнорирование регистра) - два файла
test 3 "Flag -i ignore case (two files)" "$GREP -i \"HELLO\" test.txt test1.txt" "grep -i \"HELLO\" test.txt test1.txt" 0

# Флаг -v (инвертирование поиска) - два файла
test 4 "Flag -v invert match (two files)" "$GREP -v \"hello\" test.txt test1.txt" "grep -v \"hello\" test.txt test1.txt" 0

# Флаг -c (только количество совпадений) - два файла
test 5 "Flag -c count matches (two files)" "$GREP -c \"hello\" test.txt test1.txt" "grep -c \"hello\" test.txt test1.txt" 0

# Флаг -c (только количество совпадений) - один файл
test 6 "Flag -c count matches (one file)" "$GREP -c \"hello\" test.txt" "grep -c \"hello\" test.txt" 0

# Флаг -l (только имена файлов) - два файла
test 7 "Flag -l file names only (two files)" "$GREP -l \"h\" test.txt test1.txt" "grep -l \"h\" test.txt test1.txt" 0

# Флаг -n (номера строк) - два файла
test 8 "Flag -n line numbers (two files)" "$GREP -n \"hello\" test.txt test1.txt" "grep -n \"hello\" test.txt test1.txt" 0

# Флаг -h