# dotfiles

Dotfiles de uma máquina só: **Arch + Hyprland** (perfil `main`), com o tema **Desktop Mode** (Catppuccin Mocha) por padrão.

## Qual script usar

| Situação | Rode |
|---|---|
| **Arch recém-instalado** (ou conferir/reaplicar tudo) | `~/dotfiles/profiles/main/bootstrap.sh` (`-n` = ensaio, só mostra) |
| Mexi no repo e quero só re-linkar os dotfiles | `~/dotfiles/install.sh` |
| Trocar o visual | `modo desktop` / `modo terminal`, `WIN+T` |
| Na mão, quando precisar | `common/qemu/install.sh`, `common/wireguard/install.sh`, `sudo bash common/keyboard/install.sh` |

O `bootstrap.sh` é o ponto de entrada e chama os outros na ordem: pacotes (`pacotes.txt` + `pacotes-aur.txt`) → `/etc` (`system/`) → `install.sh` → hardening (playbook no `~/brain`) → serviços. O `install.sh` linka `common/` + `profiles/main/` com GNU Stow e roda o `setup.sh` (tema, apps padrão, Firefox) e o `ssh-agent`. Ninguém precisa rodar o `setup.sh` sozinho.

Depois do bootstrap: reiniciar. Ainda na mão: fontes Cozette/Spleen (`profiles/main/manuais.md`) e `~/.ssh/config` (abaixo).

```
.
├── install.sh            → linka os dotfiles (chamado pelo bootstrap)
├── common/               → peças independentes do Hyprland
│   ├── ssh-agent/        → agente via systemd --user (rodado pelo install.sh)
│   ├── webapps/          → sites como apps (WhatsApp, Claude) com ícone e janela próprios
│   ├── qemu/             → QEMU/KVM + libvirt + firewall (na mão)
│   ├── wireguard/        → túnel WireGuard no boot (na mão)
│   └── keyboard/         → ThinkPad br: tecla "/?" no lugar do Ctrl direito, via hwdb (na mão)
├── profiles/main/        → Arch + Hyprland: bootstrap.sh, setup.sh, pacotes, system/ e um pacote de stow por app
└── extras/               → não vira symlink: modelo do ~/.ssh/config e ajustes de LazyVim pra outra máquina
```

Pasta com `install.sh` dentro de `common/` é instalador, não pacote de stow.

**Stow e pastas:** em `~/.config` a pasta do app vira link pro repo inteira (editar ali = editar o repo; o que o `repinta` gera lá dentro fica no `.gitignore`). Em `~/.local` nunca: lá os apps gravam dados (clipboard do Vicinae, estado do Claude Code), então o `install.sh` cria as pastas de verdade e só linka os arquivos. Arquivo padrão no caminho (`.bashrc` da instalação nova, o `hyprland.lua` que o Hyprland cria) vai pra `<arquivo>.bak-stow`.

## Tmux (atalhos)

Config em `profiles/main/tmux/` (ver a seção do main). Keybinds no esquema do Omarchy:

| Tecla | O quê |
|---|---|
| `Ctrl+Space` (ou `Ctrl+a`) | prefix |
| prefix `h` / `v` | divide: um embaixo do outro / lado a lado |
| prefix `x` | fecha o painel |
| `Ctrl+Alt+setas` | muda de painel |
| `Ctrl+Alt+Shift+setas` | redimensiona o painel |
| prefix `c` / `k` / `r` | nova janela / fecha janela / renomeia janela |
| `Alt+1..9` | vai pra janela N |
| `Alt+←/→` | janela anterior / próxima |
| `Alt+Shift+←/→` | move a janela pra esquerda / direita |
| prefix `C` / `K` / `R` | nova sessão / fecha sessão / renomeia sessão |
| `Alt+↑/↓` (ou prefix `P` / `N`) | sessão anterior / próxima |
| prefix `[`, depois `v` e `y` | copy mode estilo vi, `y` copia pro clipboard |
| prefix `q` | recarrega a config |

