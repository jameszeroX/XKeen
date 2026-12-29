# Пользовательские хуки XKeen (`xkeen.hooks`)

Позволяют автоматически запускать свои скрипты после успешного старта (`post_start`) и после остановки (`post_stop`) XKeen без правки `S05xkeen`.

## Настройка

Добавьте секцию `hooks` в `xkeen` внутри `/opt/etc/xkeen/xkeen.json`:

```json
{
  "xkeen": {
    "hooks": {
      "post_start": "/opt/etc/xkeen/hooks/post_start.sh",
      "post_stop": "/opt/etc/xkeen/hooks/post_stop.sh"
    }
  }
}
```

## Поведение и безопасность

- Скрипт запускается **в фоне** после снятия блокировки `proxy_mutex`, поэтому медленные действия (например, отправка уведомления в Telegram) не замедляют старт и остановку XKeen.
- В скрипт передаётся аргумент `$1` (`post_start` или `post_stop`) и переменные окружения:
  - `XKEEN_EVENT` - `post_start` или `post_stop`
  - `XKEEN_CORE` - `xray` или `mihomo`
  - `XKEEN_MODE` - `Redirect`, `TProxy`, `Hybrid` или `Other`
- Требования к файлу хука: абсолютный путь (`/...`), обычный исполняемый файл (`chmod +x`), не symlink, владелец `root`. При несоблюдении хук пропускается с записью `warn` в журнал службы.
