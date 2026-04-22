#!/usr/bin/env bash
input=$(cat)

read -r used model style < <(echo "$input" | python -c "
import sys, json
try:
    d = json.load(sys.stdin)
    used = d.get('context_window', {}).get('used_percentage', 0)
    m = d.get('model', {})
    model_name = m.get('display_name') or m.get('id', '') or 'Unknown'
    s = d.get('output_style') or {}
    raw_style = s.get('name') or 'default'
    style_name = raw_style.capitalize()
    print(int(used), model_name.replace(' ', '\x1f'), style_name.replace(' ', '\x1f'))
except:
    print('0 Unknown Default')
" 2>/dev/null)

model="${model//$'\x1f'/ }"
style="${style//$'\x1f'/ }"

if   [ "${used:-0}" -lt 50 ]; then color="\033[32m"   # verde
elif [ "${used:-0}" -lt 75 ]; then color="\033[33m"   # amarillo
else                               color="\033[31m"   # rojo
fi

white="\033[37m"; blue="\033[34m"; reset="\033[0m"

printf "${color}Context: %s%%${reset}  ${white}Model: %s${reset}  ${blue}OutputStyle: %s${reset}" \
       "${used:-0}" "${model}" "${style}"
