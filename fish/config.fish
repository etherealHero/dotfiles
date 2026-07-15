set -g fish_greeting

if not set -q XDG_RUNTIME_DIR
    set -gx XDG_RUNTIME_DIR /tmp/xdg-runtime-(id -u)
    if not test -d $XDG_RUNTIME_DIR
        mkdir -p $XDG_RUNTIME_DIR
        chmod 700 $XDG_RUNTIME_DIR
    end
end

alias ls="eza"
alias l="eza -l"
alias la="eza -la"
alias ll="eza -la"

set -gx MOZ_ENABLE_WAYLAND 1
set -gx SHELL /usr/bin/fish

set -gx LIBVA_DRIVER_NAME i965
set -gx VAAPI_MPEG4_ENABLED true
set -gx EGL_PLATFORM wayland

function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd <"$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    command rm -f -- "$tmp"
end

function fish_prompt
    # 1. Рассчитываем время выполнения команды из $CMD_DURATION
    set -l ms $CMD_DURATION
    set -l tot_sec (math -s0 "$ms / 1000")
    set -l tot_min (math -s0 "$tot_sec / 60")
    set -l hrs (math -s0 "$tot_min / 60")
    set -l min (math "$tot_min % 60")
    set -l sec (math "$tot_sec % 60")

    set -l time_str ""
    if test $hrs -gt 0
        set time_str (printf "%dч %dм %dс" $hrs $min $sec)
    else if test $tot_min -gt 0
        set time_str (printf "%dм %dс" $min $sec)
    else
        set -l sec_precise (math -s3 "$ms / 1000")
        set time_str (printf "%sс" $sec_precise)
    end

    # 2. Выводим первую часть: имя пользователя и хост
    # set_color green
    # printf "%s" $USER

    # set_color white
    # printf "@%s" $hostname

    # 3. Выводим таймер в голубых квадратных скобках с пробелами
    set_color normal
    printf "["
    set_color cyan
    printf "%s" $time_str
    set_color normal
    printf "] "

    # 4. Выводим текущую директорию (сокращенную, как в стандартном fish)
    set_color blue
    printf "%s" (prompt_pwd)

    # 5. Выводим финальный символ приглашения
    set_color normal
    printf "> "
end

fish_add_path ~/.local/bin/
