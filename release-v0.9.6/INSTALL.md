# IT Assistant — установка и публикация компонентов

Документ описывает установку v0.9.6 в открытом и закрытом контуре, установку без
интернета, ручную установку компонентов, подготовку/обновление пакетов,
авторизацию GitHub и публикацию новых версий компонентов. Все команды PowerShell
приведены в одну строку. Пользовательские данные, журналы, записи, токены и
настройки разработчика в пакеты и релизы не включаются.

## 0. v0.9.6 — Vulkan, обновление и сетевые ограничения

- Новый компонент `llama-server-vulkan` (официальный архив llama.cpp b13269
  `llama-b13269-bin-win-vulkan-x64.zip`, MIT) устанавливается в
  `runtime/engines/llama.cpp/vulkan`, доступен во всех трёх источниках
  (`internet`/`github`/`offline`), мастере, preflight, рекомендуемом профиле и
  ручных скриптах. Vulkan SDK, Visual Studio, Python, LM Studio и права
  администратора не требуются; используется системный драйвер, драйверы не
  устанавливаются и не обновляются.
- Рекомендуемый профиль: NVIDIA с рабочим CUDA → CUDA; AMD/Intel с
  подтверждённым Vulkan → Vulkan (без CUDA Runtime для AMD); иначе CPU.
  Whisper small INT8 CPU остаётся рекомендуемым STT; Vulkan для STT не заявлен.
- Сетевые проверки: системный прокси Windows (реестр/окружение) и PAC через
  WinHTTP, TLS не отключается; публичные Release Assets проверяются прямыми
  ссылками без обязательного GitHub API; таймаут одной проверки 8 с; UI
  показывает текущий проверяемый компонент, отмену, кнопки «Открыть ссылки в
  браузере» и «Локальная установка» (поле каталога с `manifest.json` и
  пакетами). При таймауте скачайте файлы из прямых ссылок в браузере и укажите
  каталог в локальной установке.
- Публичный репозиторий `kombat13/it-assistant-distr`: неизменившиеся
  компоненты остаются в prerelease `components-v0.9.5`; новый prerelease
  `components-v0.9.6` содержит только Vulkan-пакет и обновлённый `manifest.json`.
  Новый manifest уже ссылается на существующие assets `components-v0.9.5`.
- Обновление v0.9.5 → v0.9.6: запустите новый `IT-Assistant-Setup.exe` поверх
  существующей установки (тот же `%LOCALAPPDATA%\IT-Assistant`). Установщик
  заменяет приложение и манифест, не удаляя `runtime/`: Gemma, Whisper, Silero,
  настройки, архивы, записи и установленные CPU/CUDA/CUDA Runtime остаются;
  дополнительно загружается только `llama-server-vulkan` (или установите его
  кнопкой «Установить Vulkan» / из локального пакета). Повторная загрузка Gemma,
  Whisper и Silero не требуется.
- Ручная установка только Vulkan из локального комплекта одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\Install-Components.ps1" -Components llama-server-vulkan -InstallRoot "$env:LOCALAPPDATA\IT-Assistant"`

- Команды сборки/манифеста для v0.9.6 (одной строкой):

`.\.venv\Scripts\python.exe scripts\prepare_components.py --build; .\.venv\Scripts\python.exe scripts\write_release_manifest.py --app-zip runtime/distribution/IT-Assistant-App-win-x64.zip --output packaging/manifests/release.json --version 0.9.6 --components packaging/manifests/components.json`

- В таблице компонентов ниже добавьте строку:
  `llama-server-vulkan` → `runtime/engines/llama.cpp/vulkan`, zip, MIT +
  LLVM OpenMP, `NOTICE-VULKAN.txt`.

## 1. Установка на домашнем компьютере (открытый контур)

