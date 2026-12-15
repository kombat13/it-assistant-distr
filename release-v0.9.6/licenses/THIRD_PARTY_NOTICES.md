# IT Assistant — сторонние компоненты

Этот файл сопровождает распространяемые модели и движки. Полные тексты
лицензий включены в пакеты компонентов и доступны по указанным ссылкам.

## Whisper (large-v3-turbo FP16, small INT8)

- Модели: `deepdml/faster-whisper-large-v3-turbo-ct2`, `Systran/faster-whisper-small`.
- Лицензия: MIT. Исходные веса OpenAI Whisper распространяются по MIT.
- Условия: сохранить уведомление об авторских правах и текст MIT при
  распространении моделей или их существенных частей.
- Источники: https://huggingface.co/deepdml/faster-whisper-large-v3-turbo-ct2 ,
  https://huggingface.co/Systran/faster-whisper-small ,
  https://github.com/openai/whisper/blob/main/LICENSE

## Silero VAD

- Лицензия: MIT, Copyright (c) 2020-present Silero Team.
- Источник: https://github.com/snakers4/silero-vad/blob/master/LICENSE

## llama.cpp

- Лицензия: MIT, Copyright (c) 2023-2026 The ggml authors.
- Источник: https://github.com/ggml-org/llama.cpp/blob/master/LICENSE
- Официальные сборки b13269 (Windows x64 CPU и CUDA 12.4) из
  https://github.com/ggml-org/llama.cpp/releases/tag/b13269 распространяются
  как часть IT Assistant вместе с `licenses/llama.cpp-LICENSE` и
  `licenses/LICENSE-LLVM-OpenMP`. Сборки из LM Studio не переупаковываются.

## NVIDIA CUDA Runtime

- Пакет `cuda-runtime` 12.4: `cudart64_12.dll`, `cublas64_12.dll`,
  `cublasLt64_12.dll` из официального архива
  `cudart-llama-bin-win-cuda-12.4-x64.zip` релиза ggml-org/llama.cpp b13269.
- Лицензия: NVIDIA CUDA Toolkit EULA, Attachment A (распространяемые файлы;
  полный текст `licenses/NVIDIA-CUDA-EULA.txt`, уведомление
  `licenses/NOTICE-CUDA.txt`).
- Распространение допускается только как часть приложения с дополнительной
  функциональностью и с включением уведомления NVIDIA. Драйвер NVIDIA и
  полный CUDA Toolkit не включаются.
- Источник: https://docs.nvidia.com/cuda/eula/index.html

## llama.cpp Vulkan

- Компонент `llama-server-vulkan`: официальная сборка llama.cpp b13269
  `llama-b13269-bin-win-vulkan-x64.zip` (ggml-org/llama.cpp).
- Лицензия: MIT (llama.cpp), LLVM OpenMP; полный текст в
  `licenses/llama.cpp-LICENSE` и `licenses/LICENSE-LLVM-OpenMP`, уведомление
  `licenses/NOTICE-VULKAN.txt`.
- Используется системный драйвер GPU и `vulkan-1.dll` Windows; Vulkan SDK,
  драйверы и права администратора не требуются и не устанавливаются.
- Whisper STT остаётся CPU-реализацией; Vulkan для STT не заявляется.

## Gemma

- Модель: Gemma 4 E4B IT, Q4_K_M (производный GGUF).
- Лицензия: Gemma Terms of Use.
- Условия: использование и распространение разрешены при соблюдении Gemma
  Terms of Use, включая запрещённые варианты использования. Пользователь
  принимает условия в мастере установки и при установке компонента; тексты
  `licenses/Gemma-Terms-of-Use.txt` и `licenses/NOTICE-Gemma.txt` включаются
  в пакеты, релиз и локальный комплект.
- Источник GGUF: https://huggingface.co/lmstudio-community/gemma-4-E4B-it-GGUF
  (закреплённая ревизия ba3d511128c36f7e39fe285956b5127cbd9c0637).
- Условия: https://ai.google.dev/gemma/terms

## MIT License (общий текст)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
