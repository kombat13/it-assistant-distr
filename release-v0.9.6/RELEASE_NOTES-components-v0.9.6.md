# IT Assistant components v0.9.6

Отдельный prerelease пакетов компонентов (не стабильный релиз приложения v1.0.0).
В этом релизе публикуется только новый компонент Vulkan и обновлённый manifest;
неизменившиеся модели и движки остаются в релизе `components-v0.9.5`.

## Новое в v0.9.6

- llama.cpp b13269 Vulkan (`llama-server-vulkan`, MIT + LLVM OpenMP) — официальная
  сборка `llama-b13269-bin-win-vulkan-x64.zip` из ggml-org/llama.cpp, Windows x64.
  Использует системный драйвер Vulkan (`vulkan-1.dll`), не требует Vulkan SDK,
  Visual Studio, Python, LM Studio и прав администратора. Драйверы не
  устанавливаются и не обновляются. Подходит для AMD и Intel GPU, в том числе UMA.
- `manifest.json` — единый манифест v0.9.6: ссылки на новые assets
  `components-v0.9.6` для Vulkan и на существующие assets `components-v0.9.5`
  для STT, VAD, Gemma, CPU/CUDA и CUDA Runtime.
- `SHA256SUMS.txt`, `LICENSE`, `NOTICE`, `licenses/*` — контрольные суммы и
  лицензионные документы.

## Существующие компоненты (не перепубликуются)

- Whisper large-v3-turbo FP16 (`stt-large-v3-turbo-fp16` 1.0.0, MIT) — 2 части.
- Whisper small INT8 (`stt-small-int8` 1.0.0, MIT).
- Silero VAD (`vad-silero` 1.0.0, MIT).
- Gemma 4 E4B IT Q4_K_M (`llm-gemma4-e4b-q4-k-m` 1.0.0, Gemma Terms of Use) — 4 части.
- llama.cpp b13269 CPU (`llama-server-cpu`, MIT) — официальная сборка ggml-org/llama.cpp Windows x64.
- llama.cpp b13269 CUDA 12.4 (`llama-server-cuda`, MIT + NVIDIA CUDA EULA) — официальная сборка.
- CUDA Runtime (`cuda-runtime` 12.4, NVIDIA CUDA EULA Attachment A) — cudart64_12, cublas64_12, cublasLt64_12.

## Условия распространения

- Gemma: использование и распространение регулируются Gemma Terms of Use; полный текст и уведомление включены в `licenses/`. Устанавливая компонент, пользователь подтверждает принятие условий.
- NVIDIA CUDA Runtime: только распространяемые библиотеки из Attachment A; драйвер NVIDIA и полный CUDA Toolkit не входят.
- llama.cpp: MIT, Copyright (c) 2023-2026 The ggml authors; сборки не из LM Studio.
- Whisper / Silero VAD: MIT.
- Whisper STT остаётся CPU-реализацией; поддержка Vulkan для STT не заявляется.

## Проверка

Все файлы проверены по SHA-256. Публичный закрытый контур проверяет прямые
Release Assets GitHub без обязательного GitHub API и поддерживает системный
прокси Windows (включая PAC). Репозиторий `kombat13/it-assistant-distr`;
закрытый контур не обращается к Hugging Face, PyPI, NVIDIA Download и
сторонним GitHub-репозиториям.
