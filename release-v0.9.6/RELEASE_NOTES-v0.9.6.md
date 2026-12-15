# IT Assistant v0.9.6 — Vulkan backend и сетевая установка

Установщик Windows x64 (Inno Setup, без прав администратора):
`IT-Assistant-Setup.exe`.

Прямая ссылка:
https://github.com/kombat13/it-assistant-distr/releases/download/v0.9.6/IT-Assistant-Setup.exe

Проверка SHA-256: см. `SHA256SUMS.txt` в этом релизе.

## Что нового

- Компонент `llama-server-vulkan` — официальная сборка llama.cpp b13269 Windows x64
  Vulkan (MIT). Используется системный драйвер Vulkan (`vulkan-1.dll`); Vulkan SDK,
  Visual Studio, Python, LM Studio и права администратора не требуются. Драйверы
  не устанавливаются и не обновляются.
- Выбор backend `auto`/`cpu`/`cuda`/`vulkan` на существующем llama-server API и одной
  GGUF-модели. Приоритет: NVIDIA с рабочим CUDA → CUDA; AMD/Intel с подтверждённым
  Vulkan → Vulkan; иначе CPU. Ручной выбор GPU при нескольких адаптерах.
- Авто-распределение слоёв, процент offload → фактическое число слоёв конкретной
  модели, ручной `ngl`, обнаруженная выделенная/общая память UMA, фактический
  backend и состояние движка в настройках.
- Безопасный однократный fallback auto Vulkan → CPU с видимым уведомлением;
  принудительный Vulkan не переключается скрытно на CPU.
- Мониторинг: активный вычислительный backend и скорость генерации токенов в
  «Состоянии системы».
- Сетевая установка: системный прокси Windows и PAC (WinHTTP), TLS не отключается;
  прямые ссылки публичных GitHub Release Assets без обязательного GitHub API;
  ограниченные таймауты, отображение текущего компонента, отмена, открытие ссылок
  в браузере и переход к локальной установке.
- Мастер и рекомендуемый профиль: Vulkan для AMD/Intel при подтверждённом драйвере,
  без CUDA Runtime для AMD, Whisper small INT8 CPU остаётся рекомендуемым STT.
- Обновление v0.9.5 → v0.9.6 поверх существующей установки сохраняет модели,
  настройки, архивы, записи и установленные CPU/CUDA компоненты; повторная загрузка
  Gemma, Whisper и Silero не требуется.

## Обновление существующей установки v0.9.5

1. Закройте IT Assistant.
2. Запустите новый `IT-Assistant-Setup.exe` одной строкой:
   `Start-Process ".\IT-Assistant-Setup.exe"`
3. Установите в тот же каталог (`%LOCALAPPDATA%\IT-Assistant`).
4. Запустите приложение. Для Vulkan установите только `llama-server-vulkan`:
   кнопкой «Установить Vulkan» в «Языковые модели», из локального пакета или
   `Install-Components.ps1 -Components llama-server-vulkan` (см. `INSTALL.md`).
5. Проверьте «Языковые модели → Проверить работоспособность» и backend.

## Компоненты

Новые и изменившиеся файлы публикуются в prerelease `components-v0.9.6`
(`llama-server-vulkan-b13269.zip`, обновлённый `manifest.json`, SHA256SUMS,
лицензии и `it-assistant-manual-install.zip`). Неизменившиеся пакеты STT, VAD,
Gemma, llama.cpp CPU/CUDA и CUDA Runtime остаются в `components-v0.9.5`;
новый manifest ссылается на существующие release assets.

Режимы источника компонентов: открытый контур (по умолчанию), закрытый контур
(публичный репозиторий `kombat13/it-assistant-distr`) и локальный комплект.

## Ограничения

- Whisper STT остаётся CPU-реализацией; Vulkan для STT не заявляется.
- Проверка выполнена на Windows 11 с NVIDIA RTX 5070 Laptop и Intel Arc 140T
  (UMA smoke); реальный AMD GPU целевого ASUS HN7306EA-LX010X требует ручной
  приёмки. Тесты NVIDIA/Intel не являются подтверждением AMD.
- Публикация релизов выполняется только вручную после приёмки.
