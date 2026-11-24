# dotfiles

Личные правки поверх [Nyxuri](https://github.com/ech678/NyxNiri) (niri + noctalia на CachyOS).
Сами конфиги Nyxuri здесь не хранятся: их разворачивает `nyxuri install`. Тут только то, что поверх.

## Бэкап

```sh
~/dotfiles/backup.sh
cd ~/dotfiles && git add -A && git commit -m "backup" && git push
```

Что сохраняется, задаётся в `paths.txt`. Добавил новый конфиг — допиши путь туда.

## Восстановление на чистой системе

1. Поставить CachyOS (niri).
2. `git clone https://github.com/ech678/NyxNiri ~/NyxNiri && ~/NyxNiri/install.sh`
   (версия, с которой всё работало, лежит в `nyxuri-version.txt`).
3. `git clone <этот репозиторий> ~/dotfiles`
4. `~/dotfiles/restore.sh --packages` (без `--packages` пакеты не ставятся, только конфиги).
5. Перелогиниться.

`restore.sh` перед заменой сохраняет текущие файлы в `~/.dotfiles-restore-backup/<дата>/`.

## Чего здесь нет: перенести вручную

Это секреты или большие файлы, им не место в git:

- `~/.ssh`, `~/.local/share/keyrings` — ключи и пароли (на флешку / в менеджер паролей);
- `~/Проекты` — запушить всё в git; особенно `work/scripts/*` (без remote) и папки без git;
- `~/Документы`, `~/Изображения/Wallpapers` (видео-обои);
- хранилище Obsidian, `~/.config/TgWsProxy`;
- по желанию: `~/.local/share/fish/fish_history`, `~/.local/share/zoxide`.

## Важно про Zed

Настройки Zed живут в Nyxuri-пресете `personal` (`.config/nyxuri/presets/zed/personal`).
После изменения настроек Zed: `nyxuri preset zed save personal`, потом `backup.sh`.