1. Запустите `IT-Assistant-Setup.exe` без прав администратора.
2. На странице «Источник загрузки компонентов» оставьте «Открытый контур (по
   умолчанию)»: модели загружаются с Hugging Face по закреплённым ревизиям,
   вычислительные движки — из официальных GitHub Releases ggml-org/llama.cpp
   b13269, библиотеки CUDA — из официального пакета llama.cpp.
3. Выберите профиль: рекомендуемый, минимальный или выборочный.
4. На странице «Проверка доступности компонентов» убедитесь, что выбранные
   пакеты доступны. Если источник требует авторизации или принятия лицензии
   (Gemma Terms of Use), установщик явно сообщает об этом; для Gemma подтвердите
   условия на странице компонентов.
5. Завершите установку и запустите приложение. Если выбранные компоненты не
   установлены, итоговая страница показывает статус каждого компонента и не
   сообщает о полной установке.

Запуск установщика одной строкой:

`Start-Process ".\IT-Assistant-Setup.exe"`

## 2. Установка в закрытом контуре (GitHub Releases kombat13/it-assistant-distr)

Все автоматически загружаемые компоненты поступают только из GitHub Releases
репозитория `kombat13/it-assistant-distr` (тег компонентов `components-v0.9.5`).
Разрешены необходимые GitHub API и официальные CDN GitHub Releases; обращения к
Hugging Face, PyPI, NVIDIA Download, сторонним GitHub-репозиториям и другим
внешним источникам исключены. Автоматического переключения на открытый контур
нет.

1. Запустите `IT-Assistant-Setup.exe` (из релиза или из `closed-contour`).
2. Выберите «Закрытый контур — GitHub Releases kombat13/it-assistant-distr».
3. Для публичного репозитория токен не нужен. Для приватного отметьте
   «Репозиторий приватный — требуется токен GitHub»: только в этом случае
   появляется страница «Доступ к GitHub». Токен маскируется, не передаётся
   аргументами и не пишется в журналы; сохранение — по желанию через Windows
   DPAPI в `manifests/github-token.bin`.
4. Перед установкой проверяются доступ к репозиторию, наличие релиза
   `components-v0.9.5`, всех release assets и всех частей разделённых архивов.
   При ошибке доступны: повторить проверку, изменить источник, изменить состав
   компонентов или явно продолжить установку только приложения.
5. Итоговая страница показывает статус каждого компонента: установлен, уже
   присутствовал, не выбран, ошибка, недоступен, отменён.

## 3. Установка без интернета (локальный комплект)

1. Используйте папку `closed-contour` (содержит установщик, manifest, пакеты,
   лицензии, `SHA256SUMS.txt`, скрипты и `INSTALL.md`) или распакованный
   локальный комплект.
2. Запустите `IT-Assistant-Setup.exe` и выберите «Локальный комплект (без
   интернета)».
3. Укажите каталог комплекта кнопкой «Выбрать…» или в поле пути (если рядом с
   установщиком есть `components`, каталог подставляется автоматически).
4. Установщик проверяет только локальные файлы и размеры; сеть и токен GitHub не
   используются. Перед началом установки проверяется наличие всех частей.
5. Выбранный источник и каталог сохраняются в настройках установленного
   приложения (`manifests/install-preferences.json`) и применяются однократно;
   изменить режим можно в «Настройки → Компоненты и загрузка».

Проверка целостности комплекта одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\closed-contour\Verify-Bundle.ps1"`

## 4. Ручная установка компонентов (без установщика, токена GitHub и интернета)

Полный локальный комплект (все одобренные компоненты) одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\Install-Components.ps1" -InstallRoot "$env:LOCALAPPDATA\IT-Assistant"`

Только выбранные компоненты одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\Install-Components.ps1" -Components llama-server-cpu,llama-server-cuda,cuda-runtime -InstallRoot "$env:LOCALAPPDATA\IT-Assistant"`

Отдельный пакет из его каталога одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\components\cuda-runtime\Install-Component.ps1" -InstallRoot "$env:LOCALAPPDATA\IT-Assistant"`

