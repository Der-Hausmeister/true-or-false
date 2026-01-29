#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$0")"
ID_CARD_FILE="$SCRIPT_DIR/ID_card.txt"

function getJsonProp() {
    grep -o "\"$1\": \"[^\"]*\"" "$ID_CARD_FILE" | awk '{print $2}' | tr -d '"'
}

echo "Welcome to the True or False Game!"

curl -o "$ID_CARD_FILE" -X GET http://127.0.0.1:8000/download/file.txt
## the server output looks something like: '{"username": "*******", "password": "**************"}'
## {"username": "the_username", "password": "the_password"}
username=$(getJsonProp "username")
password=$(getJsonProp "password")

msg=$(curl -X GET http://127.0.0.1:8000/login --silent --user "$username:$password" --cookie-jar cookie.txt)

echo "Login message: $msg"
