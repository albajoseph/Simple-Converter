#!/bin/bash
FILE="definitions.txt"
echo "Welcome to the Simple converter!"
while true; do
    echo "Select an option"
    echo "0. Type '0' or 'quit' to end program"
    echo "1. Convert units"
    echo "2. Add a definition"
    echo "3. Delete a definition"
    read -p "> " choice
    case $choice in
        0|"quit")
            echo "Goodbye!"
            break
            ;;
        1)
            # Check if file exists and is not empty
            if [[ ! -f "$FILE" ]] || [[ ! -s "$FILE" ]]; then
                echo "Please add a definition first!"
            else
                echo "Type the line number to convert units or '0' to return"
                nl -w1 -s". " "$FILE"
                
                while true; do
                    read -p "> " line_num
                    if [[ "$line_num" == "0" ]]; then
                        break
                    elif [[ "$line_num" =~ ^[0-9]+$ ]]; then
                        lines_count=$(wc -l < "$FILE")
                        if [ "$line_num" -le "$lines_count" ] && [ "$line_num" -gt 0 ]; then
                            # Extract the specific line and split into name and factor
                            line=$(sed "${line_num}!d" "$FILE")
                            read -r name factor <<< "$line"
                            
                            echo "Enter a value to convert:"
                            while true; do
                                read -p "> " val
                                # Regex to check if input is a valid integer or float
                                if [[ "$val" =~ ^-?[0-9]*\.?[0-9]+$ ]]; then
                                    # Perform calculation using bc
                                    result=$(echo "scale=2; $val * $factor" | bc -l)
                                    # Format result to remove leading zero if necessary and show .0
                                    printf "Result: %s\n" "$result"
                                    break 2 # Break out of value loop and conversion loop
                                else
                                    echo "Enter a float or integer value!"
                                fi
                            done
                        else
                            echo "Enter a valid line number!"
                        fi
                    else
                        echo "Enter a valid line number!"
                    fi
                done
            fi
            ;;
        2)
            while true; do
                echo "Enter a definition:"
                read -p "> " definition
                if [[ $definition =~ ^[a-zA-Z_]*[a-zA-Z]+[a-zA-Z_]*_to_[a-zA-Z_]*[a-zA-Z]+[a-zA-Z_]*[[:space:]][0-9]*\.?[0-9]+$ ]]; then
                    echo "$definition" >> "$FILE"
                    break
                else
                    echo "The definition is incorrect!"
                fi
            done
            ;;
        3)
            if [[ ! -f "$FILE" ]] || [[ ! -s "$FILE" ]]; then
                echo "Please add a definition first!"
            else
                echo "Type the line number to delete or '0' to return"
                nl -w1 -s". " "$FILE"
                
                while true; do
                    read -p "> " line_to_delete
                    if [[ "$line_to_delete" == "0" ]]; then
                        break
                    elif [[ "$line_to_delete" =~ ^[0-9]+$ ]]; then
                        lines_count=$(wc -l < "$FILE")
                        if [ "$line_to_delete" -le "$lines_count" ] && [ "$line_to_delete" -gt 0 ]; then
                            sed -i "${line_to_delete}d" "$FILE"
                            break
                        else
                            echo "Enter a valid line number!"
                        fi
                    else
                        echo "Enter a valid line number!"
                    fi
                done
            fi
            ;;
        *)
            echo "Invalid option!"
            ;;
    esac
done
