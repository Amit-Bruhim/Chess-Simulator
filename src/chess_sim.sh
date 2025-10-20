#!/bin/bash

# global vars
metadata=""
uci_moves=()
total_moves=0
move_number=0
user_request=""
initial_board=(
        "  a b c d e f g h"
        "8 r n b q k b n r 8"
        "7 p p p p p p p p 7"
        "6 . . . . . . . . 6"
        "5 . . . . . . . . 5"
        "4 . . . . . . . . 4"
        "3 . . . . . . . . 3"
        "2 P P P P P P P P 2"
        "1 R N B Q K B N R 1"
        "  a b c d e f g h"
    )

board=()

# strings
EXIT_STRING="\e[32mExiting.\e[0m"
END_OF_GAME="\e[32mEnd of game.\e[0m"
OUT_OF_MOVES_STRING="\e[31mNo more moves available.\e[0m"
METADATA_STRING="\e[32mMetadata from PGN file:\e[0m"
MOVE_NUMNBER_STRING_FORMAT="\e[32mMove {move_number}/{total_moves}\e[0m"
MOVE_NUMNBER_STRING_WITH_TOTAL=""
MOVE_NUMNBER_STRINGL=""
NEXT_REQUEST_STRING="\e[32mPress 'd' to move forward, 'a' to move back, 'w' to go to the start, 's' to go to the end, 'q' to quit:\e[0m"

# validate that the PGN file exist
validate_input_exist(){
    local input="$1"
    if ! [ -f "$input" ]; then
        echo -e "\e[31mFile does not exist: $input\e[0m"
        exit 1
    fi
}

# return the metadata
get_metadata(){
    # create variables
    local input="$1"
    local metadata=""

    # iterate over the lines in the input file
    while read line; do
        if [ -z "$line" ]; then
            break
        fi
        # concat the lines
        metadata="$metadata$line"$'\n'
    done <$input
    echo -e "$metadata"
}

# return the moves from the PGN file
get_pgn_moves(){
    # create variables
    local input="$1"
    local moves=""
    local new_lines_amount=0

    # iterate over the lines in the input file
    while read line; do
        # handle empty line
        if [ -z "$line" ]; then
            ((new_lines_amount++))
            continue
        fi
        # concat the lines
        if [ "$new_lines_amount" = 1 ]; then
            moves="$moves$line"$'\n'
        fi
    done <$input
    echo "$moves"
}

# convert the moves from pgn to uci
get_uci_moves(){
    local pgn_moves="$1"
    local uci_moves=$(python3 parse_moves.py "$pgn_moves")
    read -a array <<< "$uci_moves"
    echo "${array[@]}"
}

# run the game
run(){
    # init amount of moves
    total_moves=${#uci_moves[@]} 
    # update move number
    MOVE_NUMNBER_STRING_WITH_TOTAL="${MOVE_NUMNBER_STRING_FORMAT//\{total_moves\}/$total_moves}"
    # init the board
    init_board
    # print metadata
    print_metadata
    # update and print move number
    MOVE_NUMNBER_STRING="$MOVE_NUMNBER_STRING_WITH_TOTAL"
    MOVE_NUMNBER_STRING="${MOVE_NUMNBER_STRING//\{move_number\}/$move_number}"
    echo -e "$MOVE_NUMNBER_STRING"
    # print board
    print_board
    # start the game
    play
}

# print the board and wait for a new command
play(){
    while true; do
        # take request
        take_request
    done
}

# take next request from the user
take_request(){
    # print next request message and take the next request from the user
    echo -n -e "$NEXT_REQUEST_STRING " 
    read user_request            

    # select the requird request
    case "$user_request" in
        d)
        # move one step forward
        move_forward
        ;;

        a)
        # move one step backward
        move_back
        ;;

        w)
        # init the board
        go_to_the_start
        ;;

        s)
        # watch the end of the game
        go_to_the_end
        ;;

        q)
        # finish the program
        quit
        ;;

        *)
        # invalid request
        invalid_command "$user_request"
        ;;
    esac
}

# function that handle unknown commands
invalid_command(){
    key=$1
    echo -e "\e[31mInvalid key pressed: $key\e[0m"
}

# function that stops the program
quit(){
    echo -e "$EXIT_STRING"
    echo -e "$END_OF_GAME"
    exit
}

# function that jump to the end of the game
go_to_the_end(){
    move_forward_n_steps "$((total_moves - move_number))"
    # update and print move number
    MOVE_NUMNBER_STRING="$MOVE_NUMNBER_STRING_WITH_TOTAL"
    MOVE_NUMNBER_STRING="${MOVE_NUMNBER_STRING//\{move_number\}/$move_number}"
    echo -e "$MOVE_NUMNBER_STRING"
    # print the board
    print_board
}

