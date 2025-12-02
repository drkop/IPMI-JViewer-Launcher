#!/bin/bash

read_input() {
  local prompt="$1"
  local var
  while [[ -z "$var" ]]; do
    read -rp "$prompt" var
  done
  echo "$var"
}

read_password() {
  local prompt="$1"
  local var
  while [[ -z "$var" ]]; do
    read -rsp "$prompt" var
    echo
  done
  echo "$var"
}

IP="${1:-$(read_input 'IP BMC: ')}"
USER="${2:-$(read_input 'Имя пользователя: ')}"
PASS="${3:-$(read_password 'Пароль: ')}"
PASS="$(echo "$PASS" | xargs)"

RESPONSE=$(curl -sk "https://$IP/rpc/WEBSES/create.asp" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  --data "WEBVAR_USERNAME=$USER&WEBVAR_PASSWORD=$PASS")

SESSION=$(echo "$RESPONSE" | sed -n "s/.*'SESSION_COOKIE' : '\([^']*\)'.*/\1/p" | xargs)

if [[ -z "$SESSION" || "$SESSION" == Failure_* ]]; then
  echo "[!] Ошибка: неверный логин или пароль"
  exit 1
fi

JNLP_FILE="/tmp/jviewer_${IP//[^a-zA-Z0-9]/_}.jnlp"
trap 'rm -f "$JNLP_FILE"' EXIT

curl -sk "https://$IP/Java/jviewer.jnlp" \
  -H "Cookie: SessionCookie=$SESSION; Username=$USER; test=1;" \
  -o "$JNLP_FILE"

if [[ ! -s "$JNLP_FILE" ]]; then
  echo "[!] Не удалось загрузить jviewer.jnlp"
  exit 2
fi

javaws "$JNLP_FILE"
