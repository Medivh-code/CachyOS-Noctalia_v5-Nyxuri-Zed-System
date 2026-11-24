#!/usr/bin/env bash
# Собирает личные конфиги и списки пакетов в ~/dotfiles.
# Запуск: ~/dotfiles/backup.sh   (потом git add -A && git commit && git push)
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
FILES="$DIR/files"

# files/ пересобирается с нуля, чтобы удалённые из системы файлы не висели в бэкапе
rm -rf -- "$FILES"
mkdir -p "$FILES"

missing=0
while IFS= read -r rel || [[ -n $rel ]]; do
    rel="${rel%%#*}"; rel="${rel%"${rel##*[![:space:]]}"}"
    [[ -z $rel ]] && continue
    src="$HOME/$rel"
    if [[ ! -e $src ]]; then
        echo "  нет:  ~/$rel" >&2
        missing=$((missing + 1))
        continue
    fi
    # -R сохраняет путь относительно $HOME, симлинки копируются как файлы
    (cd "$HOME" && rsync -aRL --exclude '__pycache__' -- "./$rel" "$FILES/")
    echo "  ok:   ~/$rel"
done < "$DIR/paths.txt"

# Списки пакетов, установленных вручную
pacman -Qqen > "$DIR/pkglist-repo.txt"
pacman -Qqem > "$DIR/pkglist-aur.txt" || true

# Версия Nyxuri, с которой всё это работало
if [[ -d $HOME/NyxNiri/.git ]]; then
    git -C "$HOME/NyxNiri" log -1 --format='%H %cd' --date=short > "$DIR/nyxuri-version.txt"
fi

echo
echo "Готово: $(find "$FILES" -type f | wc -l) файлов, пакетов: $(wc -l < "$DIR/pkglist-repo.txt") repo + $(wc -l < "$DIR/pkglist-aur.txt") AUR."
[[ $missing -gt 0 ]] && echo "Не найдено путей: $missing (см. выше)."
if git -C "$DIR" rev-parse --git-dir >/dev/null 2>&1; then
    echo; git -C "$DIR" status --short | head -20
fi
