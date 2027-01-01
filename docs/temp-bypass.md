# Временный обход прокси (`xkeen -temp-bypass`)

- `xkeen -temp-bypass add <ip> [секунды]` — только одиночный IPv4, по умолчанию 900 секунд
- `xkeen -temp-bypass del <ip>`, `xkeen -temp-bypass list`

Ограничения:

- уже установленные соединения могут продолжать идти через прокси;
- цепочки `xkeen_force` и `xkeen_out` не затрагиваются.
