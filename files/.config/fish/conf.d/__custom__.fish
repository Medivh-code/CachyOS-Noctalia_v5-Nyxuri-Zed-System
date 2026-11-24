# Nyxuri Custom Fish Configuration
#
# Any modifications in this file (such as aliases, exports) will be safely preserved during system updates.
# You can also create a `__custom__/` directory in the current folder to drop your private scripts in.
#
# 任何在此文件中的修改（如 alias、export）都会在系统更新时被安全保留。
# 你也可以在当前目录下创建 __custom__/ 文件夹，把自己的私有脚本都扔进去。
#
# Example / 例如：
# alias ll='ls -alF'
# set -gx EDITOR nvim

# Automatically source all *.fish scripts inside __custom__/ directories if present
# 自动载入 conf.d/__custom__/ 与 ~/.config/fish/__custom__/ 目录下的所有 *.fish 脚本
set -l custom_dirs (status dirname)/__custom__ ~/.config/fish/__custom__
for cdir in $custom_dirs
    if test -d "$cdir"
        for f in "$cdir"/*.fish
            if test -f "$f"
                source "$f"
            end
        end
    end
end

# --- Редактор по умолчанию (используется yazi, git и т.д.) ---
set -gx EDITOR nvim
set -gx VISUAL nvim

# --- zoxide: запоминает посещённые папки (нужно для `z` в yazi и в shell) ---
if type -q zoxide
    zoxide init fish | source
end

# --- y: yazi с переходом в последнюю папку при выходе ---
function y --description 'yazi с переходом в последнюю папку при выходе'
    set -l tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    command rm -f -- "$tmp"
end

# --- Адаптивный fastfetch (перенесено из config.fish, чтобы пережить nyxuri update) ---
# Раскладка выбирается по ширине окна, при ресайзе (niri тайлинг) приветствие
# перерисовывается, пока не введена первая команда.
# conf.d грузится ДО config.fish, а тот подключает cachyos-config.fish со своим
# fish_greeting. Поэтому подменяем приветствие в момент, когда config.fish делает
# `set fish_greeting` (это происходит уже после cachyos-config.fish).
if status is-interactive
    function __ff_draw
        if test $COLUMNS -ge 81
            fastfetch
        else if test $COLUMNS -ge 47
            fastfetch --logo-position top --logo-padding-top 1
        end
    end

    function __ff_greeting
        set -g __ff_active 1
        __ff_draw
    end

    function __ff_install_greeting --on-variable fish_greeting
        functions -e fish_greeting
        functions -c __ff_greeting fish_greeting
        functions -e __ff_install_greeting
    end

    function __ff_on_resize --on-variable COLUMNS
        set -q __ff_active; or return
        printf '\e[H\e[2J\e[3J'
        __ff_draw
        commandline -f repaint
    end

    function __ff_stop --on-event fish_preexec
        set -e __ff_active
        functions -e __ff_on_resize
    end
end
