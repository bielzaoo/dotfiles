---------------
---- INPUT ----
---------------

hl.config({
    input = {
        -- us (padrão) + br do teclado ThinkPad: a variante põe / ? no Ctrl
        -- direito, já que ele não tem a tecla /? do ABNT2. Alterna no
        -- WIN + ALT + Espaço (binds.lua), não pelo xkb: os dois Shifts
        -- disparavam sem querer digitando e trocavam a senha no hyprlock;
        -- Ctrl+Shift trocaria a cada atalho do kitty. Indicador na waybar
        -- (hyprland/language) e no hyprlock
        kb_layout  = "us,br",
        kb_variant = ",thinkpad",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        -- Repetição de tecla segurada (padrão do Hyprland: 25/s após 600ms).
        -- 40/s como no Omarchy; delay = quanto segurar até começar a repetir
        repeat_rate  = 40,
        repeat_delay = 600,

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

-- Zoom de tela no touchpad: pinça de 2 dedos segurando CTRL + WIN, contínuo
-- (segue os dedos). Arrastar 2 dedos é scroll, não gesto: esse cai no
-- CTRL + WIN + scroll do binds.lua, em degraus. Sem mods, a pinça roubaria o
-- zoom de página do Firefox
hl.gesture({
    fingers   = 2,
    direction = "pinch",
    mods      = "CTRL + SUPER",
    action    = "cursorZoom",
    mode      = "live",
})