Для разделённых архивов в каталоге пакета лежит `Combine-And-Install.ps1`: он
объединяет части, проверяет SHA-256 каждой части и целого архива, распаковывает
архив и проверяет SHA-256 каждого файла. Скрипт `Install-ComponentPackage.ps1`
также поддерживает `-NoRegistry`, если запись `installed.json` не нужна.

Точные каталоги распаковки (относительно корня установки IT Assistant, по
умолчанию `%LOCALAPPDATA%\IT-Assistant`):

| Компонент | Каталог назначения | Формат |
|---|---|---|
| `stt-large-v3-turbo-fp16` | `runtime/models/stt/large-v3-turbo-fp16` | 2 части zip |
| `stt-small-int8` | `runtime/models/stt/small-int8` | zip |
| `vad-silero` | `runtime/models/vad/silero_vad.onnx` | одиночный файл |
| `llm-gemma4-e4b-q4-k-m` | `runtime/models/llm` (файл `gemma-4-E4B-it-Q4_K_M.gguf`) | 4 части GGUF |
| `llama-server-cpu` | `runtime/engines/llama.cpp/cpu` | zip |
| `llama-server-cuda` | `runtime/engines/llama.cpp/cuda` | zip |
| `llama-server-vulkan` | `runtime/engines/llama.cpp/vulkan` | zip |
| `cuda-runtime` | `runtime/engines/llama.cpp/cuda-runtime` | zip |

Каждый каталог компонента содержит `INSTALL.txt` с версией, лицензией, SHA-256,
списком файлов и инструкцией. После ручной распаковки откройте в приложении
«Настройки → Компоненты и загрузка → Обновить список компонентов» (кнопка также
есть в «Распознавании речи» и «Языковых моделях»). Приложение автоматически
обнаруживает корректные файлы по SHA-256 даже при отсутствии
`manifests/installed.json`, создаёт запись о компоненте и обновляет готовность
без перезапуска. Корректные локальные компоненты повторно не скачиваются.

## 5. Подготовка и обновление пакетов

1. `scripts/prepare_components.py` переиспользует существующие проверенные
   пакеты и не скачивает их повторно. Новые движки собираются из официальных
   архивов llama.cpp при `--build`.
2. Для каждого компонента фиксируются версия, официальный источник, лицензия,
   размер, SHA-256, список файлов, зависимости, целевой каталог, требования к
   оборудованию, источники для `internet`/`github`/`offline` и статус
   доступности.
3. Крупные пакеты делятся на части ≤1500 МиБ; большие бинарные файлы не
   добавляются в обычную историю Git.
4. Подготовка и пересборка манифеста одной строкой:

`.\.venv\Scripts\python.exe scripts\prepare_components.py --build`

5. Обновление release-манифеста и каталога Inno одной строкой:

`.\.venv\Scripts\python.exe scripts\write_release_manifest.py --app-zip runtime/distribution/IT-Assistant-App-win-x64.zip --output packaging/manifests/release.json --version 0.9.6 --components packaging/manifests/components.json`

6. Пересборка приложения/установщика и автономного комплекта одной строкой:

`.\scripts\build_app.ps1; .\scripts\build_installer.ps1 -SkipBuild; .\.venv\Scripts\python.exe scripts\build_closed_contour.py`

## 6. Авторизация GitHub

- Публичный репозиторий: токен не требуется.
- Приватный репозиторий: авторизуйте GitHub CLI командой `gh auth login` или
  используйте fine-grained token с доступом Contents: Read к
  `kombat13/it-assistant-distr`. Токен вводится только на странице «Доступ к GitHub»
  (появляется при закрытом контуре и отметке приватного репозитория) либо
  сохраняется приложением через Windows DPAPI.
- Не извлекайте токены из чужих программ, не запрашивайте токен через чат и не
  записывайте его в файлы проекта, журналы или аргументы командной строки.
