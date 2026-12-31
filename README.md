# XKeen 2.2

[![CodeFactor](https://www.codefactor.io/repository/github/jameszerox/xkeen/badge)](https://www.codefactor.io/repository/github/jameszerox/xkeen) 
[![KeeneticOS 4.0-5.2](https://img.shields.io/badge/KeeneticOS-4.0--5.2-orange)](https://github.com/jameszeroX/XKeen/wiki/Порядок-установки) 
[![Github All Releases](https://img.shields.io/github/downloads/jameszeroX/XKeen/total.svg)](https://github.com/jameszeroX/XKeen/releases) 
[![License](https://img.shields.io/badge/License-BSD--3--Clause-blue.svg)](https://opensource.org/licenses/BSD-3-Clause) 
[![Wiki](https://img.shields.io/badge/Wiki-Project_Docs-blue?style=flat-square)](https://github.com/jameszeroX/XKeen/wiki)

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./docs/xkeen-light.png">
    <img alt="XKeen" src="./docs/xkeen-dark.png">
  </picture>
</p>

> **XKeen** — утилита для выборочной маршрутизации сетевого трафика через прокси-ядра **Xray** и **Mihomo** на роутерах **Keenetic**/**Netcraze**. Позволяет прозрачно направлять TCP/UDP-трафик только выбранных клиентов, не затрагивая остальную сеть.

<p align="center">
  <a href="./wiki/Home.md"><strong>Wiki (все разделы)</strong></a> ·
  <a href="./wiki/Порядок-установки.md">Установка</a> ·
  <a href="./wiki/DNS-over-VLESS.md">DNS-over-VLESS</a> ·
  <a href="./wiki/Маршрутизация-по-DSCP.md">DSCP / xkeen_full</a> ·
  <a href="./wiki/XKeen-modes.md">Режимы работы</a> ·
  <a href="./wiki/Конфигурационный-файл.md">xkeen.json</a> ·
  <a href="./docs/commands.md">Команды</a> ·
  <a href="./wiki/FAQ.md">FAQ</a>
</p>

> [!IMPORTANT]
> XKeen **не является VPN- или прокси-сервисом** и не предоставляет доступ к удалённым серверам или внешним сетям.
> Утилита не содержит средств подключения к прокси-серверам, не предоставляет серверы, подписки или готовые ключи и сама к серверам не подключается. XKeen работает исключительно внутри роутера: управляет его межсетевым экраном и маршрутизацией, определяя, **какой трафик** и **каких клиентов** передать ядру Xray или Mihomo.

---

## Wiki и документация

> Вся документация собрана в разделе **[Wiki (главная страница)](./wiki/Home.md)** (также доступна на [GitHub Wiki](https://github.com/jameszeroX/XKeen/wiki)).

| Раздел | О чём |
| --- | --- |
| [Порядок установки](./wiki/Порядок-установки.md) | Подготовка Entware и пошаговая установка XKeen |
| [Режимы работы](./wiki/XKeen-modes.md) | Сравнение TProxy, Hybrid, Redirect, Other и нюансы 443 порта |
| [DNS-over-VLESS](./wiki/DNS-over-VLESS.md) | Проксирование DNS через VLESS для Xray и Mihomo + настройка VPS |
| [Маршрутизация по DSCP](./wiki/Маршрутизация-по-DSCP.md) | Метки DSCP 61/62/63 и политика `xkeen_full` |
| [Конфигурационный файл `xkeen.json`](./wiki/Конфигурационный-файл.md) | Все параметры `xkeen.json` с примером |
| [Настройки возможностей](./wiki/Configuration.md) | Политики, DNS, IPSET, PBR, балансировщик, OffLine и др. |
| [FAQ](./wiki/FAQ.md) | Ответы на частые вопросы (несколько провайдеров, `xkeen_full`, SOCKS5) |
| [Известные проблемы](./wiki/Knownissues.md) | Актуальные ограничения, обходные пути и что исправлено |
| [Диагностика и устранение проблем](./wiki/Диагностика-и-устранение-проблем.md) | Чеклист: нет интернета, UDP, сайты, `service.log` и `xkeen -diag` |
| [Справочник команд `xkeen`](./docs/commands.md) | Полный список флагов и переменных окружения |
| [Журнал службы](./docs/service-journal.md) | Логирование в `syslog`, файл или отключение |
| [Для разработчиков](./docs/README.md) | Архитектура, пути на роутере, CI/релизы, правила правки |

---

## Основные возможности

- Выборочная маршрутизация для клиентов в политике доступа в интернет
- Сохранение прямого выхода в интернет для остальных клиентов
- Маршрутизация без политики для всех клиентов роутера
- Поддержка режимов **TProxy**, **Hybrid**, **Redirect**, **Other** (socks5/http)
- Прозрачное проксирование **TCP** и **UDP**
- Поддержка ядер-проксирования **Xray** и **Mihomo**
- Управление через shell и [веб-панели](https://github.com/jameszeroX/XKeen?tab=readme-ov-file#дополнения) сторонних разработчиков

XKeen работает полностью на стороне роутера, не меняет настройки клиентов и не требует установки на них дополнительных программ

---

## Предупреждения

> [!WARNING]
> Данный материал подготовлен в научно-технических целях. XKeen предназначен для управления межсетевым экраном роутера Keenetic, защищающим домашнюю сеть. Разработчик не несёт ответственности за иное использование утилиты. Перед применением убедитесь, что ваши действия соответствуют законодательству вашей страны.

> [!CAUTION]
> В некоторых случаях протокол IPv6 создаёт проблемы при проксировании. В KeeneticOS 5+ IPv6 нельзя полностью отключить стандартными средствами. В XKeen реализован альтернативный механизм его отключения, который полностью убирает IPv6-трафик на роутере. Это **экспериментальная функция** и может привести к некорректной работе отдельных сервисов Keenetic. Используйте её только при необходимости, либо перейдите на KeeneticOS версии 4.3 LTS, в которой сохранена возможность удаления IPv6.

> [!NOTE]
> Установка XKeen гарантируется на внешние USB-накопители. Установка во внутреннюю память роутера возможна, но требует опыта пользователя. Проблемы, связанные с установкой во внутреннюю память, не считаются ошибками XKeen.

---

Данный репозиторий является форком оригинального XKeen с исправлениями, расширенной функциональностью и поддержкой актуальных версий KeeneticOS.

## Ключевые изменения

### Добавлено

- поддержка актуальных версий **KeeneticOS**
- возможность автоустановки
- управление IPv6
- поддержка ядра **Mihomo**
- быстрое переключение Xray / Mihomo
- контроль [файловых дескрипторов](https://github.com/jameszeroX/XKeen/wiki/Configuration#контроль-файловых-дескрипторов)
- [внешние списки](https://github.com/jameszeroX/XKeen/wiki/Configuration#внешние-списки-портов-и-ip) IP и портов
- [OffLine](https://github.com/jameszeroX/XKeen/wiki/Configuration#offline-установка)-установка
- [Self-Hosted](https://github.com/jameszeroX/XKeen/wiki/Configuration#self-hosted-прокси-для-загрузки-с-github)-прокси для загрузки компонентов
- работа с [пользовательскими политиками](https://github.com/jameszeroX/XKeen/wiki/Configuration#пользовательские-политики)
- возможность [проксирования DNS](https://github.com/jameszeroX/XKeen/wiki/Configuration#проксирование-dns)
- возможность [работы с IPSET](https://github.com/jameszeroX/XKeen/wiki/Configuration#описание-работы-ipset-в-xkeen)
- поддержка [DSCP-меток QoS](https://jameszero.net/4509.htm)
- возможность [проксирования трафика Entware](https://github.com/jameszeroX/XKeen/wiki/Configuration#проксирование-трафика-entware)
- strict PBR-проверка `mark` / `routing-mark` для исходящих подключений Xray/Mihomo через выбранную политику Keenetic
- Совместимость с родительским контролем и политикой "Без доступа в интернет"

### Исправлено

- автозапуск XKeen
- сняты ограничения на количество используемых портов

### Удалено

- не актуальные и повреждённые геобазы
- неиспользуемые конфигурационные файлы
- устаревшие параметры запуска и задачи планировщика

### [Подробное описание изменений](https://github.com/jameszeroX/XKeen/wiki/Forkinfo)

---

## Быстрый старт

На роутере с установленным Entware:

```sh
opkg update && opkg upgrade && opkg install curl tar && cd /tmp
sh -c "$(curl -sSL https://raw.githubusercontent.com/jameszeroX/XKeen/main/install.sh)"
```

Подробная пошаговая инструкция — в **[Порядке установки](https://github.com/jameszeroX/XKeen/wiki/Порядок-установки)**.

---

## Поддержка проекта

Форк XKeen, как и оригинал, совершенно бесплатен и не имеет каких-либо ограничений по использованию. Надеюсь, доработки XKeen, многие из которых я сделал по Вашим просьбам, оказались полезны, так же, как и мои сообщения в [телеграм-чате](https://t.me/+8Cvh7oVf6cE0MWRi). Дальнейшее развитие проекта зависит исключительно от Вашего участия. Буду благодарен за любую Вашу поддержку на кофе:

- [CloudTips](https://pay.cloudtips.ru/p/7edb30ec)
- [ЮMoney](https://yoomoney.ru/to/41001350776240)
- Карта МИР: `2204 1201 2976 4110`
- USDT, сеть TRC20: `TQhy1LbuGe3Bz7EVrDYn67ZFLDjDBa2VNX`

<sup>Уточните актуальность крипто-адреса перед переводом</sup>

---

## Дополнения

- XKeen UI — https://github.com/zxc-rv/XKeen-UI
- XKeen UI — https://github.com/umarcheh001/Xkeen-UI
- XKeen UI — https://github.com/fan92rus/xkeen-ui
- XKeen Panel — https://github.com/Dearonski/xkeen-panel
- XKeen Panel (MIPS & Extended Fork) — https://github.com/council-estate/xkeen-panel-mips
- Xray Dashboard — https://github.com/timellemit/xkeen-windows-dashboard
- Генератор Outbound — https://zxc-rv.github.io/XKeen-UI/Outbound_Generator/
- Парсер подписок — https://github.com/tkukushkin/xkeen-subscription-watcher
- Парсер подписок — https://github.com/V2as/SubKeen
- Mihomo Studio — https://github.com/l-ptrol/mihomo_studio
- Конвертер JSON-подписок — https://sngvy.github.io/json-sub-to-outbounds
- Mihomo HWID Subscription Installer — https://github.com/dorian6996/Mihomo-HWID-Subscription

---

## Источники и ссылки

- XKeen — https://github.com/Skrill0/XKeen (оригинальный проект, с которого всё началось)
- Xray-core — https://github.com/XTLS/Xray-core
- Mihomo — https://github.com/MetaCubeX/mihomo
- Yq — https://github.com/mikefarah/yq
- FAQ — https://github.com/jameszeroX/XKeen/wiki/FAQ
- Telegram-чат — https://t.me/+8Cvh7oVf6cE0MWRi
