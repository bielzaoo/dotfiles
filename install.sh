#!/bin/bash
# Linka os dotfiles do perfil main (Arch + Hyprland) com GNU Stow:
# common/ + profiles/main/ + setup.sh do perfil.
#
# Não é o ponto de entrada: numa instalação nova rode
#   profiles/main/bootstrap.sh     (pacotes, /etc, este script, hardening, serviços)
# Este aqui sozinho serve pra re-linkar depois de mexer no repo.
#
# Uso: ./install.sh [main]
set -e

PROFILE="${1:-main}"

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
# Dentro de ~/.local fica dado de app (clipboard do Vicinae, estado do Claude
# Code...): pasta ali nunca pode virar link pro repo, senão o app grava dentro
# do dotfiles. Cria de verdade toda pasta que o pacote tem sob .local/, e o
# stow só linka os arquivos. Em ~/.config a pasta linkada inteira é de
# propósito (editar ali = editar o repo).
pastas_reais() { # <dir do stow> <pacote>
    [ -d "$1/$2/.local" ] || return 0
    (cd "$1/$2" && find .local -type d) | while read -r d; do mkdir -p "$HOME/$d"; done
}
linka() { # <dir do stow> <pacote>
    pastas_reais "$1" "$2"
    abre_caminho "$1" "$2"
    stow -d "$1" -t "$HOME" "$2"
}

echo "== common/ =="
# Pasta com install.sh é instalador, não pacote de stow: o ssh-agent roda no
# fim; keyboard, qemu e wireguard mexem no sistema e são na mão (ver README).
for pkg in common/*/; do
    name=$(basename "$pkg")
    [ -f "$pkg/install.sh" ] && continue
    echo "  -> $name"
    linka common "$name"
done

echo "== profiles/$PROFILE/ =="
[ -d "profiles/$PROFILE" ] || { echo "Perfil '$PROFILE' não existe em profiles/"; exit 1; }
for pkg in "profiles/$PROFILE"/*/; do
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

echo "== setup.sh (tema, apps padrão, Firefox) =="
bash "profiles/$PROFILE/setup.sh"

echo "== ssh-agent (systemd --user) =="
bash common/ssh-agent/install.sh

echo ""
echo "Pronto: dotfiles do $PROFILE linkados."
