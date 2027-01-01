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