- Закрытый контур использует только GitHub API/CDN и URL репозитория
  `kombat13/it-assistant-distr`; локальный комплект токен не использует.

## 7. Публикация новых версий компонентов

1. Обновите версии/пакеты, проверьте лицензии (`MODEL_LICENSES.md`): публикуются
   только компоненты со статусом `approved`; `blocked` не публикуются.
2. Выполните dry-run подготовки отдельного prerelease (staging в
   `runtime/distribution/release-components-<тег>/`, проверка SHA-256, лицензий,
   запрещённых файлов, частей ≤1500 МиБ) одной строкой:

`.\.venv\Scripts\python.exe scripts\publish_components.py`

3. Убедитесь, что тег не конфликтует с существующими релизами и тегами, и что
   manifest ссылается на нужный тег. Для v0.9.6 новый тег — `components-v0.9.6`
   (в нём публикуются только Vulkan-пакет и обновлённый manifest; скрипт
   `publish_components.py` проверяет, что неизменившиеся компоненты продолжают
   ссылаться на `components-v0.9.5` и не загружаются повторно).
4. Авторизуйте `gh` и опубликуйте отдельный prerelease (скрипт не перезаписывает
   существующий релиз и не меняет видимость репозитория) одной строкой:

`.\.venv\Scripts\python.exe scripts\publish_components.py --publish`

5. Проверьте наличие каждого asset, размеры, digest/контрольные суммы и ссылки
   manifest одной строкой:

`.\.venv\Scripts\python.exe scripts\publish_components.py --verify --download-verify`

Не публикуйте пользовательские настройки, логи, записи, архивы, токены,
конфиденциальные файлы и стабильный релиз приложения v1.0.0 без отдельного
согласования.

## 8. Лицензионные условия

- Gemma 4 E4B IT Q4_K_M: Gemma Terms of Use; тексты
  `packaging/licenses/Gemma-Terms-of-Use.txt` и `NOTICE-Gemma.txt` включаются в
  пакеты, релиз и локальный комплект; пользователь подтверждает принятие условий
  в мастере и на странице компонентов.
- `llama-server-cpu` / `llama-server-cuda` / `llama-server-vulkan`: MIT
  (llama.cpp), официальные сборки b13269 Windows x64; включены
  `llama.cpp-LICENSE`, `LICENSE-LLVM-OpenMP`; для Vulkan также
  `NOTICE-VULKAN.txt` (системный драйвер, Vulkan SDK не требуется).
- `cuda-runtime`: NVIDIA CUDA EULA Attachment A; только `cudart64_12.dll`,
  `cublas64_12.dll`, `cublasLt64_12.dll` из официального пакета llama.cpp;
  драйвер NVIDIA и полный CUDA Toolkit не входят; включены
  `NVIDIA-CUDA-EULA.txt` и `NOTICE-CUDA.txt`.
- Whisper и Silero VAD: MIT.

## Аудиодиагностика установленного приложения (v0.9.6 P0)

- В установленном приложении откройте «Настройки → Аудио»: для микрофона и
  системного звука отображаются native формат Windows, фактический формат
  открытого потока, каналы/частота/тип, уровень, состояние и попытки открытия.
- Кнопка «Сохранить отчёт диагностики» создаёт JSON и Markdown в
  `%LOCALAPPDATA%\IT-Assistant\runtime\diagnostics\audio\` без секретов,
  токенов и аудиозаписей. Python/VS Code/административные права не требуются.
- Настройки аудио по умолчанию: автоопределение формата — всегда; следование за
  системным устройством по умолчанию — включено; автовосстановление — включено;
  уведомления — включены; резервное устройство при ручном выборе — выключено.
  Для ручного выбора при отключении устройство ожидается; можно явно включить
  «Разрешить резервное устройство при ручном выборе».
- Обновление v0.9.5 → v0.9.6 сохраняет модели, настройки аудио, архив и записи;
  повторная загрузка Gemma, Whisper, Silero и движков не требуется.
