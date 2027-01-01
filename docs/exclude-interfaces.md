# xkeen.exclude.interfaces

- `exclude.interfaces` - необязательный массив сетевых интерфейсов (например, `["wg0", "tun0", "br1"]`), трафик которых исключается из перехвата в `xkeen` (`-i <iface>`) и `xkeen_out` (`-o <iface>`)

```json
{
  "xkeen": {
    "exclude": {
      "interfaces": []
    }
  }
}
```