## main (perfil principal)

Arch + Hyprland montado do zero (plano e checklist no brain, `artifacts/infra/workstation/`).

- `hypr/` — único pacote específico do compositor. `hyprland.lua` só faz `require` dos módulos.
- `session/` — `~/.config/session/autostart.sh`, agnóstico de compositor (waybar, mako, `vicinae server`, wallpaper). Trocar de WM = reescrever `hypr/`, o resto fica. No login ele mostra a cor sólida do fundo da paleta (a tela "desligada"), regera o wallpaper (`fundo`) e toca a animação (`fundo toca`); sem PNG, fica na cor sólida.
- `vicinae/` — launcher + histórico do clipboard (`WIN+Space`, `WIN+SHIFT+V`), tema gerado pelo `repinta`. O Vicinae vem do AUR (`vicinae-bin`, no `pacotes-aur.txt`).
- `kitty/` — terminal, com as fontes do Terminal Mode em `fonts/`.
- `swayimg/`, `zathura/` — visualizador de imagens e leitor de PDF padrão. Os dois só guardam o que muda do default e carregam um `tema-atual` (cores e fonte da paleta) que o `repinta` gera: `swayimg/init.lua` faz `dofile` do `tema-atual.lua`, o `zathurarc` faz `include tema-atual`. Valem no próximo arquivo aberto. No zathura, `Ctrl+R` deixa a página escura nas cores da paleta.
- `bin/` — `fonte`, `cor` e `espaco`: um script só que troca o preset ativo; `tema` (`WIN+T`) escolhe eixo e preset no Vicinae, incluindo o `fundo`, e `tema <eixo>` pula direto pro preset (`fonte spleen`, `cor fosforo`, `espaco colado`; sem argumento lista). `pacotes-salva` regrava `pacotes.txt` e `servicos.txt` a partir do sistema atual. `pastas` troca a cor das pastas (`pastas grey`; sem argumento lista): gera o tema `Papirus-Pastas` no usuário, herdando do Papirus-Dark e só trocando os links de pasta, sem root nem `papirus-folders`. `fundo` gera o wallpaper (`fundo-atual.png`) com dados reais da máquina, na paleta e fonte do kitty, via ImageMagick + pango. Modos: `fundo boot` (default: POST de BIOS + log do systemd com DMI, CPU, RAM, NVMe, LUKS, btrfs, Secure Boot, kernel e services rodando, e os protection rings do x86 no canto, com o ring 0 no verde do `ok`), `fundo panic` (o "Attempted to kill init!" com kernel, hardware e systemd reais) e `fundo liso` (cor sólida). O modo escolhido fica em `fundo-modo-atual` e vale até trocar; sem argumento lista os modos (como `cor`/`fonte`/`espaco`) e `fundo regera` regera no modo gravado, que é o que o `repinta` (então `cor`/`fonte` repintam o wallpaper também) e o login chamam. **Trocar de wallpaper:** duplo clique no wallpaper (fora de janela e da waybar) abre o seletor `tema fundo`, ou `WIN+T` → `fundo`. O seletor tem **preview**: a lista são os PNGs de `~/.cache/fundo/` (`fundo previas`, um por modo, na paleta atual) e o quick look do `vicinae dmenu` mostra a imagem ao lado. O `repinta` regera esse cache em segundo plano a cada `cor`/`fonte`, então o seletor abre na hora. O duplo clique é um bind `non_consuming` em `mouse:272` no `binds.lua`, checado no próprio Lua (cursor fora de janela visível e da área reservada da waybar), sem processo por clique; `CLIQUES` e `JANELA_MS` ajustam (3 = clique triplo). Em paleta monocromática (verde do `ok` colado no texto, como a `fosforo`) o `OK` vira bloco invertido. **Animado:** `boot` e `panic` também geram `fundo-atual-intro.gif` (o log aparece linha a linha, com o ritmo de um boot de verdade: POST rápido, pausa no teste de memória/LUKS/kernel, services em rajada; o panic despeja de uma vez) e `fundo-atual-cursor.gif` (a tela final com o `█` piscando a 530 ms). `fundo toca` põe a intro no `awww`, espera ela acabar e troca pro cursor: toca uma vez, depois só pisca, quase sem CPU. Toca no login e ao trocar de modo; o `repinta` usa `fundo toca final` (cor nova direto na tela final, sem repetir o boot). Os GIFs usam a paleta exata do PNG (`+dither -remap`), então a troca intro → cursor não muda nenhum pixel; frames depois do 1º são só a faixa das linhas novas (gera em ~4 s em vez de ~18 s). Prévias do seletor seguem só PNG. **Tela da senha do LUKS (Plymouth):** `fundo plymouth` gera o tema `ring0` em `system/usr/share/plymouth/themes/ring0/`. É o mesmo POST do `fundo boot`, parado em `Unlocking LUKS ...... nvme0n1p2 passphrase:` com os rings e o rodapé `Press ENTER to unlock, ESC for boot log`; depois do login, o wallpaper animado continua a história. Tudo é pré-renderizado na fonte e paleta do kitty (o initramfs não tem a fonte): o `fundo.png` traz a tela, e o `ring0.script` (gerado com a grade já calculada: x, y e largura do caractere) só desenha um `*` por caractere e o `█` piscando por cima. O hook `encrypt` usa o `plymouth ask-for-password` quando o plymouth está de pé (senão cai no prompt de texto). Peças: hook `plymouth` antes do `encrypt` no `mkinitcpio.conf`, `/etc/plymouth/plymouthd.conf` (`Theme=ring0`, `ShowDelay=0`) e `quiet splash` no `/etc/kernel/cmdline` (este fica fora do repo, tem o PARTUUID da máquina: acrescentar à mão). O greetd já espera o plymouth sair (`After=plymouth-quit-wait.service`). **Trocou cor/fonte?** O tema não acompanha sozinho (precisa de root e de regerar o initramfs): `fundo plymouth` e depois o `bootstrap.sh`, que regera os UKIs quando o tema ou o `plymouthd.conf` mudam.
- `pacotes.txt` — `pacman -Qqen` (explícitos dos repos): `sudo pacman -S --needed - < pacotes.txt`.
- `servicos.txt` — units habilitadas, `system <unit>` / `user <unit>`.
- `pacotes-aur.txt` — AUR (google-chrome, wifitui, vicinae-bin), instalado pelo bootstrap via `yay`.
- `manuais.md` — o que vem de fora dos pacotes (fontes Cozette/Spleen, só usadas no `modo terminal`).

