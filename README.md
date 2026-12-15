# IT Assistant — публичный репозиторий дистрибутива

Дистрибутив IT Assistant v0.9.5: установщик Windows x64 и семь автономных
компонентов (STT, VAD, локальная LLM Gemma и вычислительные движки llama.cpp
CPU/CUDA + CUDA Runtime). Исходный код приложения, история разработки,
пользовательские данные, токены и журналы в этом репозитории не размещаются.

Большие бинарные файлы не хранятся в истории Git (см. `.gitignore`) и
публикуются только как assets GitHub Releases.

## Скачивание установщика

Прямая ссылка на установщик (предварительный релиз `v0.9.5`):

https://github.com/kombat13/it-assistant-distr/releases/download/v0.9.5/IT-Assistant-Setup.exe

Страница релиза установщика: https://github.com/kombat13/it-assistant-distr/releases/tag/v0.9.5

Контрольные суммы: https://github.com/kombat13/it-assistant-distr/releases/download/v0.9.5/SHA256SUMS.txt

SHA-256 установщика `IT-Assistant-Setup.exe`:

`EF04FFBDDF3C25A4A6A6D04E74F6940818E1353A76AFB7C7497A844E49BACDDB`

Проверка файла одной строкой PowerShell:

`Get-FileHash ".\IT-Assistant-Setup.exe" -Algorithm SHA256`

## Установка

1. Скачайте `IT-Assistant-Setup.exe` и запустите без прав администратора.
2. На странице «Источник загрузки компонентов» выберите режим:
   - **Открытый контур** (по умолчанию): модели с Hugging Face, официальные
     GitHub Releases llama.cpp и официальные библиотеки производителей.
   - **Закрытый контур**: только GitHub Releases публичного репозитория
     `kombat13/it-assistant-distr`. Авторизация GitHub **не требуется** —
     репозиторий публичный. Страница «Доступ к GitHub» и токен нужны только при
     доступе к приватному репозиторию (отдельная отметка).
   - **Локальный комплект**: установка из локального каталога с manifest и
     пакетами без интернета и без токена.
3. Выберите профиль установки: рекомендуемый, минимальный или выборочный.
4. На странице «Проверка доступности компонентов» проверяются доступ к
   репозиторию/релизу `components-v0.9.5`, наличие всех assets и всех частей.
   При недоступности предлагаются повторная проверка, смена источника/состава или
   явное продолжение только с приложением.
5. Для Gemma подтвердите Gemma Terms of Use. Итоговая страница показывает статус
   каждого компонента; частичная установка не отображается как полная.

Приложение устанавливается в `%LOCALAPPDATA%\IT-Assistant`, права
администратора не требуются, пользовательские данные в `runtime/` сохраняются.

## Компоненты

Релиз компонентов: https://github.com/kombat13/it-assistant-distr/releases/tag/components-v0.9.5

| Компонент | Версия | Размер пакета | Лицензия | Каталог назначения |
|---|---:|---:|---|---|
| Whisper large-v3-turbo FP16 | 1.0.0 | 1 621 670 779 Б (2 части) | MIT | `runtime/models/stt/large-v3-turbo-fp16` |
| Whisper small INT8 | 1.0.0 | 486 216 988 Б | MIT | `runtime/models/stt/small-int8` |
| Silero VAD | 1.0.0 | 2 204 103 Б | MIT | `runtime/models/vad/silero_vad.onnx` |
| Gemma 4 E4B IT Q4_K_M | 1.0.0 | 5 335 289 664 Б (4 части) | Gemma Terms of Use | `runtime/models/llm` |
| llama.cpp CPU | b13269 | 50 711 675 Б | MIT | `runtime/engines/llama.cpp/cpu` |
| llama.cpp CUDA 12.4 | b13269 | 928 581 408 Б | MIT + NVIDIA CUDA EULA | `runtime/engines/llama.cpp/cuda` |
| CUDA Runtime (cudart/cuBLAS/cuBLASLt) | 12.4 | 574 218 502 Б | NVIDIA CUDA EULA Attachment A | `runtime/engines/llama.cpp/cuda-runtime` |

