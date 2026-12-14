# PulseControl

Управление домашним ПК с iPhone: включение (Wake-on-LAN), выключение, перезагрузка, сон, блокировка, громкость, просмотр экрана (read-only).

## Архитектура

- **iOS клиент** (`ios/`): Swift + SwiftUI, MVVM, deployment target iOS 17+, целевое устройство iPhone 14 Pro Max (iOS 26+). Без сторонних зависимостей.
- **ПК агент** (`agent/`): Go, REST API, служба Windows, токен-авторизация. Слушает только на Tailscale/локальном интерфейсе.
- **Wake Helper** (`helper/`): Опциональный Go-сервис для удалённого пробуждения через HTTPS (Этап 3).
- **Документация** (`docs/`): WOL.md, настройки, диагностика.

## Сборка iOS приложения

Сборка происходит в GitHub Actions на macOS-раннере:

1. XcodeGen генерирует `.xcodeproj` из `ios/project.yml`
2. `xcodebuild` с `CODE_SIGNING_ALLOWED=NO` собирает неподписанное приложение
3. Результат упаковывается в `.ipa` и загружается как артефакт

### Локальная проверка (только Go)

```bash
cd agent && go mod tidy
cd ../helper && go mod tidy
```

### Запуск CI

```bash
git push origin main
gh run watch  # следить за сборкой
```

При падении: `gh run view --log-failed` → исправление → повтор (до 8 итераций).

## Установка на iPhone (после успешной сборки)

1. Скачать `.ipa` из GitHub Actions артефактов
2. Подписать через **Feather** (sideload)
3. Установить на iPhone

> ⚠️ Бесплатная подпись действует 7 дней. Платный Apple Developer аккаунт не требуется.

## Установка агента на ПК

1. Собрать `agent.exe` (Go)
2. Настроить `agent/config.yaml` (токен, порт, интерфейс)
3. Установить как службу Windows: `agent.exe install`
4. Запустить: `agent.exe start` или через `services.msc`

## Wake-on-LAN (Этап 3)

Четыре взаимозаменяемых способа (WakeProvider):
- **A) Router UDP forward** — magic packet на внешний IP/DDNS + порт, роутер пробрасывает на broadcast через статическую ARP
- **B) Router HTTP webhook** — настраиваемый HTTP-запрос к API роутера
- **C) Local broadcast** — прямой broadcast в LAN (запасной вариант дома)
- **D) External wake-helper** — HTTPS к отдельному всегда-включённому устройству (опционально)

Подробнее: [docs/WOL.md](docs/WOL.md)

## Требования к ПК

- Ethernet (Wi-Fi WOL почти не работает)
- BIOS: Wake on LAN/PCIe включён, ErP/EuP отключён
- Windows: быстрый запуск отключен, драйвер NIC — Wake on Magic Packet + «Разрешить выводить из ждущего режима»
- Резерв IP в DHCP + статическая ARP-привязка на роутере (для способа A)

## Сеть

Управление (shutdown/volume/экран) работает через **Tailscale** — iPhone и ПК в одной tailnet. Приложение просто ходит на адрес из настроек, ничего не зная про Tailscale.

## Лицензия

MIT