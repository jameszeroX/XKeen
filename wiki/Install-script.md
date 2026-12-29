# Установочный скрипт `install.sh`

Помимо интерактивного режима, установочный скрипт XKeen поддерживает флаги для автоматического выбора версии.

## Установка напрямую с GitHub

```sh
# Стабильная версия
sh -c "$(curl -sSL https://raw.githubusercontent.com/jameszeroX/XKeen/main/install.sh)" -- --stable

# Бета-версия
sh -c "$(curl -sSL https://raw.githubusercontent.com/jameszeroX/XKeen/main/install.sh)" -- --beta

# Конкретная предыдущая версия (например, 1.1.3.9)
sh -c "$(curl -sSL https://raw.githubusercontent.com/jameszeroX/XKeen/main/install.sh)" -- --legacy 1.1.3.9
```

## Запуск локального скрипта

```sh
# Стабильная версия
./install.sh --stable

# Бета-версия
./install.sh --beta

# Предыдущая версия
./install.sh --legacy 1.1.3.9
```

## Справка по параметрам

```sh
./install.sh --help
```