LLM-режим CUDA требует установленный драйвер NVIDIA; драйверы и полный CUDA
Toolkit в комплект не входят. CPU-режим llama.cpp работает без NVIDIA GPU.
Лицензии и уведомления находятся в каталоге `licenses/` (Gemma Terms, NVIDIA
CUDA EULA, NOTICE, MIT/LLVM-OpenMP).

## Ручная установка компонентов (без установщика и без сети)

1. Скачайте из релиза `components-v0.9.5` архив
   `it-assistant-manual-install.zip` и распакуйте в отдельный каталог — в нём
   находятся `manifest.json`, `release-manifest.json`, `SHA256SUMS.txt`,
   лицензии, скрипты и `components/<id>/` с `package.json` и `INSTALL.txt`.
2. Скачайте из того же релиза файлы пакетов (assets с именами из `manifest.json`)
   и положите их в соответствующие `components/<id>/`:

| Компонент | Файлы assets релиза |
|---|---|
| `stt-large-v3-turbo-fp16` | `stt-large-v3-turbo-fp16-1.0.0.zip.part001`, `...part002` |
| `stt-small-int8` | `stt-small-int8-1.0.0.zip` |
| `vad-silero` | `silero_vad.onnx` |
| `llm-gemma4-e4b-q4-k-m` | `gemma-4-E4B-it-Q4_K_M.gguf.part001` … `part004` |
| `llama-server-cpu` | `llama-server-cpu-b13269.zip` |
| `llama-server-cuda` | `llama-server-cuda-b13269.zip` |
| `cuda-runtime` | `cuda-runtime-12.4.zip` |

Для офлайн-режима мастера и проверки `Verify-Bundle.ps1` скачайте
`IT-Assistant-Setup.exe` в корень этого же каталога (запускать установщик при
ручной установке компонентов не обязательно); затем его можно выбрать в поле
«Каталог локального комплекта».

3. Проверьте целостность одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\Verify-Bundle.ps1"`

4. Установите все компоненты одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\Install-Components.ps1" -InstallRoot "$env:LOCALAPPDATA\IT-Assistant"`

Только выбранные компоненты одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\Install-Components.ps1" -Components llama-server-cpu,llama-server-cuda,cuda-runtime -InstallRoot "$env:LOCALAPPDATA\IT-Assistant"`

Отдельный пакет ставится своим скриптом из каталога компонента (для разделённых
архивов рядом лежит `Combine-And-Install.ps1`, который объединяет части,
проверяет SHA-256 и распаковывает):

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\components\cuda-runtime\Install-Component.ps1" -InstallRoot "$env:LOCALAPPDATA\IT-Assistant"`

Скрипты проверяют SHA-256 частей и целого архива, распаковывают в точный каталог
назначения, проверяют SHA-256 каждого файла и формируют запись в
`manifests/installed.json`. Приложение автоматически обнаруживает корректно
распакованные компоненты по SHA-256 даже без `installed.json`; нажмите
«Настройки → Компоненты и загрузка → Обновить список компонентов» — перезапуск
не требуется. Уже установленные совместимые компоненты не скачиваются повторно.

Точные инструкции по каждому пакету — в `components/<id>/INSTALL.txt` и
`INSTALL.md`.

## Публикация (для сопровождающего)

Публикация выполняется скриптом `Publish.ps1` через GitHub CLI (`gh`), после
`gh auth login`. Скрипт проверяет SHA-256, лицензии, отсутствие запрещённых
файлов и частей >1500 МиБ, создаёт prerelease `components-v0.9.5` и `v0.9.5`,
загружает assets без перезаписи существующих файлов и проверяет их наличие,
размеры, контрольные суммы и доступность без авторизации.

Пробный запуск без публикации одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\Publish.ps1" -DryRun`

Публикация одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\Publish.ps1"`

Проверка уже опубликованных релизов одной строкой:

`powershell -NoProfile -ExecutionPolicy Bypass -File ".\Publish.ps1" -VerifyOnly`

## Безопасность и данные

- В Git хранятся только текстовые manifest, контрольные суммы, лицензии,
  скрипты и документация; бинарные пакеты, установщик и архивы исключены
  `.gitignore` и доступны только через GitHub Releases.
- В репозиторий и релизы не включаются исходный код приложения, история
  основного репозитория, пользовательские настройки, логи, записи, архивы,
  токены и конфиденциальные файлы.
- Публичный репозиторий дистрибутива не требует авторизации для скачивания.
