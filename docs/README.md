# Документация XKeen

Этот каталог содержит техническую документацию для разработчиков и контрибьюторов. Если вы пользователь и просто хотите установить XKeen — начните с корневого [`README.md`](../README.md) и [`Configuration.md`](../wiki/Configuration.md).

## Содержание

| Документ | О чём |
| --- | --- |
| [architecture.md](architecture.md) | Точка входа, фазы импорта модулей, режимы проксирования, SSoT-переменные |
| [build-and-release.md](build-and-release.md) | GitHub Actions: пакет в Beta-канал, релиз, синхронизация Wiki. Каналы обновлений |
| [runtime-paths.md](runtime-paths.md) | Раскладка файлов и каталогов на роутере (`/opt/...`) |
| [commands.md](commands.md) | Справочник флагов `xkeen` |
| [service-journal.md](service-journal.md) | Журнал службы XKeen (`syslog`, файл, ротация) |
| [contributing.md](contributing.md) | Правила правки кода, ограничения POSIX-`sh`, рабочий цикл проверки |

## Связанные документы

- [`README.md`](../README.md) — обзор и установка для пользователей (в корне репозитория).
- [`wiki/Конфигурационный-файл.md`](../wiki/Конфигурационный-файл.md) — структура и параметры `/opt/etc/xkeen/xkeen.json`.
- [`wiki/Configuration.md`](../wiki/Configuration.md) — внешние списки портов/IP, fd-контроль, Self-Hosted прокси, OffLine-установка.
- [`wiki/XKeen-modes.md`](../wiki/XKeen-modes.md) — режимы работы (TProxy, Hybrid, Redirect, Other).
- [`wiki/Forkinfo.md`](../wiki/Forkinfo.md) — отличия форка от оригинала Skrill0/XKeen.
- [`wiki/Knownissues.md`](../wiki/Knownissues.md) — известные ограничения. Читать перед триажом багов.
- [`test/README.md`](../test/README.md) — release-notes Beta, новые параметры и инварианты.

## Wiki

Исходники GitHub Wiki лежат в [`../wiki/`](../wiki) и автоматически синхронизируются в `<repo>.wiki.git` через workflow `.github/workflows/wiki-sync.yaml`. См. [build-and-release.md](build-and-release.md#wiki-syncyaml).
