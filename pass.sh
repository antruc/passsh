#!/bin/bash

# Generate passwords and pin codes
version=2.0.0

password_length=""
pin_length=""

echo_usage() {
    echo "Usage: pass.sh -p [length] -c [length]
    
Options:
    -p [length]    Generate random password
    -c [length]    Generate random pin code
    -h             Prints usage and exits
    -v             Prints version and exits"
}

# Print a random password of $password_length characters.
generate_password() {
    # strings: keep only printable text from the random bytes
    # grep -o: emit each allowed character on its own line
    # head:    so N lines = N characters; its exit also stops the endless
    #          read from /dev/urandom
    # tr:      join the lines back together; echo adds the final newline
    strings /dev/urandom |
    grep -o "[[:alnum:]!$%&/()=?@_-]" |
    head -n $password_length |
    tr -d "\n"; echo
}

# Print a random pin of $pin_length digits. Same pipeline, digits only.
generate_pin() {
    strings /dev/urandom |
    grep -o '[0-9]' |
    head -n $pin_length |
    tr -d '\n'; echo
}

# Leading ":" silences getopts' own error messages.
# "p:" and "c:" require an argument; "h" and "v" take none.
# Options run in the order given, so -p and -c can be combined.
while getopts ':p:c:hv' OPTION; do
    case "$OPTION" in
        p)
            # Digits only. An invalid value does not abort: parsing continues.
            if [[ ${OPTARG} =~ ^[0-9]+$ ]]; then
                password_length="${OPTARG}"
                generate_password 
            else
                echo "Error: argument must be a number"
            fi
        ;;
        c)
            if [[ ${OPTARG} =~ ^[0-9]+$ ]]; then
                pin_length="${OPTARG}"
                generate_pin 
            else
                echo "Error: argument must be a number"
            fi
        ;;
        h)
            echo_usage
            # -h is meant to be used alone: extra arguments are an error.
            if [ "$#" -ne 1 ]; then
                exit 1
            fi
        ;;
        v)
            echo $version
            # Same rule as -h.
            if [ "$#" -ne 1 ]; then
                exit 1
            fi
        ;;
        # Unquoted "?" is a glob for any single character, so this catches
        # both unknown options ("?") and missing arguments (":").
        ?)
            echo_usage
            exit 1
        ;;
    esac
done

# OPTIND still at 1 means getopts parsed no options: show the help.
if [ $OPTIND -eq 1 ]; then
    echo_usage
fi
