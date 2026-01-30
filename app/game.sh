#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$0")"
ID_CARD_FILE="$SCRIPT_DIR/ID_card.txt"

function getJsonProp() {
    grep -o "\"$1\": \"[^\"]*\"" "$ID_CARD_FILE" | awk '{print $2}' | tr -d '"'
}

function play() {
  curl -o "$ID_CARD_FILE" -X GET http://127.0.0.1:8000/download/file.txt --silent
  ## the server output looks something like: '{"username": "*******", "password": "**************"}'
  ## {"username": "the_username", "password": "the_password"}
  username=$(getJsonProp "username")
  password=$(getJsonProp "password")

  msg=$(curl -X GET http://127.0.0.1:8000/login --silent --user "$username:$password" --cookie-jar cookie.txt)

  echo "Login message: $msg"

  question=$(curl -X GET http://127.0.0.1:8000/game --silent --cookie cookie.txt)
  echo "Response: $question"
}

function displayMenu() {
    echo "0. Exit"
    echo "1. Play a game"
    echo "2. Display scores"
    echo "3. Reset scores"
    echo "Enter an option:"
}

echo "Welcome to the True or False Game!"
displayMenu
while IFS= read -r option ; do
    case $option in
    0)
        echo "See you later!"
        break
      ;;
    1)
        echo "Playing game"
      ;;
    2)
        echo "Displaying scores"
      ;;
    3)
        echo "Resetting scores"
      ;;
    *)
        echo "Invalid option!"
      ;;
    esac
    displayMenu
done