- `system/` — espelho de `/` (não é pacote de stow, o `install.sh` pula): config de sistema que é decisão minha (nftables, greetd, pacman, reflector, mkinitcpio, snapper, zram, hook `04-uki-backup`).
- `bootstrap.sh` — de um Arch recém-instalado ao sistema montado, idempotente, rodando como usuário (sudo onde precisa): pacotes → `system/` (diff + backup `.bak-bootstrap`; regenera UKI/recarrega nftables se mudarem) → `install.sh main` → hardening (playbook no brain, `~/brain`) → serviços (`enable` sem `--now`) → aviso do `manuais.md`. `./bootstrap.sh -n` = ensaio seco (playbook em `--check --diff`).

Mudou pacote ou serviço? Rode `pacotes-salva`, confira o diff e commite junto. Mudou algo em `/etc` que está em `system/`? Copie pra cá; o `bootstrap.sh -n` acusa drift.

**Captura de tela** (`captura`, foto e vídeo num lugar só): a seleção é esperta, com as janelas visíveis viram caixas do `slurp` e o `-o` põe os monitores, então clicar numa janela pega a janela, clicar no fundo pega a tela inteira e arrastar pega uma área (Esc cancela; cores da paleta). `Print` = foto com seleção, `SHIFT+Print` = tela inteira direto (as duas vão pra `~/Pictures/Capturas` e pro clipboard), `WIN+Print` = grava, `WIN+SHIFT+Print` = grava com áudio, sistema + microfone (o `wf-recorder` só grava uma fonte, então um sink nulo `captura-mix` recebe os dois por loopback durante a gravação e some no fim); o mesmo atalho para. Vídeo pelo `wf-recorder` em H.264 na GPU (VA-API) em `~/Videos/Gravacoes`, com largura e altura arredondadas pra par. Enquanto grava, a waybar mostra `● rec` (custom/captura, SIGRTMIN+8), e clicar nele para. Clicar na notificação abre o arquivo. A camada do slurp (`selection`) não tem fade de saída (layer rule no `rules.lua`), senão a borda verde aparece no print. Transmitir/gravar com cenas: OBS (pelo portal do Hyprland).

