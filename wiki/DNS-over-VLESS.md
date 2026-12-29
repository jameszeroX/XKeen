# DNS-over-VLESS — направляем DNS-трафик через прокси Xray

> [!NOTE]
> Полная версия статьи: [jameszero.net/4773.htm](https://jameszero.net/4773.htm)

## Предварительные условия

У вас уже должен быть настроен и функционировать личный прокси-сервер Xray.

> [!IMPORTANT]
> **Замечание от пользователя:** во многих конфигурациях серверов Xray есть правило блокировки `"geoip:private"` для защиты от локальной маршрутизации. В него попадает дефолтный адрес DNS-резолвера `127.0.0.53`. Для нашей задачи это правило нужно удалить либо разрешить `127.0.0.53` в `direct` **выше** блокирующего правила.

## Структура конфигурации

Разобьём единый файл настроек xray **config.json** на файлы по разделам: **inbounds.json**, **outbounds.json**, **routing.json**, **dns.json**. Этих четырёх файлов достаточно для нашей задачи.

## Конфигурационные файлы

### inbounds.json

```json
{
  "inbounds": [
    {
      "protocol": "tunnel",
      "port": 53,
      "settings": {
        "allowedNetwork": "tcp,udp"
      },
      "tag": "dns"
    },
    {
      "protocol": "tunnel",
      "port": 1181,
      "settings": {
        "allowedNetwork": "tcp,udp",
        "followRedirect": true
      },
      "sniffing": {
        "enabled": true,
        "routeOnly": true,
        "destOverride": ["http","tls","quic"]
      },
      "streamSettings": {
        "sockopt": {"tproxy": "tproxy"}
      },
      "tag": "tproxy"
    }
  ]
}
```

> [!NOTE]
> В инструкции используются параметры актуального Xray-core: `"protocol": "tunnel"`, `"allowedNetwork": "tcp,udp"`. Для старого ядра замените их на `"protocol": "dokodemo-door"` и `"network": "tcp,udp"`.

### outbounds.json

```json
{
  "outbounds": [
    {
      "protocol": "vless",
      "settings": {
        "address": "***.***.***.***",
        "port": 443,
        "id": "****************************",
        "encryption": "none",
        "flow": "xtls-rprx-vision"
      },
      "streamSettings": {
        "network": "tcp",
        "security": "reality",
        "realitySettings": {
          "serverName": "*********",
          "publicKey": "****************************",
          "shortId": "********",
          "spiderX": "/"
        },
        "sockopt": {
          "domainStrategy": "ForceIP"
        }
      },
      "tag": "proxy"
    },
    {
      "protocol": "freedom",
      "streamSettings": {
        "sockopt": {
          "domainStrategy": "ForceIP"
        }
      },
      "tag": "direct"
    },
    {
      "protocol": "dns",
      "tag": "dns-out"
    }
  ]
}
```

### routing.json

```json
{
  "routing": {
    "rules": [
      {
        "inboundTag": ["dns-in"],
        "outboundTag": "proxy"
      },
      {
        "port": 53,
        "outboundTag": "dns-out"
      },
      {
        "domain": [
          "browserleaks",
          "ip.me"
        ],
        "outboundTag": "proxy"
      },
      {
        "network": "tcp,udp",
        "outboundTag": "direct"
      }
    ]
  }
}
```

### dns.json

В файле `dns.json` не станем разделять DNS-запросы на разные сервера, а направим их непосредственно на прокси-сервер внутри VLESS потока, опытные пользователи могут самостоятельно разделить их при необходимости. В объекте `hosts` привяжите домен вашего прокси-сервера к его IP, это не всегда обязательно, но настоятельно рекомендуется:

```json
{
  "dns": {
    "hosts": {
      "your_proxy_domain.com": "123.123.123.123"
    },
    "servers": [
      "127.0.0.53"
    ],
    "queryStrategy": "UseIP",
    "tag": "dns-in"
  }
}
```

Если у вас на сервере установлен xray версии 26.5.3 или новее, то по умолчанию он блокирует приватные адреса в исходящем direct-подключении и необходимо правильно настроить `finalRules`. Для панели `3x-ui` это можно сделать так:

<img src="images/finalRules_DoV.png" alt="3x-ui finalRules DoV">

Если используете "голое" ядро, то так:

```json
{
  "protocol": "freedom",
  "settings": {
    "finalRules": [
      {
        "action": "allow",
        "ip": [
          "127.0.0.53",
          "127.0.0.1"
        ]
      },
      {
        "action": "block",
        "ip": [
          "geoip:private"
        ]
      },
      {
        "action": "allow",
        "network": "tcp,udp"
      }
    ]
  },
  "tag": "direct"
}
```

> [!IMPORTANT]
> **Пояснение:** в `finalRules` разрешаем трафик для `127.0.0.53` и `127.0.0.1`, затем запрещаем остальные приватные адреса и разрешаем внешний трафик. Эта настройка делается **на сервере**, а не на роутере.

## Настройка роутера

Перейдите в CLI роутера (`http://192.168.1.1/a`), отключите встроенный DNS-сервер Keenetic и сохраните конфигурацию:

```sh
opkg dns-override
system configuration save
```

> [!WARNING]
> На этом этапе интернет временно пропадёт — это нормально. Если что-то пойдёт не так, отменить изменения можно командами:
>
> ```sh
> no opkg dns-override
> system configuration save
> ```

Пропишите в **«Интернет-фильтрах»** KeeneticOS один единственный DNS-сервер — локальный IP-адрес самого роутера с обязательным указанием порта `53`.

<img src="images/dns-override.png" alt="dns-override">

Для ядра `Mihomo` настройка DNS-over-VLESS может быть выполнена следующим кодом в конфиге:

```yaml
hosts:
  your_proxy_domain.com: 123.123.123.123

dns:
  enable: true
  listen: 0.0.0.0:53
  nameserver: 
    - 127.0.0.53#PROXY

proxy-groups:
  - name: PROXY
    type: select
    proxies:
      - 'VLESS'
```

## Результат

Запускаем или перезапускаем XKeen. Интернет должен появиться и DNS-запросы теперь обрабатываются вашим прокси-сервером.
