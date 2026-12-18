# Маршрутизация по DSCP-меткам в XKeen

> Источник: [jameszero.net/4509.htm](https://jameszero.net/4509.htm)

В XKeen 2.0 появилась возможность маршрутизации по DSCP-меткам QoS. Это позволяет исключить конкретные приложения из проксирования или направить их трафик через прокси на всех портах, что полезно когда компьютер имеет ограничения на порты 80 и 443.

XKeen использует DSCP-значения из диапазона `0-63`. Значение `64` недопустимо, так как выходит за пределы DSCP-поля.

## Настройка в Windows

### Предварительные требования

Требуется полная редакция Windows с поддержкой Group Policy. В начальных редакциях настройка возможна только через реестр.

### Этап 1: Изменение реестра

Примените следующий твик реестра:

```
Windows Registry Editor Version 5.00

[HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Tcpip\QoS]
"Do not use NLA"="1"
```

Перезагрузите компьютер после применения.

### Этап 2: Проверка параметров сетевой карты

Убедитесь, что включена опция "Планировщик пакетов QoS" в настройках сетевого адаптера.

### Этап 3: Создание QoS-политики

1. Нажмите Win+R и выполните `gpedit.msc`
2. Откройте "QoS на основе политики"
3. В меню "Действие" выберите "Создать новую политику"
4. Пройдите мастер, указав имя политики, DSCP-метку, приложение, IP-адреса, протоколы и порты

По умолчанию XKeen использует:

- `61` - принудительная отправка трафика в отдельный transparent inbound/listener ядра проксирования. Тот же путь используется для политики Keenetic `xkeen_full`
- `62` - исключение из проксирования (`direct/exclude`)
- `63` - принудительное попадание трафика в обычную цепочку XKeen

Коды DSCP задаются не в `xkeen.json`, а в отдельном стартовом конфиге XKeen через переменные `dscp_force_proxy`, `dscp_exclude` и `dscp_proxy`.

После создания политики маршрутизация работает сразу без перезагрузки (достаточно перезапустить приложение).

Каждое приложение требует отдельной политики.

## DSCP 61 и политика xkeen_full: принудительное проксирование через отдельный inbound/listener

Метка `61` не отправляет трафик в обычные правила маршрутизации XKeen. Вместо этого XKeen перехватывает такой трафик и направляет его в отдельный transparent inbound/listener. Дальше Xray выбирает outbound по `inboundTag`, а Mihomo — по `proxy` в listener.

Это позволяет принудительно отправлять трафик конкретного приложения через прокси, даже если обычные `routing.rules` Xray направили бы его в `direct`.

### Политика xkeen_full

Тот же механизм используется для политики Keenetic `xkeen_full`: весь трафик устройств, которым назначена эта политика, направляется в те же inbound/listener, что и трафик с меткой `61`. Отдельных inbound'ов, правил маршрутизации и настроек для неё не требуется: force-путь описывается один раз и работает для обоих способов маркировки.

### Режим force-пути

Режим DSCP 61 и политики `xkeen_full` определяется **самими inbound/listener'ами force-пути** и не зависит от режима основной политики `xkeen`. Основная политика может работать, например, в `Hybrid`, а force-путь — в `TProxy`.

| Найденные inbound/listener | Режим force-пути | Обработка трафика |
|---|---|---|
| `redirect` и `tproxy` | `Hybrid` | TCP → Redirect, UDP → TProxy |
| только `tproxy` | `TProxy` | TCP и UDP (по `network` inbound'а) → TProxy |
| только `redirect` | `Redirect` (экспериментальный) | TCP → Redirect. UDP force-путём не обрабатывается |

> **Режим `Redirect` экспериментальный и не рекомендован для обычного использования.** Redirect не поддерживает UDP, поэтому UDP-трафик с меткой `61` и устройств с политикой `xkeen_full` не попадает в force-путь. Это нарушает концепцию полного проксирования: часть трафика (QUIC/HTTP3, голосовые сервисы, игры, DNS по UDP и т. п.) пойдёт мимо выбранного прокси-маршрута. Для полного проксирования используйте `Hybrid` или `TProxy`.

Особенности:

- Если в `Hybrid` задан только `tproxy` inbound/listener без `redirect`, force-путь работает в режиме `TProxy`: и TCP, и UDP идут через TProxy (при условии, что inbound принимает оба протокола).
- Режимы `TProxy` и `Hybrid` требуют модулей ядра `xt_TPROXY` и `xt_socket`. Если они нужны хотя бы одной из политик (основной или force-пути), XKeen проверяет их наличие при запуске.
- Трафик force-пути не перехватывается основной политикой XKeen, даже если режимы политик различаются.
- Для всех режимов force-пути используются общие метка и таблица маршрутизации XKeen. Отдельная таблица для `xkeen_full` не создаётся.

Текущий режим и причина отказа (если force-путь не активен) показывает `xkeen -dscp`.

### Имена inbound/listener

XKeen не использует хардкод порта и определяет его автоматически по имени (тегу):

| Назначение | Имена (в порядке поиска) |
|---|---|
| Redirect (TCP) | `force-proxy-redirect`, `force-proxy` |
| TProxy | `force-proxy-tproxy`, `force-proxy` |

Общее имя `force-proxy` подходит для одного inbound/listener: XKeen определяет его тип по настройкам. Для `Hybrid` нужны два отдельных объекта с разными именами. Раздельные имена проще читать и диагностировать, поэтому они рекомендуются в любом режиме.

Порт `1191` в примерах приведён только для иллюстрации.

Правило роутинга пользователь добавляет самостоятельно. XKeen не изменяет автоматически `routing.rules` и `outbounds`.

### Примеры для Xray

Примечание: примеры рассчитаны на актуальное ядро Xray-core (`"protocol": "tunnel"`, `"allowedNetwork"`). Для старого ядра замените на `"protocol": "dokodemo-door"` и `"network"`.

#### Hybrid

```json
    {
      "port": 1191,
      "protocol": "tunnel",
      "settings": {
        "allowedNetwork": "tcp",
        "followRedirect": true
      },
      "tag": "force-proxy-redirect"
    },
    {
      "port": 1191,
      "protocol": "tunnel",
      "settings": {
        "allowedNetwork": "udp",
        "followRedirect": true
      },
      "streamSettings": {
        "sockopt": {"tproxy": "tproxy"}
      },
      "tag": "force-proxy-tproxy"
    }
```

```json
      {
        "inboundTag": ["force-proxy-redirect","force-proxy-tproxy"],
        "outboundTag": "vless-reality"
      }
```

#### TProxy

```json
    {
      "port": 1191,
      "protocol": "tunnel",
      "settings": {
        "allowedNetwork": "tcp,udp",
        "followRedirect": true
      },
      "streamSettings": {
        "sockopt": {"tproxy": "tproxy"}
      },
      "tag": "force-proxy"
    }
```

```json
      {
        "inboundTag": ["force-proxy"],
        "outboundTag": "vless-reality"
      }
```

### Примеры для Mihomo

`proxy` можно указать прямо в listener либо через правило `IN-NAME,<listener>,<proxy>` в `rules`. XKeen включает force-путь для Mihomo только если для каждого нужного listener'а найден корректный `type`, валидный `port` и задан `proxy` одним из этих способов. Имена `ProxyTCP`, `ProxyUDP`, `ProxyTCPUDP` должны совпадать с именами существующих исходящих прокси или proxy-group в конфигурации Mihomo.

#### Hybrid

```yaml
listeners:
  - name: force-proxy-tproxy
    type: tproxy
    port: 1191
    udp: true
    proxy: ProxyUDP
  - name: force-proxy-redirect
    type: redir
    port: 1192
    proxy: ProxyTCP
```

или

```yaml
listeners:
  - name: force-proxy-tproxy
    type: tproxy
    port: 1191
    udp: true
  - name: force-proxy-redirect
    type: redir
    port: 1192

rules:
  - IN-NAME,force-proxy-tproxy,ProxyUDP
  - IN-NAME,force-proxy-redirect,ProxyTCP
```

Для `Hybrid` правило `IN-NAME` должно быть задано отдельно для каждого listener'а.

#### TProxy

```yaml
listeners:
  - name: force-proxy
    type: tproxy
    port: 1191
    udp: true
    proxy: ProxyTCPUDP
```

или

```yaml
listeners:
  - name: force-proxy
    type: tproxy
    port: 1191
    udp: true

rules:
  - IN-NAME,force-proxy,ProxyTCPUDP
```

### Маркировка трафика в Windows

Для приложений Windows можно использовать QoS Policy, задавая нужную DSCP-метку конкретному исполняемому файлу. Для `DSCP 61` это позволяет принудительно отправлять трафик приложения через выбранный прокси-маршрут. Для всех устройств целиком используйте политику `xkeen_full`.