**Apps padrão** (aplicados pelo `setup.sh` com `xdg-mime`, porque o Firefox reescreve o `mimeapps.list` e um symlink não sobreviveria): imagem no swayimg, PDF/EPUB/XPS no zathura, vídeo e áudio no mpv, pasta no Nautilus (o yazi segue no `WIN+F`), web no Firefox. Os tipos saem do `MimeType=` de cada `.desktop`; o zathura-pdf-mupdf também reivindica imagem, então fica só com o que não é imagem. O `setup.sh` também roda o `xdg-user-dirs-update` (Desktop, Pictures, Music, Videos, Templates, Public, Projects).

Os presets ativos são symlinks `*-atual` (estado local, fora do git). O `setup.sh` cria os defaults quando faltam: **Desktop Mode** (Catppuccin Mocha); pro Terminal Mode, Cozette, `vga` e `justo`.

**Modo escuro fora do `repinta`:** o `setup.sh` grava `color-scheme=prefer-dark` e `gtk-theme=Adwaita-dark` no gsettings. O portal repassa isso pro Firefox, o Chrome, o Electron (Bitwarden) e os apps GTK. Exceção: o seletor de arquivos (`xdg-desktop-portal-gtk`, GTK3) ignora o gsettings e abria claro; o pacote `portal/` põe `GTK_THEME=Adwaita:dark` num drop-in do serviço (a pasta `.d` tem que ser real, o systemd não segue symlink nela; o `install.sh` cria antes do stow). Fica no dconf, fora do git, por isso o `setup.sh` reaplica. Ele também roda `pastas grey` (ícones Papirus, pastas cinza no lugar do azul do Adwaita). O Bitwarden não segue o sistema (o Electron enxerga o escuro, o app não): tema fixado em Configurações → Aparência → Escuro, fica no perfil dele, fora do git.

**Arquivos:** `WIN+F` abre o **yazi** no kitty puro (prévia de imagem sem passthrough do tmux; prévias via `ffmpeg`, `poppler`, `imagemagick`, `resvg`, `7zip`), `WIN+SHIFT+F` abre o **Nautilus** (arrastar pro navegador, montar pendrive/celular com `gvfs`/`gvfs-mtp`). O seletor de arquivos dos apps vem do `xdg-desktop-portal-gtk`, não do file manager.

