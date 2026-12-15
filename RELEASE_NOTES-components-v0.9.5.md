# IT Assistant components v0.9.5

Отдельный предварительный релиз пакетов компонентов публичного дистрибутива
IT Assistant. Исходный код приложения в релиз не входит.

## Состав

- Whisper large-v3-turbo FP16 (2 части) — MIT.
- Whisper small INT8 — MIT.
- Silero VAD — MIT.
- Gemma 4 E4B IT Q4_K_M (4 части) — Gemma Terms of Use.
- llama.cpp b13269 CPU — MIT.
- llama.cpp b13269 CUDA 12.4 — MIT + NVIDIA CUDA EULA.
- CUDA Runtime 12.4 (cudart/cuBLAS/cuBLASLt, Attachment A) — NVIDIA CUDA EULA.
- `manifest.json`, `release-manifest.json`, `SHA256SUMS.txt`, `LICENSE`, `NOTICE`,
  `licenses/*`, скрипты ручной установки и `it-assistant-manual-install.zip`.

## Закрытый контур

Манифест ссылается только на релиз `components-v0.9.5` репозитория
`kombat13/it-assistant-distr`. Репозиторий публичный: скачивание не требует
авторизации GitHub и токена. Gemma распространяется с Gemma Terms of Use и
обязательным принятием условий; NVIDIA CUDA Runtime — только библиотеки
Attachment A, без драйверов и полного CUDA Toolkit.
