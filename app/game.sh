#!/usr/bin/env bash
set -euo pipefail

## constants
SCRIPT_DIR="$(dirname "$0")"
ID_CARD_FILE="$SCRIPT_DIR/ID_card.txt"
SCORE_FILE="$SCRIPT_DIR/scores.txt"
COOKIE="$SCRIPT_DIR/cookie.txt"
USERNAME=""
PASSWORD=""
PRAISES=( "Perfect!" "Awesome!" "You are a genius!" "Wow!" "Wonderful!" )
RANDOM=4096

## total score
TOTAL_SCORE=0

function displayRandomPraise() {
    idx=$((RANDOM % 5))
    echo "${PRAISES[$idx]}"
}

function getJsonProp() {
    echo "$1" | grep -o "\"$2\": \"[^\"]*\"" | cut -d ':' -f2 | tr -d '"' | xargs
}

function login() {
    curl -o "$ID_CARD_FILE" -X GET http://127.0.0.1:8000/download/file.txt --silent
    ## the server output looks something like: '{"username": "the_username", "password": "the_password"}'
    USERNAME=$(getJsonProp "$(cat "$ID_CARD_FILE")" "username")
    PASSWORD=$(getJsonProp "$(cat "$ID_CARD_FILE")" "password")

    loginResponse=$(curl -X GET http://127.0.0.1:8000/login --silent --user "$USERNAME:$PASSWORD" --cookie-jar "$COOKIE")
    if [ "$loginResponse" != "Logged in successfully!" ]; then
        echo "Login failed: $loginResponse"
        return 1
    fi
}

function storeScore() {
    echo "User: $PLAYER, Score: $TOTAL_SCORE, Date: $(date --rfc-3339 d)" >> "$SCORE_FILE"
}

function play() {
  echo "What is your name?"
  read -r PLAYER
  TOTAL_SCORE=0
  while true ; do
    ## the server output looks something like: '{"question": "Rihanna is a rugby player", "answer": "False"}'
    gameResponse=$(curl -X GET http://127.0.0.1:8000/game --silent --cookie "$COOKIE")
    question="$(getJsonProp "$gameResponse" "question")"
    correctAnswer="$(getJsonProp "$gameResponse" "answer")"

    echo "$question"
    echo "True or False?"
    read -r answer
    if [ "$answer" == "$correctAnswer" ]; then
      displayRandomPraise
      TOTAL_SCORE=$((TOTAL_SCORE + 10))
    else
      echo "Wrong answer, sorry!"
      echo "$PLAYER you have $((TOTAL_SCORE / 10)) correct answer(s)."
      echo "Your score is $TOTAL_SCORE points."
      storeScore
      break
    fi
  done
}

function displayMenu() {
    echo "0. Exit"
    echo "1. Play a game"
    echo "2. Display scores"
    echo "3. Reset scores"
    echo "Enter an option:"
}

echo "Welcome to the True or False Game!"
login
displayMenu
while IFS= read -r option ; do
    case $option in
    0)
        echo "See you later!"
        break
      ;;
    1)
        echo "Playing game"
        play
      ;;
    2)
        if [ -f "$SCORE_FILE" ] && [ -s "$SCORE_FILE" ]; then
            echo "Player scores"
            cat "$SCORE_FILE"
        else
            echo "File not found or no scores in it!"
        fi
      ;;
    3)
        if [ -f "$SCORE_FILE" ] && [ -s "$SCORE_FILE" ]; then
          rm "$SCORE_FILE"
          echo "File deleted successfully!"
        else
          echo "File not found or no scores in it!"
        fi
      ;;
    *)
        echo "Invalid option!"
      ;;
    esac
    displayMenu
done