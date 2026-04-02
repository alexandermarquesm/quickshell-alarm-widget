#!/bin/bash

# Diretórios de destino
MODULES_DIR="$HOME/.config/quickshell/ii/modules/ii/sidebarRight/alarm"
BOTTOM_WIDGET_FILE="$HOME/.config/quickshell/ii/modules/ii/sidebarRight/BottomWidgetGroup.qml"

echo "⏰ Iniciando script de instalação do Quickshell Alarm Widget..."

# Criar os diretórios necessários (caso não existam)
echo "📂 Criando o diretório de destino: $MODULES_DIR"
mkdir -p "$MODULES_DIR"

# Copiando os arquivos do componente
echo "📋 Copiando AlarmWidget.qml para o diretório..."
cp AlarmWidget.qml "$MODULES_DIR/AlarmWidget.qml"

if [ $? -eq 0 ]; then
    echo "✅ Quickshell Alarm copiado com sucesso para $MODULES_DIR/AlarmWidget.qml!"
else
    echo "❌ Erro ao copiar o widget. Verifique se as permissões de gravação estão corretas e se o arquivo origem existe."
    exit 1
fi

echo "🔍 Configurando o BottomWidgetGroup.qml..."

if [ -f "$BOTTOM_WIDGET_FILE" ]; then
    python3 -c '
import sys
f = sys.argv[1]
with open(f, "r") as file: lines = file.readlines()
start = -1
end = -1
found = False
for i, line in enumerate(lines):
    if "\"type\": \"alarm\"" in line or "\"widget\": \"alarm/AlarmWidget.qml\"" in line:
        found = True
        start = i
        while start > 0 and "{" not in lines[start]: start -= 1
        end = i
        while end < len(lines) and "}" not in lines[end]: end += 1
        break

if found:
    # Se encontrou, vamos remover os comentários (caso esteja comentado na desinstalação)
    for j in range(start, end + 1):
        lines[j] = lines[j].replace("// ", "", 1).replace("//", "", 1)
else:
    # Se não encontrou, insere no final do vetor tabs
    insert_idx = -1
    for i, line in enumerate(lines):
        if "property var tabs" in line or "property var tabs:" in line or "tabs: [" in line:
            idx = i
            while idx < len(lines) and "]" not in lines[idx]:
                idx += 1
            if idx < len(lines):
                insert_idx = idx
            break
    if insert_idx != -1:
        new_block = [
            "        {\n",
            "            \"type\": \"alarm\",\n",
            "            \"name\": Translation.tr(\"Alarm\"),\n",
            "            \"icon\": \"alarm\",\n",
            "            \"widget\": \"alarm/AlarmWidget.qml\"\n",
            "        },\n"
        ]
        lines.insert(insert_idx, "".join(new_block))

if start != -1 or (not found and insert_idx != -1):
    with open(f, "w") as file: file.writelines(lines)
    print("✅ Widget registrado/descomentado no BottomWidgetGroup.qml!")
else:
    print("⚠️ Não foi possível injetar o widget automaticamente (padrão de abas não encontrado).")
' "$BOTTOM_WIDGET_FILE"
else
    echo "⚠️ Arquivo BottomWidgetGroup.qml não encontrado em $BOTTOM_WIDGET_FILE"
fi

echo "⚠️  IMPORTANTE: Leia as etapas de configuração no arquivo README.md para aplicar a correção de layout no NavigationRailTabArray.qml."
