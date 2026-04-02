#!/bin/bash

# Diretório alvo
MODULES_DIR="$HOME/.config/quickshell/ii/modules/ii/sidebarRight/alarm"
FILE_TARGET="$MODULES_DIR/AlarmWidget.qml"
BOTTOM_WIDGET_FILE="$HOME/.config/quickshell/ii/modules/ii/sidebarRight/BottomWidgetGroup.qml"

echo "🗑️ Iniciando script de desinstalação do Quickshell Alarm Widget..."

if [ -f "$FILE_TARGET" ]; then
    echo "⚠️ Encontrado. Removendo: $FILE_TARGET"
    rm -f "$FILE_TARGET"
    
    if [ $? -eq 0 ]; then
        echo "✅ Widget removido com sucesso de $MODULES_DIR!"
    else
        echo "❌ Falha ao tentar remover o arquivo. Verifique suas permissões."
    fi
else
    echo "ℹ️ O arquivo não foi encontrado no sistema (já está desinstalado!). Olhamos em: $FILE_TARGET"
fi

echo "🔍 Removendo (comentando) o widget do BottomWidgetGroup.qml..."

if [ -f "$BOTTOM_WIDGET_FILE" ]; then
    python3 -c '
import sys
f = sys.argv[1]
with open(f, "r") as file: lines = file.readlines()
start = -1
end = -1
for i, line in enumerate(lines):
    if "\"type\": \"alarm\"" in line or "\"widget\": \"alarm/AlarmWidget.qml\"" in line:
        start = i
        while start > 0 and "{" not in lines[start]: start -= 1
        end = i
        while end < len(lines) and "}" not in lines[end]: end += 1
        break

if start != -1:
    changed = False
    for j in range(start, end + 1):
        if not lines[j].lstrip().startswith("//"):
            lines[j] = "// " + lines[j]
            changed = True
    if changed:
        with open(f, "w") as file: file.writelines(lines)
        print("✅ Widget comentado no BottomWidgetGroup.qml e não aparecerá mais!")
    else:
        print("ℹ️ O widget já estava comentado no BottomWidgetGroup.qml.")
else:
    print("ℹ️ O widget não foi encontrado no BottomWidgetGroup.qml.")
' "$BOTTOM_WIDGET_FILE"
else
    echo "⚠️ Arquivo BottomWidgetGroup.qml não encontrado em $BOTTOM_WIDGET_FILE"
fi
