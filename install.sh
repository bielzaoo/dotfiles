#!/bin/bash
# Uso: ./install.sh main       (Arch + Hyprland, perfil principal)
#      ./install.sh classic
#      ./install.sh kde          (KDE Plasma: tema, dock, animações)
#      ./install.sh quickshell   (ainda vazio — projeto futuro)
set -e

PROFILE="$1"

if [ -z "$PROFILE" ]; then
    echo "Uso: ./install.sh <main|classic|kde|quickshell>"
    exit 1
fi

if ! command -v stow &> /dev/null; then
    echo "GNU Stow não encontrado. Instalando..."
    sudo pacman -S --needed stow
fi

# Pastas que vários pacotes dividem precisam existir de verdade antes do stow:
# se não existem, o stow "dobra" a pasta inteira num symlink pro repo (ex.:
# ~/.local -> dotfiles/common/webapps/.local) e tudo que for instalado nela
# depois (Claude Code, fontes, Vicinae) cai dentro do repo.
REPO=$(cd "$(dirname "$0")" && pwd -P)
cd "$REPO"
mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share" "$HOME/.local/state"

# Instalação nova vem com arquivos padrão (.bashrc, .bash_profile, o
# hyprland.lua que o Hyprland cria no 1º start). O stow aborta em cima deles
# e o set -e parava o script no meio, com quase nada linkado. Aqui o arquivo
# comum (não symlink) que estiver no caminho vai pra <arquivo>.bak-stow.
abre_caminho() { # <dir do stow> <pacote>
    (cd "$1/$2" && find . -mindepth 1 \( -type f -o -type l \) -print) | while read -r rel; do
        alvo="$HOME/${rel#./}"
        # Pasta já linkada pro repo (stow de antes): o "arquivo" é o do repo
        case "$(realpath "$alvo" 2>/dev/null)" in "$REPO"/*) continue ;; esac
        if [ -e "$alvo" ] && [ ! -L "$alvo" ]; then
            echo "     backup: ${alvo/#$HOME/\~} -> .bak-stow"
            mv "$alvo" "$alvo.bak-stow"
        fi
    done
}
linka() { # <dir do stow> <pacote>
    abre_caminho "$1" "$2"
    stow -d "$1" -t "$HOME" "$2"
}

# profiles/<perfil>/common.skip: pacotes de common/ que o perfil substitui
# ou não quer
SKIP="profiles/$PROFILE/common.skip"
skipped() { [ -f "$SKIP" ] && grep -qx "$1" "$SKIP"; }

echo "== Aplicando pacotes comuns =="
# Pacote com install.sh é instalador, não pacote de stow (linkar todos daria
# conflito em ~/install.sh). ssh-agent e zsh rodam no fim; plymouth, qemu e
# wireguard mexem no sistema e são na mão (ver README).
for pkg in common/*/; do
    name=$(basename "$pkg")
    if skipped "$name"; then
        echo "  -- $name (pulado pelo perfil)"
        continue
    fi
    if [ -f "$pkg/install.sh" ]; then
        continue
    fi
    echo "  -> $name"
    linka common "$name"
done

echo "== Aplicando perfil: $PROFILE =="
if [ ! -d "profiles/$PROFILE" ]; then
    echo "Perfil '$PROFILE' não existe em profiles/"
    exit 1
fi

for pkg in "profiles/$PROFILE"/*/; do
    [ -d "$pkg" ] || continue
    name=$(basename "$pkg")
    # system/ é espelho de / (vai pra /etc, /usr via bootstrap.sh), não do $HOME
    [ "$name" = system ] && continue
    # Sem a pasta real, o stow linkaria ~/.config/mozilla inteiro pro repo e
    # o Firefox criaria o perfil dentro do dotfiles
    [ "$name" = firefox ] && mkdir -p "$HOME/.config/mozilla/firefox"
    # O systemd ignora pasta de drop-in que é symlink: a .d precisa ser real
    [ "$name" = portal ] && mkdir -p "$HOME/.config/systemd/user/xdg-desktop-portal-gtk.service.d"
    echo "  -> $name"
    linka "profiles/$PROFILE" "$name"
done

if [ -x "profiles/$PROFILE/setup.sh" ]; then
    echo "== Rodando setup do perfil $PROFILE =="
    bash "profiles/$PROFILE/setup.sh"
fi

if ! skipped ssh-agent; then
    echo "== Configurando SSH agent (systemd --user) =="
    bash common/ssh-agent/install.sh
fi

if ! skipped zsh; then
    echo "== Configurando zsh (eza + zoxide) =="
    bash common/zsh/install.sh
fi

echo ""
echo "Pronto! Perfil '$PROFILE' aplicado via symlinks."
echo "Pra trocar de perfil depois: stow -D em cima do atual, depois ./install.sh <outro>"
