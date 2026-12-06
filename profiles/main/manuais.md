# Instalados fora do pacman

O `pacotes.txt` cobre os repos oficiais e o `pacotes-aur.txt` o AUR (google-chrome,
wifitui, vicinae-bin; o bootstrap instala o `yay` se faltar). Isto aqui vem de outro lugar e
precisa ser buscado à parte.

| O quê | Onde fica | Origem | Versão |
|---|---|---|---|
| Cozette (`CozetteVector`) | `~/.local/share/fonts/cozette/` | release no GitHub (`slavfox/Cozette`), `.ttf` vetorizadas | — |
| Spleen | `~/.local/share/fonts/spleen/` | release no GitHub (`fcambus/spleen`), `.otf` | — |

Depois de copiar as fontes: `fc-cache -f`.

Fora do pacman e **fora deste repo** (config de sistema, ver doc de restore no
brain): `/etc/nftables.conf`, conexão `wg0` do NetworkManager, config do
snapper + hook `04-uki-backup`, hardening (playbook Ansible no brain).