# function that init the board
go_to_the_start(){
    init_board
    # update and print move number
    MOVE_NUMNBER_STRING="$MOVE_NUMNBER_STRING_WITH_TOTAL"
    MOVE_NUMNBER_STRING="${MOVE_NUMNBER_STRING//\{move_number\}/$move_number}"
    echo -e "$MOVE_NUMNBER_STRING"
    # print the board
    print_board
}

# function that moves one step forward
move_forward(){
    # check if there are more moves avaliable
    if [ "$move_number" -eq "$total_moves" ]; then

        echo -e "$OUT_OF_MOVES_STRING"
        return
    fi
    
    # move one step forward
    move_forward_one_step
    # update and print move number
    MOVE_NUMNBER_STRING="$MOVE_NUMNBER_STRING_WITH_TOTAL"
    MOVE_NUMNBER_STRING="${MOVE_NUMNBER_STRING//\{move_number\}/$move_number}"
    echo -e "$MOVE_NUMNBER_STRING"
    # print the board
    print_board
}

# function that moves one step backward
move_back(){
    # keep the current move number
    local current_move="$move_number"
    # init the board
    init_board
    # step forward one step before the current step
    move_forward_n_steps "$((current_move - 1))"
    # update and print move number
    MOVE_NUMNBER_STRING="$MOVE_NUMNBER_STRING_WITH_TOTAL"
    MOVE_NUMNBER_STRING="${MOVE_NUMNBER_STRING//\{move_number\}/$move_number}"
    echo -e "$MOVE_NUMNBER_STRING"
    # print the board
    print_board
}

# function that initialize the board
init_board(){
    # init move number
    move_number=0
    #init board
    board=("${initial_board[@]}")

}

# function that gets an arg n and move forward n steps
move_forward_n_steps(){
    local n=$1
    for ((i=0; i<n; i++)); do
        move_forward_one_step
    done
}

# function that move forward one step
move_forward_one_step(){
    # check that there are avaliable moves
    if [ move_number = total_moves ]; then
        return
    fi

    # increment the move and get it
    ((move_number++))
    move=$(get_move)
    # calculate the positions on the board
    first_position=$(calculate_position "${move:0:2}")
    second_position=$(calculate_position "${move:2:2}")
    # apply the move
    apply_move "$first_position" "$second_position"
    # handle promotion
    if [ ${#move} -eq 5 ]; then
        handle_promotion "$second_position" "${move:4:1}"
    fi
}

# function that handles promotion cases
handle_promotion(){
    # create variables
    local second_position=$1
    local char=$2
    read row2 col2 <<< "$second_position"

    # if the pawn is white - change the char to uppercase
    if [ $row2 -eq 1 ];then
        local letter_ascii_value=$(printf "%d" "'$char")
        letter_ascii_value=$((letter_ascii_value - 32))
        char=$(printf "\x$(printf %x "$letter_ascii_value")")
    fi
    # promote
    board[$row2]="${board[$row2]:0:col2}$char${board[$row2]:col2+1}"
}

# function that gets a move as 2 positions and apply the move on the board
apply_move(){
    # get the positions
    local first_position=$1
    local second_position=$2
    read row1 col1 <<< "$first_position"
    read row2 col2 <<< "$second_position"
    # apply the move on the board
    local temp_char="${board[$row1]:col1:1}"
    board[$row1]="${board[$row1]:0:col1}.${board[$row1]:col1+1}"
    board[$row2]="${board[$row2]:0:col2}$temp_char${board[$row2]:col2+1}"
}

# calculate the place in the board that match the position
calculate_position(){
    # get the position
    local input=$1
    local letter="${input:0:1}"
    local digit="${input:1:1}"
    # get the ascii values for the chars
    local letter_ascii_value=$(printf "%d" "'$letter")
    local digit_ascii_value=$(printf "%d" "'$digit")
    local a_ascii_value=$(printf "%d" "'a")
    local zero_ascii_value=$(printf "%d" "'0")
    # calculate and return the right place on the board 
    local column=$((2 + (letter_ascii_value - a_ascii_value)*2))
    local row=$((1 + 8 - (digit_ascii_value - zero_ascii_value)))
    echo "$row $column"
}

# return the current move
get_move(){
    echo "${uci_moves[(($move_number-1))]}"
}

# print metadata
print_metadata(){
    echo -e "$METADATA_STRING"
    echo "$metadata"
}

# print the current board to the screen
print_board(){
    for row in "${board[@]}"; do
        echo "$row"
    done    
}

# script starts here
file="$1"
# validate the input file exist
validate_input_exist "$file"
# get the meta data
metadata=$(get_metadata "$file")
# get the moves as PGN
pgn_moves=$(get_pgn_moves "$file")
# get the moves as UCI
uci_moves=($(get_uci_moves "$pgn_moves"))
# start the game
run
