# Quickshell Alarm Widget ⏰

![Quickshell Alarm Widget Preview](preview.png)

Um widget de alarme premium desenvolvido para o sidebar do **Quickshell**.

> [!WARNING]
> **Compatibilidade Restrita:** Este projeto **NÃO** é um widget genérico. Ele foi construído usando os componentes específicos (`Appearance.qml`, `qs.modules.common.widgets`, etc.) dos dotfiles do **[end-4 / illogical-impulse](https://github.com/end-4/dots-hyprland)** (perfil `ii`). 
> **Requisitos:** Arch Linux, Hyprland, Quickshell, e os dotfiles `end-4` instalados.

## ✨ Funcionalidades
- **Seleção de Tempo:** Minutos e segundos com controles de tamanho generoso para facilidade de toque e clique.
- **Design Nativo:** Integrado perfeitamente com as cores e formas do perfil `ii`.
- **Alertas Sonoros:** Usa o `canberra-gtk-play` para enviar bips de sistema leves.
- **Modos de Alarme:** Bip único (ao terminar o tempo) ou modo contínuo que repete o som a cada 2 segundos até ser manualmente parado.
- **Interface Dinâmica:** Três estados visuais: Configuração, Contagem regressiva (números grandes) e Alarme tocando.
- **Internacionalização:** Todas as strings no código (como "Alarm", "Start", "Stop") estão em inglês. Se você utilizar o Quickshell num idioma nativo diferente e quiser suporte nele, basta adicionar essas palavras como chave no seu arquivo json de tradução (ex: `ja_JP.json`, `pt_BR.json`).

## 📦 Dependências Externas
Para que o som de alarme funcione, você precisará do pacote associado ao `canberra` instalado no seu sistema:

- **Arch Linux:** `sudo pacman -S libcanberra`
- **Ubuntu/Debian (Derivadas):** `sudo apt install libcanberra-gtk3-module`

## 🚀 Instalação Rápida (Automática)
Você pode usar os scripts fornecidos neste repositório para instalar ou remover automaticamente o componente. Eles cuidam de registrar (e remover) o widget do seu `BottomWidgetGroup.qml` magicamente!

### Para Instalar:
```bash
chmod +x install.sh
./install.sh
```

### Para Desinstalar:
```bash
chmod +x uninstall.sh
./uninstall.sh
```
*(Ele remove os arquivos e comenta a aba do alarme automaticamente para sumir da sidebar)*

## 🛠️ Correção do Menu Lateral
Para evitar um conflito visual caso o ícone de seleção na barra lateral fique "esticado" horizontalmente, siga este passo:
1. Abra o arquivo `~/.config/quickshell/ii/modules/common/widgets/NavigationRailTabArray.qml`.
2. Altere a propriedade `implicitWidth` do retângulo de destaque para esta versão robusta:

```qml
implicitWidth: {
    // Ignora o Repeater (children[0]) para encontrar a largura visual do botao real
    let child = tabBarColumn.children[root.currentIndex + 1];
    return child && child.visualWidth !== undefined ? child.visualWidth : (tabBarColumn.children[root.currentIndex]?.visualWidth ?? 100);
}
```

---
*Criado como peça complementar para os dotfiles do end-4. Sinta-se livre para customizar!*
