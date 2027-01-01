# xkeen.exclude.uids

- `exclude.uids` - необязательный массив UID или имён пользователей процессов Entware (например, `["torrserver", "transmission"]`), чей исходящий трафик при `proxy_router="on"` исключается из проксирования в цепочке `xkeen_out` (`iptables -m owner --uid-owner`)

```json
{
  "xkeen": {
    "exclude": {
      "uids": []
    }
  }
}
```

## Ограничения

- Если TorrServer или AdGuard Home работают от `root`, выделить только их по UID нельзя: исключение `root` затронет все процессы `root`.
- Значения записываются в хук при генерации: после изменения списка перезапустите XKeen (`xkeen -restart`).
- Неизвестное имя пропускается с предупреждением в журнале.
