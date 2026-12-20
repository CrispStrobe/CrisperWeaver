# CrisperWeaver

**On-device speech recognition + text-to-speech. No cloud required. 40+ model families, one app.**

CrisperWeaver is a cross-platform Flutter app for fully-offline audio transcription and speech synthesis. Drop in a file, paste a URL, or record with the mic — audio stays on the device. That is the default and the point of the app: every AI feature has an on-device path, nothing phones home, and there are no accounts or telemetry. Three things do use the network, all opt-in and all off until you turn them on: model downloads, cloud transcription, and the BYOK cloud cleanup/summarisation endpoint described below. The [web apps](#platforms) also run locally: CrispASR WASM and ONNX Runtime Web transcribe audio, and CrispASR synthesizes speech with Kokoro. Their first use downloads model weights; subsequent use can reuse the browser cache. Full offers explicitly selected cloud processing; Lite blocks remote AI processing. See [`PRIVACY.md`](PRIVACY.md). 40+ open-weight ASR families and 20+ TTS families are supported through a single unified engine ([CrispASR][crispasr]): Whisper (+ Distil-Whisper), Parakeet (TDT/CTC/RNNT variants + Japanese), Canary, Voxtral, Qwen3-ASR (+ Mega-ASR LoRA), Cohere, Granite (3.x + 4.1 family), FastConformer-CTC, Canary-CTC, Wav2Vec2 / HuBERT / Data2Vec, OmniASR (CTC + LLM + streaming), FireRed, Kyutai-STT, GLM-ASR, Moonshine (+ German variants), VibeVoice ASR, MiMo ASR, Gemma4-E2B (140+ languages), FunASR (+ 31-lang MLT), Paraformer-ZH, SenseVoice (built-in language ID) — plus Kokoro / VibeVoice / Qwen3-TTS (0.6B + 1.7B + VoiceDesign + Gwen-TTS) / Orpheus (+ German variants) / Chatterbox (+ Turbo + Kartoffelbox + Lahgtna Arabic) / IndexTTS / VoxCPM2 / CosyVoice3 / F5-TTS / Bark / CSM / Dia / FastPitch / MeloTTS / OuteTTS / Parler-TTS / Pocket TTS / SpeechT5 / KugelAudio / Piper for synthesis, Pyannote v3 for ML diarisation, FireRedPunc + fullstop-punc + BiLSTM truecaser for punctuation/capitalisation restoration, CLD3 + GlotLID + FastText LID-176 for text language detection, Silero LID for audio language detection, and FireRed/MarbleNet/Whisper-VAD-EncDec VAD options.

[crispasr]: https://github.com/CrispStrobe/CrispASR

![AGPL-3.0](https://img.shields.io/badge/license-AGPL--3.0-blue) ![Flutter 3.44](https://img.shields.io/badge/flutter-3.44-blue) ![macOS · Linux · Windows · iOS · Android · Web](https://img.shields.io/badge/platforms-macOS%20·%20Linux%20·%20Windows%20·%20iOS%20·%20Android%20·%20Web-lightgrey)

### Part of the Crisp ecosystem

| Project | Role |
|---|---|
| **[CrispASR](https://github.com/CrispStrobe/CrispASR)** | C++ ASR + TTS engine powering this app — 40+ ASR + 20+ TTS backends, CLI + C-ABI |
| **CrisperWeaver** | This app — Flutter GUI for CrispASR |
| **[CrispEmbed](https://github.com/CrispStrobe/CrispEmbed)** | Text embedding engine (ggml) — XLM-R, Qwen3-Embed, Gemma3, dense + sparse + ColBERT |
| **[Susurrus](https://github.com/CrispStrobe/Susurrus)** | Python ASR GUI with 9 backends (faster-whisper, mlx-whisper, voxtral, ...) |

---

## What you can do

- **Transcribe any audio file** — WAV / MP3 / FLAC decoded on-device, no ffmpeg required.
- **Batch-process multiple files** — drop many onto the window or onto the Batch Queue card, "Transcribe all" drains serially; each run lands in History.
- **Record from the mic** and transcribe live.
- **Paste a URL** to a remote file; CrisperWeaver downloads and processes it.
- **Drag and drop** files onto the transcription screen (desktop) or directly on the batch queue.
- **Receive shared audio** from the OS share sheet (Android / iOS / macOS).
- **[Dictate into other Android apps](#android-dictation-keyboard)** with the offline CrisperWeaver keyboard.
- **Choose your model family and quantisation** — q4_0 / q5_0 / q4_k / q5_k / q6_k / q8_0 variants plus f16 originals. Model picker filters by name, backend and language (ISO 639-1 throughout, so the voice chips and the language dropdown share one vocabulary); Model Management screen auto-probes HuggingFace to discover every available quant. A file that the catalogue and the live probe both know under two names is listed once, under the curated name.
- **Add from HuggingFace repo** — link-icon button on the Models screen accepts any `OWNER/NAME` HF repo (e.g. `cstr/voxtral-mini-3b-2507-GGUF`), lists the GGUF / .bin files under your chosen backend, and registers them as downloadable models. Mirror of `crispasr --hf-repo` on the CLI side; escape hatch for repos not yet in the baked catalogue.
- **Download and manage models** from a built-in browser — parallel queue, resume, SHA-1 verify, cancel, delete. Resume is byte-exact: a partial file is appended to only when the server confirms the offset (`206` + matching `Content-Range`), restarted on a `200` or a range mismatch, and the finished file is checked against the length the *server* reports rather than a catalogue estimate. Interrupting keeps what was already fetched; a checksum failure deletes and re-fetches once before it is reported. Companion files (codec / voice / tokenizer GGUFs) auto-download alongside their parent model, including for runtime-discovered HF quants.
- **Advanced decoding knobs** — translate-to-English (Whisper), beam search, initial-prompt vocabulary bias (huge win for domain audio), audio Q&A prompt for instruct-tuned LLM backends (Voxtral / Qwen3), source + target language pickers for true speech translation.
- **Tune the decoder live** — best-of-N slider (1–10, picks the highest-scoring of N decodes; works on every backend) and decoder temperature slider for every backend `crispasr_session_set_temperature` honours (canary, cohere, parakeet, moonshine, voxtral, qwen3, granite, glm-asr, gemma4, omniasr-llm, kyutai-stt).
- **Tune the VAD** — pick between Silero (bundled), FireRedVAD (F1 97.57%), MarbleNet, Whisper-VAD-EncDec; live sliders for threshold, min-speech-ms, min-silence-ms, speech-pad-ms.
- **Pick the diarisation method** — vad-turns (default, mono-friendly), pyannote (ML, GGUF), FoxNose (WeSpeaker embeddings + spectral clustering), stereo energy, stereo cross-correlation. The method and the minimum / maximum speaker counts are applied to the transcription itself, and every control carries help text explaining what it changes.
- **Pick the language-detection method** — Whisper-encoder LID (reuses an existing model) or Silero 95-langs (faster + smaller).
- **See live performance numbers** — real-time factor, words per second, wall-clock.
- **Get word-level timestamps** and language auto-detection (via Whisper).
- **Live captions & translation for talks and conferences** — fullscreen caption board, one colour per language, large adjustable type. Define translation paths per spoken language (German → English, English → German, French → German *and* English, …); the spoken language is detected per utterance (audio LID) or per sentence (text LID). Sentences are committed once the recogniser has moved past them and translated exactly once (a port of CrispASR's `--live-translate`), with a dimmed draft for the sentence in progress. Mic, system audio, or a recording replayed in real time; translators M2M-100, MADLAD, Hy-MT2 or Index-Translate, or Index-Echo translating Chinese speech directly. Each session lands in History, optionally with its recorded audio (and the dub) for replay.
- **Spoken translation, glossary, face to face** — optionally speak each finished translation aloud with a local TTS model (Kokoro / Piper; one voiced language, sentences queued without overlap, input muted while the dub plays). A translation glossary forces term pairs on live and Translate-screen translations (prompt instruction for translation LLMs, protected placeholders for M2M-100 / MADLAD / Opus-MT). A face-to-face layout splits the screen for two people across a table, the top half turned towards the person opposite.
- **Stream transcription** from long-running mic input — partial transcripts appear in the output card while you talk (10 s sliding window / 3 s step).
- **Watch long files transcribe in real time** — chunked Whisper splits >60 s files into 30 s windows and streams segments through as each finishes, instead of waiting until the end.
- **Export** to `.txt`, `.srt`, `.vtt`, `.json`, `.csv`, `.lrc` (lyrics), or `.wts` (Whisper Text Segments debug) through the system share sheet.
- **Review history** — every run is persisted as JSON and browseable / re-exportable, with speaker renames preserved across launches.
- **Rename diariser speakers** — tap a speaker chip in the output to override the auto-assigned label ("Speaker 1" → "Alice"); the new name persists in history.
- **See where storage went** — Settings → Storage breakdown lists per-backend disk usage with a one-click "delete all of X" action.
- **Diagnose with logs** — in-app viewer with filter / search / copy / export, optional file sink.
- **Synthesize speech (TTS)** — pick a downloaded TTS model + voice + codec on the *Synthesize* screen, type text, hit *Synthesize*; output plays in-app and saves as WAV. Advanced section adds trim-silence, 0.25×–4× speed slider, reference-transcript field for runtime voice cloning, and natural-language voice-design prompts (qwen3-tts VoiceDesign).
- **Translate text** — dedicated *Translate* screen wired to CrispASR's `crispasr_session_translate_text`. Pick from M2M-100 (100 langs, any-to-any), WMT21 Dense (en↔X, two separate checkpoints), or MADLAD-400 (419 langs); source/target language dropdowns with one-click swap, max-tokens slider, copy-to-clipboard.
- **Bake your own voice** — *Bake voice* screen drives CrispASR's `bake-chatterbox-voice-from-wav.py` via `Process.start`: pick a WAV reference, set the output filename, hit *Bake*. Stdout + stderr stream into a live tail panel + the in-app Log viewer; the resulting GGUF is dropped straight into the models directory so it shows up in the voicepack picker on the next open. Desktop-only — mobile has no Python runtime. Available from the cake icon in the *Synthesize* app-bar.
- **Restore punctuation** — FireRedPunc (ZH+EN) or fullstop-punc (EN/DE/FR/IT) toggle in Advanced Options; turns `wav2vec2 / fastconformer-ctc / firered-asr` lowercase output into properly punctuated text. Picker chooses which family runs when both are downloaded.
- **Use CrisperWeaver in English or German** — full i18n scaffold via `flutter_localizations`, 866 keys per locale covering every user-facing string (guarded by an ARB-consistency test).
- **Capture system audio** — "Transcribe what's playing in Zoom / YouTube / any app." ScreenCaptureKit on macOS 13+, `parec` on Linux, ffmpeg-WASAPI loopback on Windows, MediaProjection on Android 10+; iOS deliberately unsupported (Apple's sandbox forbids it).
- **Boost custom vocabulary** — chip list in Advanced Options; routed per-backend-class via `initial_prompt` (whisper / moonshine), `setAsk` prefix (audio-LLM backends), or no-op (CTC-style with explanatory helper text).
- **Edit any segment inline** — long-press → edit dialog. Edits update both AppState AND the on-disk history JSON so they survive a reload. Edited segments get a pencil-icon marker.
- **Search history** — substring filter on title + transcript with yellow-highlighted matches; auto-expand of matching entries.
- **Edit audio with waveform sync** — dedicated audio editor screen with trim / cut middle / split into chapters + an optional collapsible transcript pane on the same screen. Tap a segment → playhead jumps. Long-press a segment → Select / Trim to / Mark for split. Tap the waveform → matching segment highlights. Pure-Dart, no FFmpeg, identical on every platform.
- **Tidy any transcript** — pure-Dart deterministic pass (filler removal, repeat collapsing, sentence-case, punctuation fix, optional annotation strip) with a before/after preview of the first three segments. Optional opt-in LLM pass on top via a three-mode selector: **Off** (deterministic only), **Cloud** (bring your own OpenAI-compatible endpoint — OpenAI / Anthropic via proxy / OpenRouter / Groq / Cerebras / Together / local llama-server; key stays on device), or **Local** (point at a GGUF chat model on disk and run it on-device via Metal / CUDA / CPU through libcrispasr's chat ABI — no network, no API key, model stays warm across passes).
- **Summarise meetings** — Action Items / Key Topics / Decisions as structured Markdown, via either the cloud BYOK endpoint or the on-device chat model — same three-mode chooser as the cleanup pass.
- **Save presets** — bundle `(backend, modelId, language, AdvancedOptions)` into a named preset. One tap restores all four atomically. JSON-backed with schema-versioned migration so a stale preset on a newer build doesn't crash.
- **Push-to-transcribe from anywhere** — desktop-only system hotkey (macOS / Linux / Windows). Push-to-talk OR toggle behaviour; combo parser handles modifier aliases (cmd / command / win / super → meta, ctrl → control, option → alt).
- **Clone a voice in three steps** — guided wizard launched from the *Synthesize* screen: record 10 s OR pick a WAV → type the reference transcript → hand off to *Synthesize* with everything pre-populated, including a clone-capable model. A banner there names the reference clip in play, a non-WAV reference is flagged at the picker, and anything that would stop the clone (no reference transcript, a model that can't clone, an unreadable clip) is reported before the attempt instead of as a return code afterwards. Runs on top of the existing chatterbox / indextts / qwen3-tts-base / vibevoice runtime-cloning surface; cloned output carries the audible Art. 50(4) disclaimer.
- **Whisper subtitle formatting** — tokens-per-segment cap + split-on-word toggle in Advanced Options. Produces SRT-friendly short subtitle lines instead of long-paragraph segments. **Split-on-punct** additionally breaks at sentence-ending punctuation (. ! ?) — works with any backend, not just whisper.
- **Semantic transcript search** — search your history by meaning, not just keywords. When a small embedding model is downloaded (~23 MB), History search uses real vector embeddings (cosine similarity) instead of substring matching. Persisted embeddings avoid re-encoding. Cross-modal audio embeddings supported with larger models.
- **Subtitle overlay / teleprompter** — fullscreen always-on-top transparent overlay showing live streaming transcription as subtitles. Font size, position, and background controls. On macOS the window floats above other apps via platform channel.
- **Compare transcripts side by side** — re-transcribe the same audio with two models in parallel (two single-worker pools via `Future.wait`) and see a word-level diff with Jaccard similarity stats. Helps pick the best model for your domain.
- **Tag transcript segments** — annotate segments with bookmark, action-item, question, important, highlight, decision, or follow-up tags. Tags persist in history and render as emoji badges.
- **Keyboard-navigate transcripts** — J/K to jump segments, Space to play/pause, Enter to edit, Tab to jump to next low-confidence word. Desktop power-user feature.
- **Export to note-taking tools** — Obsidian (YAML frontmatter + timestamped bullets), Notion (speaker headers), Logseq (indented blocks), YouTube chapters (HH:MM:SS lines).
- **Watch a folder for new audio** — point CrisperWeaver at a directory and new audio files are auto-transcribed. Duplicate files are auto-skipped via audio fingerprinting. Desktop-only; configurable in Settings.
- **TTS pronunciation lexicon** — user-editable word-to-pronunciation override table for proper nouns, acronyms, and domain terms. Applied before TTS synthesis.
- **Detect chapters automatically** — topic-shift detection via vocabulary analysis, exportable as YouTube chapters or Podcasting 2.0 JSON.
- **Confidence heatmap** — toggle in the transcript output menu to color-code words by decoder confidence (background gradient: green → yellow → orange → red).
- **Synthetic content compliance** — every TTS-generated WAV is watermarked (native CrispASR spread-spectrum, upgradeable to AudioSeal neural watermark via GGUF; pure-Dart LSB fallback on older dylibs) and carries LIST INFO provenance metadata identifying it as AI-generated. MP3 exports carry ID3v2.3 TXXX frames for AI provenance (`AI_GENERATED`, `GENERATOR`, `AI_CONTENT_NOTICE`). Voice-cloned TTS output is prepended with a 3-beep 880 Hz audio disclaimer (EU AI Act Art. 50(4)). Post-embed watermark verification detects the watermark immediately after embedding and warns if absent. Consent attestation audit logging (`[CONSENT] ts=… model=… voice=… attestation="user consent"`) records every voice-cloned synthesis in the same format used by CrispASR and CrispTTS. Speaker enrollment requires explicit biometric consent (GDPR Art. 9); consent records are persisted and deleted alongside speaker profiles. Exports support an optional machine-readable disclosure notice. Audio-Q&A answers and machine translations are flagged on the segments themselves and persisted with the history entry, so a re-export months later still says what the text actually is instead of calling it a transcript. See *About → Synthetic Content Compliance* in the app.

## Supported models

One dispatcher (`CrispasrSession`) handles every backend; bundled `libcrispasr` reports at startup which are linked in the current build, and the *Models* screen filter chips group them by kind (`ASR / TTS / Voices / Codecs / Post-processors`), with a backend dropdown and a language dropdown on top. Under *Voices* a second chip row narrows by voice language ("German (de)"), reading the same tagged language data as the dropdown. The Model Management screen also probes CrispASR's built-in C-side registry on every open, so any backend the bundled libcrispasr knows about appears even if it isn't hardcoded in the app catalog.

### ASR

| Family                | Sizes                               | Languages                   | Notes                                |
| --------------------- | ----------------------------------- | --------------------------- | ------------------------------------ |
| **Whisper**           | tiny → large-v3 + q4_0/q5_0/q8_0    | 99                          | Word-level ts, lang-detect, streaming |
| **Distil-Whisper**    | distil-large-v3 (f16 / q5_0 / q4_k) | 99                          | ~6× faster than large-v3, ~50% smaller |
| **Parakeet** (NVIDIA) | TDT 0.6b v2/v3, 1.1b; CTC 0.6b/1.1b; TDT+CTC 110m/1.1b; RNNT 0.6b/1.1b; JA 0.6b | 25 EU (auto-detect) / JA | Fast, native word timestamps |
| **Canary** (NVIDIA)   | 1b-v2                               | 25 EU (explicit src/tgt)    | Speech translation X ↔ en             |
| **Dolphin** (DataoceanAI) | CN-Dialect small streaming (q4_k ~258 MB) | zh + 20+ Chinese dialects | No punctuation |
| **X-ASR**             | zh-en streaming Zipformer (q8_0 ~168 MB) | zh, en                  | Punctuated, cased |
| **Qwen3-ASR**         | 0.6b, 1.7b                          | 30 + 22 Chinese dialects    | Multilingual                          |
| **Mega-ASR**          | 1.7b (Qwen3-ASR + robustness LoRA)  | 30 + 22 Chinese dialects    | LoRA merged offline, qwen3 runtime    |
| **Cohere**            | 03-2026                             | 13                          | High-accuracy Conformer decoder       |
| **Granite Speech**    | 3.2-8b, 3.3-2b/8b, 4.0-1b, 4.1-2b   | en fr de es pt ja           | Instruction-tuned                     |
| **Granite Speech 4.1**| 2B / 4.1+ / 4.1-NAR                 | en fr de es pt ja           | Instruction-tuned + parallel decode  |
| **FastConformer-CTC** | small → xxlarge                     | en                          | Low-latency CTC                       |
| **Canary-CTC**        | 1b                                  | 25 EU                       | CTC variant of canary                 |
| **Voxtral Mini**      | 3B (2507), 4B realtime (2602)       | 8 / 13                      | Speech translation; realtime 4B       |
| **Wav2Vec2 / HuBERT / Data2Vec** | large-xlsr-53 (EN, DE, multi) + HuBERT-Large + Data2Vec-Base | per-model | Self-supervised CTC family |
| **OmniASR**           | CTC 300M/1B, LLM 300M/1B           | 1600+ languages             | CTC + LLM variants                    |
| **OmniASR LLM unlim.**| 300M v2 streaming                   | 1600+ languages             | Streaming, 15 s protocol, unlimited audio |
| **FireRed ASR2**      | aed-2b                              | zh / en                     | AED-style                             |
| **Kyutai STT**        | 1b                                  | en                          | Streaming-style                       |
| **GLM-ASR Nano**      | nano                                | multilingual                | GLM-family                            |
| **Moonshine**         | tiny / base + streaming + DE variants | en / de                   | Tiny CPU-friendly, BPE tokenizer companion |
| **VibeVoice ASR**     | large                               | multilingual                | Large multilingual ASR (~4.5 GB)      |
| **MiMo ASR**          | 2.5B + tokenizer companion          | en zh                       | XiaomiMiMo, two-file (model + codec)  |
| **Gemma4-E2B**        | 2B (q4_k)                           | 140+ languages              | USM Conformer + Gemma-4 35L          |
| **FunASR Nano**       | 2512 (f16 / q4_k), MLT 2512         | zh + en (nano) / multi (mlt)| Alibaba's compact ASR, 70-block SANM  |
| **Paraformer-ZH**     | base (f16 / q4_k / q8_0)            | zh                          | FunASR family, NAR Mandarin ASR       |
| **SenseVoice**        | small (f16 / q4_k / q8_0)           | zh en ja ko yue             | Built-in LID + use_itn punctuation    |
| **MOSS-Audio**        | 4B Instruct (q4_k ~3.8 GB)         | multilingual                | ASR + audio QA + scene description (Whisper enc + Qwen3 LLM) |

### TTS

| Family            | Sizes                          | Notes                                       |
| ----------------- | ------------------------------ | ------------------------------------------- |
| **Kokoro**        | 82M + voicepacks               | Multilingual, espeak-ng phonemiser bundled  |
| **VibeVoice**     | realtime 0.5B (f32 + tokenizer), 1.5B base | + voicepack via `setVoice`; 1.5B supports runtime WAV cloning |
| **Qwen3-TTS**     | 0.6B base + customvoice + codec, 1.7B base/CV/VoiceDesign, Gwen-TTS (Vietnamese) | Customvoice has 9 baked speakers; VoiceDesign + Parler-TTS accept natural-language voice descriptions via `setInstruct` |
| **Orpheus**       | 3B + SNAC codec + German variants (lex-au, Kartoffel natural/synthetic) | 8 baked English speakers; SNAC via `setCodecPath` |
| **Chatterbox**    | 850 MB base + turbo / nano / Finnish nano / Kartoffelbox (DE) / Lahgtna (Arabic) | T3 AR + S3Gen flow-matching; voice cloning via baked GGUF |
| **IndexTTS**      | 1.6 GB                          | GPT-2 AR + BigVGAN; zero-shot WAV cloning, ZH+EN |
| **VoxCPM2**       | q4_k (1.6 GB) + f16             | Tokenizer-free diffusion AR; zero-shot, 29 languages, 48 kHz native |
| **CosyVoice3**    | 0.5B (LLM + flow + HiFT + voices) | 9 languages + 18 Chinese dialects; zero-shot voice cloning |
| **F5-TTS**        | v1 Base (~953 MB)               | DiT flow-matching; zero-shot voice clone from 3-15 s WAV; non-commercial, development builds only |
| **Bark**          | small (~500 MB)                 | 3-stage GPT-2; multilingual, 10 German speakers             |
| **CSM**           | 1B (q4_k ~1.4 GB)              | Sesame CSM-1B conversational TTS, single EN voice           |
| **Dia**           | 1.6B (f16 ~3 GB) + DAC codec   | Dialogue TTS with `[S1]`/`[S2]` speaker tags, English       |
| **FastPitch**     | 60M (~120 MB)                   | NVIDIA non-autoregressive parallel TTS, deterministic, EN   |
| **MeloTTS**       | v2 (4 EN speakers) + v3 + BERT companion | VITS2, 44.1 kHz                            |
| **OuteTTS**       | 0.3 1B + WavTokenizer decoder   | OLMo-1B + VQ-GAN; voice clone via JSON speaker, EN; non-commercial, development builds only |
| **Parler-TTS**    | Mini v1.1 (~900 MB)             | Describe voice in natural language via `setInstruct`, EN    |
| **Pocket TTS**    | 100M (~124-220 MB)              | Kyutai continuous-latent AR; speaks in the voice of a reference WAV; EN, DE, ES, IT, PT |
| **SpeechT5**      | 80M (~300 MB)                   | Microsoft AR mel decoder + HiFi-GAN, EN                     |
| **Zonos**         | v0.1 (q4_k ~872 MB, f16 ~3.1 GB) + DAC codec | Zyphra 500M — emotion, pitch, rate control, 44.1 kHz (no voice cloning) |
| **FireRedTTS3**   | q4_k (~2.4 GB) + RedAE (~1.1 GB) | Zero-shot voice cloning, 24 languages + Chinese dialects |
| **Supertonic-3**  | f16 (~200 MB)                   | Non-autoregressive, 31 languages (pick one in Synthesize), 10 preset voices, 44.1 kHz |
| **KugelAudio**    | 0 Open (f16 ~14 GB)            | Large TTS model                                              |
| **Piper**         | 15-60 MB per voice              | VITS, 250+ community voices, 30+ languages                  |

### Post-processors

| Family            | Languages          | Notes                                       |
| ----------------- | ------------------ | ------------------------------------------- |
| **PCS**           | 47 languages       | All-in-one: punctuation + truecasing + sentence boundaries (XLM-R) |
| **FireRedPunc**   | ZH + EN            | BERT-based punctuation + capitalisation     |
| **Fullstop-punc** | EN / DE / FR / IT  | Multilingual punctuation restoration        |
| **Truecaser LSTM**| DE / EN / ES / RU  | BiLSTM character-level truecasing (97.9% F1 German) |

### Music transcription (Audio → MIDI)

Basic Pitch (~110 KB, fast), MT3 (multi-instrument, one MIDI track per
instrument), and for solo piano Onsets & Frames, hFT-Transformer and Piano
Transcription — behind *Show advanced features*.

### Diarisation / LID / VAD GGUFs

| Family                | Role                | Notes                                                       |
| --------------------- | ------------------- | ----------------------------------------------------------- |
| **Pyannote v3 seg**   | Diarisation         | ML segmentation, up to 3 speakers per slice                 |
| **TitaNet-Large**     | Speaker embedding   | 192-d L2-normalised; pair with enrolled speakers            |
| **Silero LID 95**     | Audio language ID   | 95-language classifier, ~16 MB GGUF — faster than Whisper LID |
| **ECAPA-TDNN LID**    | Audio language ID   | 107 languages, ~42 MB                                       |
| **FireRed LID**       | Audio language ID   | 120 languages, ~300 MB                                      |
| **CLD3**              | Text language ID    | 109 languages, ~440 KB — powers Translate auto-detect       |
| **GlotLID v3**        | Text language ID    | 2102 languages (ISO 639-3), ~250 MB                         |
| **FastText LID-176**  | Text language ID    | 176 languages, ~63 MB                                       |
| **FireRedVAD**        | VAD                 | F1 97.57%, ~3 MB                                            |
| **MarbleNet VAD**     | VAD                 | Small (~500 KB), EN/DE/FR/ES/RU/ZH                          |
| **Whisper-VAD-EncDec**| VAD (experimental)  | Japanese-trained (works on EN too), ~22 MB                  |

Downloads pull f16 from `ggerganov/whisper.cpp` and quantised variants from [`cstr/whisper-ggml-quants`][cstr] and other `cstr/*-GGUF` repos. Skip-checksum toggle in Settings for custom or mirrored GGUFs.

[cstr]: https://huggingface.co/cstr

## Platforms

| Platform | State                                                                 |
| -------- | --------------------------------------------------------------------- |
| macOS    | ✅ Released — `.app.zip`, Metal-enabled, all 24+ backend dylibs (incl. kokoro / orpheus / mimo-asr) bundled, espeak-ng auto-bundled for kokoro phonemisation |
| Linux    | ✅ Released — `.tar.gz` bundle                                         |
| Windows  | ✅ Released — portable `.zip` + installable `.msix` with Explorer "Open With" registration for audio + subtitle types |
| Android  | ✅ Released — real-ASR APK (`arm64-v8a`) with `libwhisper.so` cross-built in CI. External models dir picker requests "All files access" runtime permission (Android 11+) so reinstalls don't lose access to `/storage/emulated/0/...` paths. |
| iOS      | ⚠️ Unsigned IPA — sideload via [SideStore](https://sidestore.io/) / AltStore / Feather |
| Web (PWA) | ✅ Live at [`crisperweaver-web.vercel.app`](https://crisperweaver-web.vercel.app/) — Local ASR via CrispASR WASM or ONNX Runtime Web; local Kokoro TTS via CrispASR WASM. Full builds also offer opt-in CrispASR Cloud. Client-side text embeddings via CrispEmbed WASM (~19 MB model, ~50-100ms/sentence). Auto-deploys from GitHub Actions. |

Roadmap and blockers: see [`PLAN.md`](PLAN.md).

---

## Building

### Prerequisites

- Flutter 3.38.x (`stable`)
- Xcode + CocoaPods for iOS / macOS
- JDK 17 + Android SDK for Android
- CMake + a C++ toolchain to build `libwhisper` from CrispASR
- Optional: Metal (macOS), CUDA / Vulkan (Linux/Windows), Core ML (iOS), NNAPI (Android)

### Clone the repos side-by-side

```bash
mkdir crisperweaver && cd crisperweaver
git clone https://github.com/CrispStrobe/CrispASR.git
git clone https://github.com/CrispStrobe/CrispEmbed.git
git clone https://github.com/CrispStrobe/CrisperWeaver.git
```

`pubspec.yaml` refers to the Dart FFI packages via `path: ../CrispASR/flutter/crispasr`
and `path: ../CrispEmbed/flutter/crispembed`.

### Desktop one-shot (recommended)

Each desktop platform has an end-to-end script that configures + builds CrispASR's `libwhisper` / `whisper.dll`, runs `flutter build`, and bundles every needed dynamic library next to the runner. They expect the sibling `CrispASR` checkout described above.

```bash
# macOS
./scripts/build_macos.sh release

# Linux
./scripts/build_linux.sh release

# Windows (cmd.exe — picks up pwsh if installed, falls back to powershell.exe)
build_windows.bat release
# or directly:
pwsh -File scripts\build_windows.ps1 release
```

Pass `debug` instead of `release` for a debug build; add `--rebuild-cmake` (or `-RebuildCmake` on Windows) to force a fresh CrispASR cmake configure. Each script's output ends with a path to the runnable bundle / `.app` / `.exe`.

The bundlers can also be invoked standalone (`scripts/bundle_macos_dylibs.sh`, `scripts/bundle_linux_libs.sh`, `scripts/bundle_windows_dlls.ps1`) if you've already built CrispASR and `flutter build <platform>` separately and just want to drop the libs in place.

At runtime, `CrispASREngine` resolves the library by probing platform-specific names — `crispasr.dll` / `libcrispasr.dylib` / `libcrispasr.so` first, then the `whisper`-named alias — under the bundle, the user's CrispASR checkout, system lib dirs, and any user-supplied override path.

### Manual / iterative dev

```bash
cd CrispASR
cmake -B build -DCMAKE_BUILD_TYPE=Release \
      -DBUILD_SHARED_LIBS=ON -DWHISPER_METAL=ON
cmake --build build --parallel --target crispasr

cd ../CrisperWeaver
flutter pub get
flutter run -d macos        # or: linux, windows, android, ios
```

`flutter run` picks up the freshly-built CrispASR shared library directly from `../CrispASR/build/src/` for fast inner-loop work.

**Non-commercial models** (F5-TTS, OuteTTS, Voxtral 4B TTS, Breeze-TTS-2,
Raon-OpenTTS, Quds, the German Moonshine fine-tunes, the BTTR / HMER /
PosFormer math OCR models and Qwen2.5-3B) are left out of every build unless
you ask for them — they are not listed, resolvable or downloadable otherwise:

```bash
flutter run -d macos --dart-define=CW_NONCOMMERCIAL_MODELS=true
CW_NONCOMMERCIAL_MODELS=1 scripts/build_macos.sh    # or build_linux.sh
```

CI, the release workflow and the store builds never set it, and
`scripts/build_macos_appstore.sh` refuses to run with it. The list is
`ModelCatalog.nonCommercialRepos`.

---

## Using it

New here? **[Getting started](docs/GETTING_STARTED.md)** walks from install to the first transcript, with screenshots.

1. **First run**: onboarding asks what you want to do — transcribe, run a meeting, translate, or make speech — and downloads a device-appropriate starter set for that task, then drops you on the matching screen (with Home reachable from it). The model and voice it picked become your defaults, so *Synthesize* opens on the voice that was actually downloaded. Prefer to choose yourself? Skip onboarding and open *Settings → Manage models*; the default pick is Whisper base (~140 MB, covers 99 languages).
2. **Transcribe a file**: back to the main screen, drop a file or click the picker. Language auto-detects by default.
3. **Record from the mic**: use the recorder card. Stop → transcribe.
4. **Stream from mic** (Whisper): toggle *Stream* in the recorder. Partial text arrives as you speak.
5. **Synthesize speech** (TTS): tap the *Synthesize* icon in the app-bar (next to *Models*). Pick a downloaded TTS model + voice + codec, type text, hit *Synthesize* — output plays in-app and can be saved as WAV via the share sheet.
6. **Export the result**: share-sheet button → pick TXT / SRT / VTT / JSON.
7. **Browse past runs**: *History* in the drawer — everything is persisted as JSON under `<app-data>/history/`.

Useful Settings:
- **Preferred engine** — CrispASR is the default.
- **Default model / language** — pre-select across new transcriptions.
- **Custom models directory** — point CrisperWeaver at an existing GGUF
  library on an external disk (the *Models directory* picker), e.g.
  `/Volumes/backups/ai/crispasr`, to reuse already-downloaded models
  instead of re-fetching into the app sandbox. Cross-platform; the model
  picker reads flat GGUFs from that folder and "Use default" restores the
  default `<app-data>/models/whisper_cpp` location. (On Android 11+ an
  external/shared-storage path needs the one-time "All files access" grant.)
- **Skip checksum verification** — custom / mirrored GGUFs.
- **Log level + file sink** — `<app-data>/logs/session.log` for bug reports.

### Android dictation keyboard

1. Download a single-file speech recognition model from the built-in catalog.
   In **Settings → Transcription**, select its backend, default model and
   default language. For French, for example, choose `cohere_v2`, a downloaded
   Cohere Transcribe 2.0 Nano Q5 variant and French.
2. Tap **Dictation keyboard**, allow microphone access and enable
   **CrisperWeaver Dictation** in Android's keyboard settings.
3. Focus a text field in another app and use Android's keyboard switcher
   to select CrisperWeaver. Tap **Record**, speak, then tap **Stop**.
   Recording also stops automatically at 30 seconds. The keyboard inserts
   the transcript at the cursor, replacing any selection. It never presses Send.
4. Tap **Keyboard** to return to the previous keyboard or open the system
   picker. To discard an utterance, tap **Cancel** before insertion. Moving
   the cursor, switching fields or hiding the keyboard also cancels it.

The keyboard runs locally even if the app uses a cloud engine. It does
not save recordings or add dictation to History. Password and non-text
fields are disabled. Models that require companion files or a live catalog
lookup cannot be used. On low-memory phones, choose a smaller model.

---

## Testing

The default test pass is fast and offline:

```bash
flutter analyze    # 0 issues — see analysis_options.yaml for the strict rule set
flutter test       # 1500+ tests, ~100 s — widget unit + service / persistence / batch / dispatch
```

`test/backend_dispatch_test.dart` always runs the cheap dispatch
checks (every backend appears in `CrispasrSession.availableBackends()`,
opens with bogus paths fail cleanly). The expensive end-to-end synth /
transcribe roundtrips are tagged `slow` and skip themselves silently
unless their `CRISPASR_TEST_<BACKEND>_MODEL` env var points at a
downloaded GGUF. Opt in with:

```bash
M=/path/to/crispasr-models
CRISPASR_TEST_KOKORO_MODEL=$M/kokoro-82m-q8_0.gguf \
CRISPASR_TEST_KOKORO_VOICE=$M/kokoro-voice-af_heart.gguf \
CRISPASR_TEST_QWEN3_TTS_MODEL=$M/qwen3-tts-12hz-0.6b-customvoice-q8_0.gguf \
CRISPASR_TEST_QWEN3_TTS_CODEC=$M/qwen3-tts-tokenizer-12hz.gguf \
CRISPASR_TEST_VIBEVOICE_MODEL=$M/vibevoice-realtime-0.5b-tts-f32-tokenizer.gguf \
CRISPASR_TEST_VIBEVOICE_VOICE=$M/vibevoice-voice-en-Emma_woman.gguf \
CRISPASR_TEST_ORPHEUS_MODEL=$M/orpheus-3b-base-q8_0.gguf \
CRISPASR_TEST_ORPHEUS_CODEC=$M/snac-24khz.gguf \
CRISPASR_TEST_MIMO_ASR_MODEL=$M/mimo/mimo-asr-q4_k.gguf \
CRISPASR_TEST_MIMO_ASR_TOKENIZER=$M/mimo/mimo-tokenizer-q4_k.gguf \
CRISPASR_TEST_COSYVOICE3_MODEL=$M/cosyvoice3-llm-q4_k.gguf \
CRISPASR_TEST_WHISPER_MODEL=$M/ggml-tiny.bin \
flutter test --tags slow test/backend_dispatch_test.dart
```

The cosyvoice3 roundtrip needs its `flow` / `hift` / `voices` companions
sitting beside the LLM GGUF (auto-discovered by filename). There is also
an `f5-tts` roundtrip (`CRISPASR_TEST_F5TTS_MODEL=$M/f5-tts-v1-base-f16.gguf`,
zero-shot clone from `test/jfk.wav`) — left out of the line above on
purpose: its DiT synth is *extremely* slow (~50 min for one short sentence
on M1 Metal), so opt into it only deliberately and on its own.

A single sweep takes ~25 min on M1 Metal end-to-end (full sweep —
6 backends including a 3 B Llama and a 4 GB f32 vibevoice). Each
backend skips if its env var isn't set, so partial sweeps are cheap.
Coverage:

```bash
flutter test --coverage      # writes coverage/lcov.info
genhtml coverage/lcov.info -o coverage/html  # if lcov is installed
```

See `dart_test.yaml` for the tag config and `PLAN.md §5.18` for the
test-suite speed roadmap (the architectural win is a persistent
ggml-metal pipeline cache via `MTLBinaryArchive`, which would cut
the cold-start kernel-JIT cost from minutes to seconds).

---

## CI & releases

- **`ci.yml`** — on push / PR: `flutter analyze` + `flutter test` on Ubuntu and macOS, plus debug `.app` and Linux bundle uploaded as workflow artifacts. Checks out sibling `CrispStrobe/CrispASR` automatically. Slow tests (`--tags slow`) are skipped by default; CI can opt in by setting the `CRISPASR_TEST_*` env vars and adding `--tags slow` to the test command. Analyzer is configured to **error** on `use_build_context_synchronously`, `avoid_print`, `unused_*`, `inference_failure_*`, and `deprecated_member_use` — a regression fails the build instead of silently piling up.
- **`release.yml`** — on a `vX.Y.Z` tag (or manual dispatch): builds and uploads
    - `crisper_weaver-macos.zip` — Metal-enabled `.app`, ad-hoc signed, all 24+ backend dylibs (kokoro / orpheus / mimo-asr included as of CrispASR `ba7d6ed`) bundled.
    - `crisper_weaver-linux-x64.tar.gz` — GTK-3 desktop bundle with all backend `.so`'s.
    - `crisper_weaver-windows-x64.zip` — portable zip with `crisper_weaver.exe` + `whisper.dll` + sibling backend DLLs.
    - `crisper_weaver-windows-x64.msix` — installable MSIX that registers "Open With → CrisperWeaver" for audio + subtitle types in Explorer. Unsigned for now (see Windows install below).
    - `crisper_weaver-android-arm64.apk` — real ASR. CrispASR cross-built via `build-android.sh --abi arm64-v8a`; `libwhisper.so` and sibling backend `.so`'s dropped into `jniLibs/arm64-v8a/`.
    - `crisper_weaver-ios-unsigned.ipa` — sideload-compatible (see below).

Both workflows honour `CRISPASR_REPO` / `CRISPASR_REF` env vars at the top of each file, in case you maintain a fork of CrispASR.

### Nightly releases

**[Download the nightly prerelease](https://github.com/CrispStrobe/CrisperWeaver/releases/tag/nightly)**
for the most recent published development build. GitHub Actions checks `main`
daily at **02:20 UTC** (03:20 CET / 04:20 CEST), or on manual dispatch of the
**Nightly** workflow on `main`. Changes to the nightly workflow itself also
trigger a check so the initial setup can publish immediately. Ordinary commits
wait for the scheduled check. The check resolves the actual `nightly` Git tag
and skips platform builds if that exact commit has already been published.
A failed publication remains eligible for retry; dependency pins are taken from
the same source commit as a stable release.

The nightly workflow reuses the release builders for macOS, Linux, Windows
(portable ZIP with startup smoke test and MSIX when available), Android
(release-key signed APK) and iOS (unsigned sideloadable IPA). It never uploads
nightlies to App Store Connect or TestFlight and does not change the latest
stable release. Web builds remain available through the existing continuous web
deployment. Each successful nightly replaces the previous rolling prerelease;
SHA-256 checksums accompany the downloads, and the notes identify its precise
source commit and any missing platforms. A partially successful run publishes
only verified files from that run, not stale packages from earlier commits.
Use tagged stable releases for production.

### Sideloading iOS

We don't pay for the Apple Developer Program yet, so the iOS IPA in releases is **unsigned**. To install it on your own device, use a sideload service:

- **[SideStore](https://sidestore.io/)** — iOS app installer that uses your own Apple ID for signing (free: 7-day re-sign; paid ADP: 1-year). Self-hosted via StosVPN or pair-with-computer.
- **[AltStore](https://altstore.io/)** — the original self-sign flow; requires a desktop-side companion (AltServer).
- **[Feather](https://github.com/khcrysalis/Feather)** — open-source alternative.

All three accept the `.ipa` directly: download `crisper_weaver-ios-unsigned.ipa` from the release page, open in SideStore (Files → share to SideStore), tap Install. The free-tier 7-day limit means you'll need to re-sign weekly unless you also have a paid Apple Developer account.

### Installing on Windows

Two artefacts ship per release; pick one:

- **`crisper_weaver-windows-x64.zip`** — portable. Unzip anywhere, run `crisper_weaver.exe`. No installer or file associations. App-owned models, logs and history are kept beside the executable (see below).
- **`crisper_weaver-windows-x64.msix`** — installable. Lands in `Apps & features`, uninstalls cleanly, and **registers "Open With → CrisperWeaver" in Explorer** for `.wav` / `.mp3` / `.m4a` / `.flac` / `.ogg` / `.aac` / `.opus` / `.wma` / `.srt` / `.vtt`. Recommended for everyday use.

#### Where Windows stores application data

The portable ZIP contains `crisper_weaver.portable` beside `crisper_weaver.exe`.
Keep this marker with the executable: the app stores its files in the sibling
`crisper-weaver-data` directory, independently of the working directory. Installed
builds, or portable copies in a directory that is not writable, use the
Windows application support directory instead. **Settings → Storage** shows
the resolved data directory. The Flutter runtime's bundled `data` directory
is separate and must not be used for your files. OS-managed preferences are
still stored per user; a ZIP on a different computer does not automatically
carry those preferences over.

Upgrading from 1.1.0 or earlier? Old app files in Documents are left untouched:
common folder names may contain unrelated files, so the app does not move or
delete them automatically. Close the app and copy your own CrisperWeaver
subfolders (e.g. `history`, `batch`, `logs`, `speakers`, or `models`) into the
new data directory if you want to reuse them. Keep the originals until you
have verified your data, especially recordings referenced by absolute paths.
Alternatively choose the former `Documents/models/whisper_cpp` directory in
**Settings → Models directory** to reuse existing downloaded models without
copying them. A custom model directory still overrides the default location.

The MSIX is **not signed by a Microsoft Store-trusted CA yet** (Microsoft Store registration is on the roadmap), so the first install needs a one-time trust step:

1. Download `crisper_weaver-windows-x64.msix` from the release page.
2. Right-click → Properties → tick **Unblock** (under the General tab, bottom right).
3. Double-click the `.msix` → **Install**. Windows Security may warn ("Untrusted publisher") — accept once.
4. After install, right-click any audio file in Explorer → **Open With → CrisperWeaver**.

Once we publish to Microsoft Store, that warning goes away — `winget install CrisperWeaver` and the Store listing will both ship the same MSIX, signed.

---

## Roadmap

The short version:

- CoreML acceleration for Whisper on iOS/macOS (enable `WHISPER_USE_COREML` inside CrispASR, ship the paired `.mlmodelc` next to the `.bin`).
- Swap the MFCC/k-means diarization stopgap for the shared-lib `crispasr_diarize_segments_abi` introduced in CrispASR v0.4.5 (pyannote GGUF + energy/xcorr/vad-turns in one call).
- Wire the shared `crispasr_detect_language_pcm` (v0.4.6) for auto-language on backends that lack native LID.
- Wire `crispasr_align_words_abi` (v0.4.7) to give word-level timestamps to LLM-based backends (qwen3 / voxtral / granite) that don't emit them natively.
- Expose more CrispASR power-user knobs in the UI: beam search / best-of-N, temperature, source/target languages for translation backends, audio Q&A mode, streaming UI (see PLAN.md §5.8). VAD and `initialPrompt` already shipped in v0.1.7.
- Windows CI builds and launches the portable bundle and runs storage regression tests; release CI also launches the full portable ZIP.
- Android CI: cross-build `libwhisper.so` + sibling backends, drop into `jniLibs/`, ship a real-ASR APK.
- iOS `pod install` + device-build CI verification.
- Finish i18n migration for widgets + older Settings strings.
- Backend-specific UX (source/target language UI for Canary, Voxtral audio Q&A mode, Granite `--ask` flag, etc.).

Full per-item breakdown with file paths, risks, and verification steps: **[`PLAN.md`](PLAN.md)**.

Technical learnings collected during development (FFI quirks, dylib bundling, macOS chrome, CI patterns): **[`LEARNINGS.md`](LEARNINGS.md)**.

---

## Acceptable use & compliance

CrisperWeaver can clone voices and identify speakers. Because everything runs on your device, there is no server-side moderation — and under the EU AI Act you are the **deployer** of these AI systems, so the disclosure duties are yours.

- [`ACCEPTABLE_USE.md`](ACCEPTABLE_USE.md) — what voice cloning and speaker ID may be used for, the consent rules, and how to report misuse.
- [`PRIVACY.md`](PRIVACY.md) — what is stored on device (including biometric voice embeddings) and your rights over it.
- [`docs/AI_ACT_RISK.md`](docs/AI_ACT_RISK.md) · [`docs/DPIA.md`](docs/DPIA.md) · [`docs/AI_ACT_TECHNICAL.md`](docs/AI_ACT_TECHNICAL.md) — risk classification, data-protection impact assessment, Annex IV technical documentation.

Synthesised audio goes through watermark detection/embedding and container metadata tagging. Native C2PA signing is used when the installed engine supports it and signing succeeds; otherwise a custom, explicitly unsigned `cwpr` JSON receipt records the generator/model. That fallback is not a signed C2PA credential. Cloned and voice-converted output additionally carries an audible beep disclaimer. Container metadata can be stripped, and a watermark's robustness depends on the subsequent audio processing. Audio under ~100 ms or digitally silent cannot carry the spectral watermark; the app reports the observed marking outcome.

New local and cloud meeting summaries capture the configured provider/model and generation time. Copy includes a visible AI notice and a versioned Markdown provenance comment, with a SHA-256 of the original summary. The receipt is unsigned, may be removed by other applications, and contains no transcript, API key, configured URL or local model directory. Imported/legacy text keeps its unrecorded origin; newly recognised speech is labelled AI-transcribed, while generated answers and translations retain their specific labels.

**Received audio you believe impersonates someone?** [Report it here](https://github.com/CrispStrobe/CrisperWeaver/issues/new?labels=abuse-report&template=abuse-report.md). The unsigned WAV receipt includes this reporting address. Metadata retained in other formats depends on the export route.

## Browser builds

Open [CrisperWeaver](https://crisperweaver-web.vercel.app) or
[CrisperWeaver Lite](https://crisperweaver-lite-web.vercel.app). Both run
local inference on the device; Lite disables remote AI processing while
allowing model downloads. The runtime assets are served with the app.

Both web flavors offer small Whisper, Moonshine and FastConformer ASR models using local WASM
and ONNX inference. The browser model screen filters large and unvalidated
native models by default. Settings → **Allow experimental browser models**
requires accepting a warning before revealing the wider ASR catalogue,
including Phonon-2 Q4/Q8/F16. The setting never enables remote processing in
Lite. Browser workers check this preference at load and transcription time;
turning it off also blocks a previously selected experimental model.

Download size is not working memory. Phonon-2's GGUF exports are approximately
402 MB (Q4), 674 MB (Q8), and 1,255 MB (F16), rather than the upstream 164 MB
compressed transport. Phonon-2 Q4 successfully transcribed real speech locally
in Chromium on a fresh GitHub runner: approximately 9 seconds to load and
47 seconds total for an 11-second recording, including loading. An earlier
test crashed on a constrained local host, so it remains an explicit
experimental choice. Q8 and F16 have not been validated in the browser. Cached
weights do not remove inference memory requirements. Supported backends and
model companions are checked or loaded locally; unsupported combinations can
still fail after opting in.

Browser synthesis currently supports English Kokoro with the `af_heart`
voice. Browser ASR does not offer streaming, diarization or word timestamps;
ONNX Moonshine reports chunk boundaries. History uses IndexedDB and models
use browser caches, which the browser can evict. See the
[browser test and deployment guide](web-e2e/README.md) and
[platform parity matrix](docs/PARITY.md) for the validated scope.

Browser model switches and unloads terminate the old worker to release its
grown WASM heap. Owned audio buffers are transferred, and bounded overlapping
windows prefer quiet boundaries; duplicate removal is limited to the short
shared context so intentional repeated sentences are kept. Moonshine uses
15-second windows; other models use at most 30 seconds. Whisper retries
energetic windows omitted by timestamp mode using text decoding and reports
window-level timing for those fallback segments. Progress resets inactivity
timeouts on long recordings.

CPU processing is the default. CrispASR uses the validated SIMD runtime with
128 MiB initial memory, growing as needed. Its one/two/four-thread setting
keeps one thread as default: more threads help some models and slow others.
Parallel mode requires browser isolation and uses asynchronous compute calls.
Cancellation initiates explicit pool shutdown and guards deferred reloads.
Threaded WebKit uses message mailboxes for reliable cached model opening.
**ONNX processing** in Settings/Models offers
warning-gated GPU attempts, with local WASM recovery for unsupported adapters,
model/operator errors and inactive processing. GPU mode downloads larger fp32
weights; download sizes and cache readiness follow the chosen provider.
Actual Tesla T4 runs match CPU output for Moonshine tiny and Whisper tiny
English, but do not validate every GPU or model. Some graphics drivers can
still crash the tab; a crashed tab cannot recover automatically. This does
not accelerate CrispASR GGUF models or enable remote AI in Lite.

All browser model resources use the checked-in
[`model-lock.json`](web/speech/model-lock.json): immutable revisions, exact
sizes and SHA-256 checksums. Interrupted downloads checkpoint in IndexedDB
and resume with a validated HTTP range; servers that ignore Range restart
cleanly. Corrupt responses/cache entries cannot reach inference. The Models
screen shows quota and incomplete-download usage and can delete individual
cached models, incomplete downloads or the speech cache without deleting
transcript history. Verified IndexedDB chunks cache models of every size,
including across worker termination. ONNX verification uses bounded staging
without an extra full-model buffer. Legacy CacheStorage entries remain readable
until deleted. Builds never refresh model pins implicitly; run
`python3 scripts/lock_browser_models.py` deliberately to update them.

The former weight-size multiplier is no longer presented as working memory.
The Models screen shows locally observed WASM allocation when available;
other browser memory and GPU VRAM are excluded. The last 20 timing/allocation
measurements stay in local storage, with no transcript/audio and no telemetry.
The optional CI benchmark compares cold/warm inference and, on Linux,
samples Chromium process-tree RSS. See [browser benchmarks](web-e2e/README.md).

## Lite build

Lite is a compile-time variant (`CW_FLAVOR=lite`). It keeps the on-device
CrispASR, CrispEmbed and native model runtimes, including local GGUF cleanup
and summaries. Remote ASR, TTS and translation are disabled. HTTP language
models are restricted to literal loopback addresses (`127.0.0.1` or `::1`),
with redirects and system proxies disabled. Saved cloud settings cannot
override these restrictions.

On a Mac, build the local app with:

```sh
CW_FLAVOR=lite scripts/build_macos.sh release
```

Model downloads remain available by default and retrieve weights for local
processing. For an import-only build, use
`CW_LITE_DOWNLOADS=false CW_FLAVOR=lite scripts/build_macos.sh release`.
This also disables audio URL downloads and online model catalogue probes.
Select a model folder in Settings, or select a GGUF in the local LLM settings.
It is not an operating-system firewall: separately managed programs, including
local model servers, control their own network access.

For Ollama, configure `http://127.0.0.1:11434/v1/chat/completions`, use a local
model such as `llama3.2`, and leave the API key empty. Before use, disable
Ollama's cloud features with `OLLAMA_NO_CLOUD=1` and restart Ollama, as described
in the [Ollama FAQ](https://github.com/ollama/ollama/blob/main/docs/faq.mdx#how-do-i-disable-ollama-cloud-features).
Lite rejects model IDs with a `cloud` tag, but that is not proof that an
arbitrary local server or model alias performs inference locally. Use the
built-in GGUF path when processing must remain entirely within the app.

The Mac App Store package has a separate identity,
`com.crispstrobe.crisperweaver.lite`, and therefore needs its own App Store
Connect record and provisioning profile:

```sh
MAC_PROFILE=/path/to/Lite.provisionprofile scripts/build_macos_appstore.sh --lite
# Add LITE_APPSTORE_APP_ID=<numeric app ID> and --upload to upload explicitly.
```

The output is `crisper_weaver-lite-macos-appstore.pkg`. Use the Lite listing
in `STORE_LISTING.md`; the full listing describes features this build excludes.
The same package can be built from Linux through GitHub's macOS runner:

```sh
gh workflow run ci.yml --ref <branch-with-lite-code> -f build_lite=true
```

This dispatch runs only the Lite package job. It tests the Lite policy,
imports the existing repo's Distribution and Installer identities, registers
the Lite bundle ID if needed, and creates or reuses a `MAC_APP_STORE` profile
matching the actual imported signing certificate. It never creates or revokes
certificates. The signed installer and SHA-256 checksum are retained as a
workflow artifact for seven days. The CI job uses `--lite --package-only`, so
it neither validates nor uploads to Apple and does not submit for review.
An App Store Connect app record is not needed to produce this signed artifact.

A separate Lite app does not change the original app's availability. To use
this split for China mainland, exclude that storefront from the full app and
submit Lite separately. This build does not establish regulatory approval for
local synthesis, voice cloning, or local generative models.

Verify the policy under each build configuration:

```sh
flutter test test/lite_flavor_test.dart
flutter test --dart-define=CW_FLAVOR=lite test/lite_flavor_test.dart
flutter test --dart-define=CW_FLAVOR=lite --dart-define=CW_LITE_DOWNLOADS=false test/lite_flavor_test.dart
```

## License & author

CrisperWeaver is **GNU AGPL-3.0-or-later**. See [`LICENSE`](LICENSE) for full text and the in-app *About* screen for the auto-aggregated third-party license list (`showLicensePage`).

Copyright © Christian Ströbele · Stuttgart, Germany.
