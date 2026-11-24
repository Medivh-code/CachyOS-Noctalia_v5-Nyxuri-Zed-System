#!/usr/bin/env bash
# Раскладывает сохранённые конфиги обратно. Запускать ПОСЛЕ `nyxuri install`.
#   ~/dotfiles/restore.sh              — только конфиги
#   ~/dotfiles/restore.sh --packages   — сначала поставить пакеты из списков, потом конфиги
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
FILES="$DIR/files"
STAMP="$(date +%Y%m%d-%H%M%S)"
SAVE="$HOME/.dotfiles-restore-backup/$STAMP"

if [[ ${1:-} == --packages ]]; then
    echo ":: Пакеты из репозиториев"
    sudo pacman -S --needed - < "$DIR/pkglist-repo.txt"
    if [[ -s $DIR/pkglist-aur.txt ]]; then
        echo ":: Пакеты из AUR: $(tr '\n' ' ' < "$DIR/pkglist-aur.txt")"
        if command -v nyxuri >/dev/null; then
            xargs -a "$DIR/pkglist-aur.txt" nyxuri pkg install
        else
            echo "   nyxuri не найден — поставь их вручную своим AUR-хелпером."
        fi
    fi
fi

[[ -d $FILES ]] || { echo "Нет $FILES — сначала запусти backup.sh"; exit 1; }
command -v nyxuri >/dev/null || echo "!! nyxuri не найден. Лучше сначала поставить Nyxuri (nyxuri install), иначе его деплой потом перезапишет часть файлов."

echo ":: Раскладываю конфиги (заменяемые файлы сохраняю в $SAVE)"
cd "$FILES"
# Список собираем отдельной командой: ошибка find внутри `< <(...)` не остановила бы скрипт
LIST="$(mktemp)"; trap 'rm -f "$LIST"' EXIT
find . -type f -print0 > "$LIST"
[[ -s $LIST ]] || { echo "В $FILES нет файлов"; exit 1; }
count=0
while IFS= read -r -d '' f; do
    count=$((count + 1))
    rel="${f#./}"
    dst="$HOME/$rel"
    if [[ -e $dst || -L $dst ]] && ! cmp -s "$f" "$dst"; then
        mkdir -p "$SAVE/$(dirname "$rel")"
        cp -a -- "$dst" "$SAVE/$rel"
    fi
    mkdir -p "$(dirname "$dst")"
    cp -a --remove-destination -- "$f" "$dst"
    echo "  ~/$rel"
done < "$LIST"
echo ":: Разложено файлов: $count"

# Zed: включить личный пресет, если он есть
if command -v nyxuri >/dev/null && [[ -d $HOME/.config/nyxuri/presets/zed/personal ]]; then
    echo ":: Zed: пресет personal"
    nyxuri preset zed apply personal
fi

# Таймер обновлений, который был включён в старой системе
systemctl --user enable --now arch-update.timer 2>/dev/null && echo ":: arch-update.timer включён" || true

if command -v niri >/dev/null; then
    niri validate >/dev/null 2>&1 && echo ":: niri: конфиг валиден" || echo "!! niri validate ругается — проверь ~/.config/niri"
fi

echo
echo "Готово. Перелогинься, чтобы niri/noctalia/fish подхватили всё."
[[ -d $SAVE ]] && echo "Заменённые файлы лежат в $SAVE"
