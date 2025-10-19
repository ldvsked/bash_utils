#!/bin/bash

S21_GREP="../../grep/s21_grep"

echo "=== Running grep memory leak tests with Valgrind ==="

# Test 1: Basic pattern search (two files)
echo "Test 1: Basic pattern search (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP "hello" test.txt test1.txt
echo

# Test 2: Flag -e with three patterns
echo "Test 2: Flag -e with three patterns"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -e "hello" -e "banana" -e "ha" test.txt
echo

# Test 3: Flag -i ignore case (two files)
echo "Test 3: Flag -i ignore case (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -i "HELLO" test.txt test1.txt
echo

# Test 4: Flag -v invert match (two files)
echo "Test 4: Flag -v invert match (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -v "hello" test.txt test1.txt
echo

# Test 5: Flag -c count matches (two files)
echo "Test 5: Flag -c count matches (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -c "hello" test.txt test1.txt
echo

# Test 6: Flag -c count matches (one file)
echo "Test 6: Flag -c count matches (one file)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -c "hello" test.txt
echo

# Test 7: Flag -l file names only (two files)
echo "Test 7: Flag -l file names only (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -l "h" test.txt test1.txt
echo

# Test 8: Flag -n line numbers (two files)
echo "Test 8: Flag -n line numbers (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -n "hello" test.txt test1.txt
echo

# Test 9: Flag -h no file names (two files)
echo "Test 9: Flag -h no file names (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -h "hello" test.txt test1.txt
echo

# Test 10: Flag -s suppress errors (existing + non-existing)
echo "Test 10: Flag -s suppress errors (existing + non-existing)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -s "hello" test.txt nonexistent.txt
echo

# Test 11: Flag -f patterns from file (two files)
echo "Test 11: Flag -f patterns from file (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -f pattern.txt test.txt test1.txt
echo

# Test 12: Flag -o only matching parts (one file)
echo "Test 12: Flag -o only matching parts (one file)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -o "hello" test.txt
echo

# Test 13: Regex ^ (start of line) (two files)
echo "Test 13: Regex ^ (start of line) (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP "^hello" test.txt test1.txt
echo

# Test 14: Regex $ (end of line) (two files)
echo "Test 14: Regex $ (end of line) (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP "ha$" test.txt test1.txt
echo

# Test 15: Regex . (any character) (two files)
echo "Test 15: Regex . (any character) (two files)"
valgrind --tool=memcheck --leak-check=yes $S21_GREP "h.llo" test.txt test1.txt
echo

# Test 16: Non-existent file
echo "Test 16: Non-existent file"
valgrind --tool=memcheck --leak-check=yes $S21_GREP "hello" nonexistent.txt
echo

# Test 17: Non-existent file with -i
echo "Test 17: Non-existent file with -i"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -i "hello" nonexistent.txt
echo

# Test 18: Non-existent file with -n
echo "Test 18: Non-existent file with -n"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -n "hello" nonexistent.txt
echo

# Test 19: Non-existent pattern file for -f
echo "Test 19: Non-existent pattern file for -f"
valgrind --tool=memcheck --leak-check=yes $S21_GREP -f nonexistent.txt test.txt
echo

# Test 20: Existing + non-existent file
echo "Test 20: Existing + non-existent file"
valgrind --tool=memcheck --leak-check=yes $S21_GREP "hello" test.txt nonexistent.txt
echo

echo "=== Memory leak tests completed ==="