**Navegadores:** Chrome (`WIN+B`, e os web apps) e Firefox. O Firefox leva o [Betterfox](https://github.com/yokoffing/Betterfox): `firefox/` linka `betterfox.js` (o `user.js` upstream, intocado, versão fixa) e `overrides.js` (meus ajustes) em `~/.config/mozilla/firefox/betterfox/`, e o `setup.sh` junta os dois no `user.js` do perfil padrão (lido do `installs.ini`), porque a pasta do perfil tem nome aleatório. Pra atualizar, troque o `betterfox.js` pelo `user.js` da release nova e rode o `setup.sh`.

**Interface do Firefox:** `firefox/.../chrome/userChrome.css` (linkado como `chrome/` do perfil pelo `setup.sh`) pinta abas, URL bar e painéis com a paleta e a fonte do kitty, que vêm de um `tema-atual.css` gerado pelo `repinta`. Também deixa a URL bar reta e minimalista (ícones extras só com o mouse em cima; o cadeado fica sempre) e põe URL e abas numa linha só a partir de 900px de largura. Abaixo disso volta pras duas linhas. O Firefox só relê o CSS quando reinicia, então depois de um `cor`/`fonte` é preciso reabrir. Os nomes de variável e de elemento são os do Firefox 158; se algo parar de pintar depois de um update, é por aí.

**Favoritos no Firefox:** `Ctrl+D` grava na hora (`showForNewBookmarks=false` no `overrides.js`), com só um aviso rápido. Com o painel de edição ligado (padrão do Firefox), a página fica pendente até o "Salvar" e o Esc descarta ela, mas não as pastas criadas no caminho: era por isso que a barra aparecia com pasta nova e sem a página. Pra escolher pasta/nome, `Ctrl+D` de novo na página já salva. A estrela fica sempre visível na URL bar e verde (`--uc-ok`, o `color10` que o `repinta` exporta) quando a página está salva. Barra de favoritos só na nova aba; `Ctrl+Shift+B` mostra/esconde até reabrir, `Ctrl+B` abre os favoritos na lateral, `Ctrl+Shift+O` o gerenciador.

**Binds de janela/app:** `WIN+W` fecha a janela (no lugar do `WIN+C` do exemplo do Hyprland), `WIN+Enter`/`WIN+SHIFT+Enter` terminal com/sem tmux, `WIN+F`/`WIN+SHIFT+F` yazi/Nautilus.

**Terminal:** `bash/` (`.bashrc` com prompt ANSI, fzf e zoxide no lugar do `cd`) e `tmux/` (`~/.config/tmux/tmux.conf`, keybinds na seção Tmux abaixo, tema só com `colour0..15`, então segue o `cor`; o verde (`colour10`/`colour2`) é o destaque: sessão, prefix aceso, número da janela atual, borda do painel ativo e branch, com amarelo pra copy mode e janela com atividade). `WIN+Enter` abre o kitty dentro do tmux (`tmux-entra`), `WIN+SHIFT+Enter` sem. `sessao` (ou prefix `f`) escolhe uma pasta do zoxide e entra na sessão dela. O `atalhos` (`WIN+K`) lista Hyprland, tmux (binds com `-N`) e qualquer linha `#: tecla | descrição` do `tmux.conf`, `kitty.conf` e `.bashrc`.

**Editor:** `nvim/` é o starter do LazyVim, com os Extras declarados no `lua/config/lazy.lua` (não só no `lazyvim.json`), pra ficarem revisáveis no git: Python, YAML, JSON, Markdown, TOML, Docker e git, mais `yanky`, `mini-surround`, `inc-rename`, `mini-hipatterns` e `util.dot`. Linguagem nova = uma linha a mais. Os LSPs vêm do Mason no primeiro arquivo aberto (por isso `unzip`, `nodejs`, `npm` e `tree-sitter-cli` no `pacotes.txt`). Versões travadas no `lazy-lock.json`, sem checagem automática de update: atualizar é `:Lazy update` e commitar o lock.

**Tema do editor:** o `repinta` gera `lua/tema-atual.lua` (paleta base16 a partir do kitty, sintaxe nas cores claras 8-15) e o `lua/plugins/tema.lua` monta o colorscheme com o `mini.base16`, plano como o resto (um fundo só, borda 1px no `color8`; statusline como a waybar, só o modo em bloco invertido). Trocou o `cor`, o `repinta` chama `Repinta()` em todo nvim aberto pelo socket (`$XDG_RUNTIME_DIR/nvim.<pid>.0`). Mudou o `tema.lua`? Aí precisa reabrir o nvim.

## SSH agent

O `install.sh` já cuida disso, mas dá pra rodar só essa parte em qualquer sistema, sem o resto dos dotfiles (não precisa nem de `stow`):

```bash
bash ~/dotfiles/common/ssh-agent/install.sh
```

O que ele faz (idempotente, pode rodar de novo sem problema):

- `common/ssh-agent/.local/bin/ssh-agent-setup` habilita o `ssh-agent.socket` do systemd `--user` (`systemctl --user enable --now ssh-agent.socket`). Isso faz o agente subir sozinho por socket-activation, sem precisar iniciar nada na mão depois de uma reinstalação. Ele também mascara o `gcr-ssh-agent` e grava `~/.config/environment.d/ssh-agent.conf`, pra sessão gráfica usar o mesmo agente das shells (senão apps abertos pelo menu, como o Obsidian com obsidian-git, caem num agente vazio e pedem a senha da chave). Vale depois de relogar.
- `common/ssh-agent/.local/bin/ssh-agent-init` é adicionado ao final do `~/.bashrc` e do `~/.zshrc` (entre os marcadores `# >>> dotfiles ssh-agent >>>`/`<<<`) e roda em toda shell interativa: aponta `SSH_AUTH_SOCK` pro socket do systemd e, se o agente ainda estiver vazio (primeira shell depois de ligar o PC), carrega as chaves privadas de `~/.ssh` com `ssh-add` (pede a passphrase uma vez só; as shells seguintes reusam o mesmo agente).

## SSH config (várias chaves no GitHub)

`extras/ssh/config.example` é o modelo do `~/.ssh/config`. Fica em `extras/` (e não vira symlink) porque cada máquina tem as próprias chaves:

```bash
install -m 600 ~/dotfiles/extras/ssh/config.example ~/.ssh/config
```

Resolve o **"Repository not found"** que aparece com mais de uma chave carregada. O ssh oferece ao GitHub todas as chaves do agente, uma por vez, e o GitHub aceita a primeira que for de **qualquer** conta sua. Se essa conta não tem acesso ao repositório, a resposta é "not found" (e não "sem permissão"). O `IdentitiesOnly yes` com um `IdentityFile` por host faz o ssh oferecer só a chave certa:

- `github.com` → `~/.ssh/github` (a chave principal, conta `bielzaoo`).
- Outra conta/chave: descomente o bloco `github-trabalho`, aponte pra chave e use o apelido no lugar do host: `git clone git@github-trabalho:usuario/repo.git` (num repo já clonado: `git remote set-url origin git@github-trabalho:usuario/repo.git`).
- `AddKeysToAgent yes`: a chave entra no agente sozinha na primeira vez que for usada.

Pra testar: `ssh -T git@github.com` tem que responder `Hi bielzaoo!`, e `ssh -G github.com | grep identit` mostra qual chave vai ser usada.

## QEMU/KVM

Setup completo de virtualização — instala e libera a rede das VMs no firewall de uma vez, sem precisar do resto dos dotfiles:

```bash
bash ~/dotfiles/common/qemu/install.sh
```

O que ele faz (idempotente, precisa de sudo):

- Instala `qemu-desktop` + `libvirt` + `virt-manager` (+ `virt-viewer`, `dnsmasq`, `edk2-ovmf` pra UEFI, `swtpm` pra TPM).
- Habilita e inicia o `libvirtd.service`.
- Adiciona seu usuário aos grupos `libvirt` e `kvm` (precisa logout/login pra valer).
- Ativa e marca como autostart a rede NAT padrão do libvirt (`virbr0`).
- Libera `virbr0` no firewall — é essa liberação que resolve o problema clássico de VM sem internet até mexer no firewall na mão:
  - **firewalld**: recarrega o firewalld (pra ele enxergar a zona `libvirt` recém-instalada) e garante a `virbr0` nessa zona.
  - **UFW**: `ufw allow in on virbr0` + `ufw route allow in on virbr0`.
  - **nftables puro**: só confere o `/etc/nftables.conf` e avisa o que falta.

## WireGuard

Sobe o túnel WireGuard automaticamente no boot (via `wg-quick@wg0.service`), sem precisar de `sudo wg-quick up wg0` toda vez:

```bash
bash ~/dotfiles/common/wireguard/install.sh        # wg0 (padrão)
bash ~/dotfiles/common/wireguard/install.sh wg1    # outra interface
```

A config (`/etc/wireguard/wg0.conf`) não fica no repo porque tem chave privada — ela precisa já existir lá. Se o túnel estiver levantado na mão, o script derruba e deixa o systemd assumir. Depois disso, controle com `sudo systemctl {stop,start,restart} wg-quick@wg0`.

## Teclado (ThinkPad br)

```bash
sudo bash ~/dotfiles/common/keyboard/install.sh
```

No layout `br(thinkpad)` a tecla "/?" fica no Ctrl direito: o layout troca o símbolo, mas apps que olham a tecla física a tratam como modificador. A regra de hwdb faz o kernel mandar `KEY_RO` (a "/?" do ABNT2) no lugar.

## Web apps (sites como apps)

`common/webapps/.local/bin/webapp` transforma um site num app: janela própria do Chrome (sem abas nem barra de endereço), ícone próprio e item próprio no menu e na dock. Usa o `google-chrome` (AUR, no `pacotes-aur.txt`); o `chromium` é só reserva. `WEBAPP_BROWSER=...` força um.

```bash
webapp add "WhatsApp" https://web.whatsapp.com/           # ícone oficial, baixado do próprio site (padrão)
webapp add "Foo" https://foo.example/ ~/icone.png          # ou um nome do tema / caminho de .png/.svg
webapp rm "WhatsApp"
webapp list
webapp sync     # cria todos os da lista ~/.config/webapps/list (versionada aqui)
```

Por que não o "Instalar app" do Chrome: no Wayland a janela de um `--app=URL` ignora o `--class`, e o Chrome dá a ela o app_id `chrome-<host>_<caminho>-Default` (ex.: `chrome-web.whatsapp.com__-Default`). Se não existir um `.desktop` com esse nome, o Hyprland/waybar não sabe de quem é a janela e agrupa com o Chrome, com o ícone do Chrome, como se fosse uma aba. O script cria o `.desktop` exatamente com esse nome (testado no Chrome 156). Os web apps usam o perfil `Default` do Chrome, então os logins são os mesmos do navegador.

Pra adicionar um de vez, ponha uma linha no `common/webapps/.config/webapps/list` e rode `webapp sync`. O ícone padrão é `site`, o oficial: baixa o `/apple-touch-icon.png` do próprio site (o ícone de quando você "instala" o site no celular; quase todo site tem, e ele passa até quando o site bloqueia o `curl` na página), confere se é PNG mesmo e guarda em `~/.local/share/icons/webapps/`.

## LazyVim (extras)

O `main` já tem o LazyVim completo em `profiles/main/nvim/`. Isto aqui é pra outra máquina com LazyVim instalado à mão: só os ajustes, em `extras/lazyvim/`, no mesmo caminho do `~/.config/nvim`. Depois de instalar o LazyVim:

```bash
cp -r ~/dotfiles/extras/lazyvim/lua ~/.config/nvim/
```

- `lua/plugins/colorscheme.lua`: [vantablack.nvim](https://github.com/bjarneo/vantablack.nvim), fundo `#0d0d0d`, igual ao `vantablack.conf` do kitty e do tmux. (O Catppuccin com fundo preto que tinha aqui antes está no histórico do git.)

`extras/` fica fora de `common/` e `profiles/` de propósito: não é pacote do stow, então nada ali vira symlink na home.
