#!/bin/bash

set -e

# Function to display a separator
print_separator() {
  echo "-----------------------------------------"
}

# Welcome message
echo "Hello, my name is Tung"

# Display current date and time
echo "Today is: $(date)"

# Grep command example
echo "This is my testing string" | grep "my testing"

# Conditional statement
ADULT_AGE=18
MY_AGE=28
if [ $MY_AGE -gt $ADULT_AGE ]; then
  echo "You are an adult!"
else
  echo "You are under $ADULT_AGE!"
fi

# Loop through working days
WORKING_DAYS=("Mon" "Tue" "Wed" "Thu" "Fri")
echo "You have to work on these days:"
for day in "${WORKING_DAYS[@]}"; do
  echo "$day"
done
echo "Done! It's time to take rest!"
print_separator

# User input and case statement
echo "Enter a fruit name: "
# Simulating user input
fruit="orange"

case $fruit in
"apple") echo "You entered apple 🍎" ;;
"banana") echo "You entered banana 🍌" ;;
"orange") echo "You entered orange 🍊" ;;
"mango") echo "You entered mango 🥭" ;;
*) echo "You entered an unknown fruit." ;;
esac

# JSON parsing
json_file=$(cat data/example.json)
user_age=$(jq '.age' <<<"$json_file")
echo "The user's age is $user_age"
print_separator

# Grep examples
grep "grep" data/grep_example.txt
grep --color "to" data/grep_example.txt
grep -i "it" data/grep_example.txt
grep -c "the" data/grep_example.txt
grep -v "the" data/grep_example.txt

# Regular expressions in grep
grep ^T data/grep_example.txt # Lines starting with T
grep t$ data/grep_example.txt # Lines that end with the letter 't'
grep --help                   # Get help with more grep options
print_separator

# Sed examples
# sed reads text line by line and applies an edit to it.

# s/old/new/ replaces the first match on each line and prints the result.
# The file itself does not change.
sed 's/grep_example.txt/filename/' data/grep_example.txt

# g replaces every match on a line, not only the first
echo "a-b-c" | sed 's/-/+/g'

# Print only lines 1 to 3
sed -n '1,3p' data/grep_example.txt

# Delete empty lines
sed '/^$/d' data/grep_example.txt

# -i edits the file in place. Try it on a copy, so the original stays as it is.
sed_copy="$(mktemp)"
cp data/grep_example.txt "$sed_copy"
sed -i 's/grep/search/g' "$sed_copy"
grep -c "search" "$sed_copy"
rm -f "$sed_copy"
print_separator

# Regex examples (grep -E understands extended regular expressions)
log_lines='10.0.0.1 GET /health 200
10.0.0.2 POST /login 401
10.0.0.3 GET /orders 503
admin@example.com signed in'

# [0-9]+ is one or more digits, \. is a real dot
echo "$log_lines" | grep -E '^([0-9]+\.){3}[0-9]+ '

# 4 or 5 followed by two digits at the end of a line: client and server errors
echo "$log_lines" | grep -E ' [45][0-9]{2}$'

# -o prints only the part that matches: here, email addresses
echo "$log_lines" | grep -oE '[[:alnum:]._-]+@[[:alnum:].-]+\.[a-z]+'

# Alternatives with |
echo "$log_lines" | grep -E 'GET|POST'

# Capture groups with sed -E: \1 is the method, \2 the path
echo "$log_lines" | sed -nE 's/.* (GET|POST) ([^ ]+) .*/\2 was requested with \1/p'
print_separator
