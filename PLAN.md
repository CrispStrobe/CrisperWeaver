# CrisperWeaver — PLAN

Live work only. Completed sections are in [HISTORY.md](HISTORY.md);
technical learnings in [LEARNINGS.md](LEARNINGS.md); the EU AI Act risk
analysis, which is **live and not archived**, in
[docs/AI_ACT_RISK.md](docs/AI_ACT_RISK.md).

**Section numbering is load-bearing.** 436 comments across 86 files in
`lib/`, `bin/` and `macos/Runner/` cite `§`-numbers from this file
(`§5.25.8`, `§12.8h`, …). Never renumber an existing section. New
forward-looking sections use letters (§A, §B, …) precisely so the numeric
space stays stable. If you cannot find a cited section here, it has been
archived to HISTORY.md under its original number.

## Table of contents

**Start here**
- [A. Current state](#a-current-state)
- [B. What to do next](#b-what-to-do-next)
- [C. How to work in this repo](#c-how-to-work-in-this-repo)
- [D. Live captions + translation](#d-live-captions--translation)
- [H. Local speech-production workflows](#h-local-speech-production-workflows--independent-requirements-2026-12-19)

**Reference (stable numbering — cited from code)**
1. [Engine status](#1-engine-status)
2. [Model-family status](#2-model-family-status)
3. [Platform status](#3-platform-status)
4. [Feature status](#4-feature-status)
5. [Open roadmap items](#5-open-roadmap-items)
6. [Adding a new backend](#6-adding-a-new-backend)
7. [Server modes — built-in vs CrispASR-CLI](#7-server-modes--built-in-vs-crispasr-cli)

Archived to HISTORY.md: §0, §8–§18.

---

## A. Current state

**Version:** 1.1.0+105 (Jais ASR, Canary 180M Flash, OS AAC decoding, model types for Hugging Face repos, Canary speech translation on Android; backend pinned to CrispASR v0.8.60). 1.0.1+104 added Cohere Transcribe 2.0 and Nano.
Current browser validation is dated 2026-10-02; the native health figures
below are historical and are not a claim about the current complete suite.

**Newest (2026-10-06).** Live captions + translation for talks and
conferences, built against CrispASR 0.8.41 — see [§D](#d-live-captions--translation)
for what is verified and what is not.

**Current work.** Full and Lite browser deployments run local speech inference.
Phonon-2 Q4 passed an isolated Chromium assessment after fixing resizable
WASM memory compatibility; it remains experimental because a constrained
host crashed during an earlier loading attempt. Earlier compiled-artifact matrices pass
39 tests per browser for Full and 41 for Lite in Chromium, Firefox and WebKit.
All six browser follow-ups are complete, including real Tesla T4 validation
and asynchronous threaded ASR/TTS. Current production CI passes 42 Full tests (two Lite-only skips) and 44 Lite
tests per browser without retries at `c30ae26`. Follow-up validation covers WebKit
message mailboxes, cancellation during real native work, and production
worker cache headers; see the retained browser evidence. See [HISTORY.md](HISTORY.md#browser-hardening-and-threaded-local-speech-2026-10-02)
and [web-e2e/README.md](web-e2e/README.md) for the exact scope and evidence.
The signed macOS Lite CI artifact has been built; this work has not uploaded
or submitted Lite to Apple. A read-only 2026-10-03 inspection found China mainland
unavailable for Full, macOS 1.0 still rejected, and no separate Lite app record.
The concrete store handoff is in [docs/appstore-2026-10-03/README.md](docs/appstore-2026-10-03/README.md).

| Track | State |
|---|---|
| iOS App Store | Read-only Apple inspection on 2026-10-03 reports 0.9.5 `READY_FOR_SALE`. First valid build was 75. Signing is **manual**, not `flutter build ipa` — see the auto-memory note on iOS signing before touching it. |
| macOS App Store | Review message dated 2026-10-01 rejected Full 1.0 (85) for China mainland remote-AI references/functionality. Signed Lite package-only CI succeeded; storefront changes and a separate Lite submission remain pending. Sandboxed target = `AppStore.entitlements`. |
| TestFlight | v0.14.0 build 90 (2026-10-06), iOS and macOS: VALID, in the Internal group (`IN_BETA_TESTING`) and in External Testers with Beta App Review submitted (`WAITING_FOR_BETA_REVIEW`); "what to test" notes set. Builds 88/89 passed external review. Public link: https://testflight.apple.com/join/svwfvHvh |
| Google Play | Not started. |
| Compliance | EU AI Act: seven audit rounds, all closed. 155 compliance tests green. |
| Issue #35 | Closed by [`e0c8de0`](https://github.com/CrispStrobe/CrisperWeaver/commit/e0c8de0) (2026-08-29), shipping in v0.11.0. Write-up: HISTORY.md §18. |

**Health, as of 2026-08-29:** `flutter analyze` 0 errors; full suite
**1500+ passed, 0 failures**; `scripts/build_macos.sh` builds clean; the
Linux desktop build was driven end to end under Xvfb against the real
engine as part of the #35 round.

**The one thing to know before believing any status claim here.** Seven
audits have now found the same defect shape: a duty or a claim implemented
on the surface where the feature was designed, and missed on a second route
to the same thing. It has never once been an error — always an omission. So
when this document says something is done, the useful question is not "is
that true?" but **"on which surfaces?"** `docs/AI_ACT_RISK.md` §5.2 tells
the whole story; round 7 (HISTORY.md §17) extended it from code paths to
build targets and to public claims that are not code at all.

Issue #35 (HISTORY.md §18) extended it once more, to **routes**. A first-run
walkthrough — onboard, download, synthesise, clone, go back — hit a broken
step at nearly every stage, and each break was invisible from the screen the
feature was written on: resume corrupted downloads because nobody resumed
one, the language filter filtered nothing because the shipped catalogue had
no languages in it, and cloned output shipped without its Art. 50(4) beep
because the duty was implemented on the baked-voice path only. So the third
question is **"has anyone walked this path on a real build?"** — see §B6.

---

## B. What to do next

Ordered. Each item states what "done" means, so it can be picked up cold.

### B0. Browser optimization follow-up

The first iteration of all four items below is implemented in the browser
runtime and validated in production CI. The model warning and
Lite policy remain enforced. Deployment evidence is kept in
[web-e2e/README.md](web-e2e/README.md).

- Memory: owned-buffer transfers, MEMFS staging cleanup, worker termination
  on unload/switch and local allocation/timing diagnostics. The unmeasured
  six-times-weight estimate is removed. Linux benchmarks sample Chromium
  process-tree RSS and record its scope separately from WASM allocation.
- Execution: CPU default; a separate acknowledged warning precedes ONNX GPU
  attempts. Recoverable adapter/model/operator failures use local WASM;
  stalled initialization can restart its worker on CPU. Crashed tabs cannot
  recover automatically. GPU remains experimental pending more device data.
- Boundaries: quiet cuts, bounded overlapping context, limited deduplication
  and 15-second Moonshine windows. A real 48-second repeated-speech fixture
  guards against accidentally removing intentional repetition.
- Downloads: checked-in immutable revision/size/SHA-256 locks, 4 MB IndexedDB
  checkpoints, strict range validation, cache-corruption rejection and
  cache/quota/deletion controls that preserve transcript history.

Further work follows the measured limits of this pass:

1. **Constrained-device memory.** Phonon Q4 still peaks near 2.5 GB RSS on
   desktop Chromium. Profile upstream graph allocations and measure actual
   low-memory/mobile devices before changing the experimental warning.
2. **More physical GPUs and models.** Tesla T4 validates two ONNX fp32 paths;
   test integrated AMD/Intel and Apple devices plus remaining catalogue
   models before broadening GPU claims. Keep one CPU thread as default:
   four-thread Moonshine is slower despite helping Whisper and Phonon.
3. **Long real recordings.** The continuous repeated English and noisy
   French/German fixtures catch retention errors; add varied speakers and
   unrepeated field recordings. The small multilingual model's high WER
   remains an acoustic-quality limitation.
4. **Physical browser/device coverage.** Headless Chromium/Firefox/WebKit
   exercise cache eviction and recovery; test Safari on Mac/iOS and mobile
   browser lifecycle/quota constraints before promoting larger models.

**Evidence:** model timings, decoded parity and memory scope are retained in
[the browser report](docs/browser-hardening-2026-10-02/README.md). The separate
model and GPU warnings remain in place.

### B1. Ship the external TestFlight beta — **the critical path**

Everything else is optional next to this. The build works; what is missing
is the submission around it.

- [ ] **Fill App Store Connect metadata from `STORE_LISTING.md`.** It was
      corrected on 2026-08-03 and is now the single source for both stores.
      Use its *App Privacy questionnaire* section for the privacy answers
      rather than reasoning from "it's an offline app" — the app is
      offline-*first*, and two opt-in features transmit.
      `test/store_listing_claims_test.dart` guards the wording; if it fails,
      reword against `PRIVACY.md` §3.1–3.3 rather than relaxing the test.
- [ ] **Screenshots.** Required sizes are listed in `STORE_LISTING.md`.
      None have been produced yet. This is the largest single blocker.
- [ ] **Submit for external Beta App Review**, then address whatever comes
      back. Two things most likely to be questioned, both already handled
      but worth having the answer ready: the local server (off by default,
      loopback-bound, behind *Show advanced features*) and the model
      downloads (data, not executable code — no Guideline 2.5.2 issue).
- **Done when:** an external tester who is not the author installs from
      TestFlight, records audio, and reads a transcript.

### B2. On-device verification passes that need real hardware

Two long-standing gaps, both blocked on a device rather than on code. See
§5.22 for the full iOS checklist and §5.24 D for the backend matrix. Both
are quality issues that only surface in use — which is exactly what a beta
is for, so B1 partly discharges them.

- [ ] iOS: mic permission, streaming mic, record↔playback transitions,
      background audio, share intake, file picker, CoreML companion load.
- [ ] Android ANR check (lazy whisper load + chunked pool).
- [ ] Backend matrix: indextts / voxcpm2 clone-audio round-trips, madlad +
      m2m100-wmt21 translation live test.
- **Done when:** §5.22 items 1–7 are ticked with a device model recorded
      against each.

### B3. Kokoro is multilingual in the catalogue and EN/DE/FR/ES in the build

Found in audit round 7 and **not yet fixed** — scoped here rather than
silently carried.

Every shipped build is deliberately GPL-free: espeak-ng (GPL-3.0) is
compiled `WITH_ESPEAK_NG=AUTO` (dlopen, never linked) and its data is not
staged into any bundle, so `assets/espeak-ng-data.tar.gz` is a 156-byte
placeholder everywhere. That decision is correct and should stand — it is
what keeps App Store distribution clean. The consequence is that Kokoro
falls back to the built-in non-GPL G2P, which covers **EN/DE/FR/ES only**.

Kokoro is also the **top curated TTS starter pick** (`StarterModels`), and
its catalogue description reads "Kokoro multilingual TTS". A first-run
tester who picks it for, say, Japanese gets a degraded result with no
explanation.

- [ ] Decide between: (a) narrow the catalogue description and gate the
      language list to what the built-in G2P actually supports, or (b) ship
      a permissively-licensed phonemizer for more languages.
- (a) is roughly an hour and is the right beta answer; (b) is real work and
      can wait for demand.
- **Done when:** the language set the UI advertises for Kokoro matches the
      set that actually synthesises on a shipped build.

### B4. Release polish (§5.10)

Not blocking the beta. Notarised macOS signing, a signed Android APK, and a
Windows MSI/EXE installer. Details in §5.10.

### B5. Standing compliance duties — no action, but do not let them rot

- **Re-run the audit when the generating surface moves.** Any new engine,
  export format, exit, or build target re-opens the round-7 question. The
  tripwires (`test/compliance_boundaries_test.dart`,
  `test/store_listing_claims_test.dart`) are deliberately brittle; a
  failure means *look*, not *relax the test*.
- **Weakest control, stated honestly:** `AffectivePromptGuard` is a keyword
  list over free text (Art. 5(1)(f)). It is now structurally unforgettable —
  `ScreenedAskPrompt` cannot be constructed unscreened — but it is
  semantically defeatable, and there is no structural move left. See
  `docs/AI_ACT_RISK.md` §2.9.
- **Load-bearing legal call:** speaker ID is classified as biometric
  *verification*, not *identification* (`AI_ACT_RISK.md` §3.1). It is well
  argued but it is an argument. If it were read the other way, Annex III
  1(a) attaches from 2 Dec 2027. Revisit if the closed-roster API changes.
- **Code of Practice on Transparency:** deliberately not signed, with
  recorded re-open triggers (`AI_ACT_RISK.md` §7.2) — stabilised generating
  surface, commercial deployment, or contact from a market surveillance
  authority.

### B6. Walk the first-run path on a real build before every release

New, from issue #35 (HISTORY.md §18). The fix round is done; this is the
practice that keeps it from recurring, and it is cheap.

Install the built artefact — not `flutter run`, not a test — and use it as
someone who has never seen it: onboarding through each of the four tasks, a
model download that gets interrupted and resumed, the language and voice
filters, the clone wizard end to end, and back / home from every top-level
screen. The #35 round drives exactly this under Xvfb on the Linux desktop
build with the real engine; do the same on whichever platform a release
targets.

- **Done when:** the walkthrough completes with no dead end, no error
  dialog, and the model that was downloaded is the one that plays.
- Regression coverage for the defects it already found lives in
  `test/model_download_resume_test.dart` (a real localhost HTTP server —
  keep it that way; a mocked Dio asserts nothing about the bytes on disk),
  `test/model_catalog_language_filter_test.dart`,
  `test/synthesize_defaults_test.dart`, `test/voice_clone_handoff_test.dart`
  and `test/root_aware_back_leading_test.dart`.

---

## C. How to work in this repo

- **Sync before you commit, in every repo.** These clones are shared with
  parallel workers and the remote is frequently ahead. `git fetch` +
  fast-forward first; never force-push.
- **Run `flutter analyze` and the full test suite before pushing.** The
  suite takes ~100 s and is the only gate this project has. Capture the real
  exit code — piping `flutter test` into `grep`/`tail` returns the *tail's*
  status and will happily report success over a failure.
- **The gate has two blind spots**, both of which have hidden real bugs:
  dylib-gated FFI paths are skipped without `CRISPASR_LIB`, and the web stub
  is never compiled. Check those by hand when you touch them.
- **CrispASR edits go in a separate `git worktree`** off `origin/main` —
  never edit that clone's working tree.
- **macOS builds need the dylib bundler.** Bare `flutter build macos` skips
  it; use `scripts/build_macos.sh`. Symptom of getting this wrong: an empty
  "Available backends in libwhisper:" line.
- **New Swift files must be registered in all four `project.pbxproj`
  sections.** A Flutter macOS target lists its sources explicitly, so an
  unregistered file compiles to nothing and its channel is simply absent at
  runtime — with no build error.

---

## D. Live captions + translation

Started 2026-10-06 on top of CrispASR 0.8.41 (`--live-translate`, #493). A
fullscreen caption board for talks, discussions and conferences: speech is
transcribed, each sentence is routed by its spoken language and translated,
every language has its own colour.

**Where the code is.**

| Piece | File |
|---|---|
| Sentence-commit policy (port of `crispasr_live_translate.h`) + `SentenceAssembler` (forced clause splits are held, not translated cold) | `lib/services/live_translate/sentence_committer.dart` |
| Recogniser isolate: incremental VAD timeline, utterances, audio / text / recogniser LID, decode-from, pressure; speech-translation recognisers (Index-Echo) decoded per utterance | `lib/services/live_translate/live_asr_worker.dart` |
| Translator isolate: m2m100 / MADLAD (greedy) or translation chat LLM (Hy-MT2, Index-Translate prompts verbatim from `crispasr_run.cpp`) | `lib/services/live_translate/live_translator_worker.dart` |
| Routing table, display options, colours, autonyms | `lib/services/live_translate/live_translate_config.dart` |
| Orchestration, translation queue (committed first, newest draft only, drafts off above 500 ms/sentence), save to History on stop | `lib/services/live_translate/live_translate_controller.dart` |
| Setup page + caption board | `lib/screens/live_translate_screen.dart` (route `/live`) |
| Spoken translation (dubbing): sequential TTS queue for one voiced target language, input muted while a clip plays, oldest sentences dropped beyond a backlog of 4 | `lib/services/live_translate/live_dubber.dart` (wired in the controller) |
| Translation glossary: LLM prompt instruction or placeholder protect/restore, shared with the Translate screen | `lib/services/translation_glossary.dart`, `lib/widgets/glossary_editor.dart` |
| Face-to-face layout (split board, top half turned 180°, sentences routed by detected language) | `lib/services/live_translate/face_to_face.dart`, `_faceToFace` in the screen |
| Session audio kept with the History entry (`input` / `dub` WAV under `<history>/audio`, opt-in) | `lib/utils/streaming_wav_writer.dart`, `HistoryEntry.audioTracks` |
| Native fullscreen | `crisperweaver/window_overlay` `setFullScreen` in `macos/Runner/MainFlutterWindow.swift`, `linux/runner/my_application.cc`, `windows/runner/flutter_window.cpp`; `lib/utils/window_fullscreen.dart` |

**Engine pin.** CrispASR `d5dabb81` (main after v0.8.41, incl. #493 and the
`hy-mt2` / `index-translate` registry rows) in all five workflows. Dart API
unchanged since 0.8.37; `backend_dispatch_test` passes against it (Phonon-2
catalogued under its own `phonon2` dispatch name; `llm-translate` exempt —
chat ABI, not a session backend).

**Verified (2026-10-06, this VPS, CPU only, load 4–30).** Live suites:
`test/live_translate/*_live_test.dart`, armed by `tools/run_live_tests.sh`;
the talk fixture is `tools/make_live_talk_fixture.sh`.

| What | How | Result |
|---|---|---|
| Commit policy | 16 upstream cases ported 1:1 + assembler + word-time cases (`sentence_committer_test.dart`) | pass |
| Config, routing, prompts, board | `live_translate_config_test.dart`, `live_translate_screen_test.dart`; CI GUI flow `integration_test/gui_flow_test.dart` (§D case: toolbar → setup → preset persisted → start without recogniser explained) | pass (GUI flow runs in CI) |
| Audio LID (ECAPA-107) | 29.5 s German-then-English talk, Parakeet v3 q4_k, real-time replay | both languages per utterance (p ≥ 0.95), de→en and en→de, all sentences translated |
| Text LID (CLD3) | same | per sentence — also labels the English disclaimer inside the German utterance as English |
| Recogniser-reported (Whisper tiny) | same | de and en labelled and routed (after two fixes, below) |
| Translators | M2M-100 418M q4_k; Hy-MT2 1.8B Q4_K_M; Index-Translate 2B Q4_K_M | 0.6–1.9 s / 5–8 s / 4–7 s per sentence here; quality rises in that order |
| Index-Echo 2B q8 | session on `paraformer_zh.wav`; live worker path `index_echo_live_test.dart` | correct zh transcript + English per cue; ~44× slower than real time on this CPU |
| Microphone | Linux release build, private PulseAudio null sink as the default source, talk played into it | `parecord` captures, sentences commit and translate on the board |
| System audio | `system_audio_live_test.dart` against the same server | 32.7 s captured, transcript complete |
| Dubbing, glossary, face-to-face, session audio (2026-12-01) | unit + widget tests (`live_dubber_test`, `translation_glossary_test`, `face_to_face_test`, `streaming_wav_writer_test`, screen test); **not yet run against a real TTS model, speaker and microphone**, and placeholder survival through M2M-100 / Opus-MT is unmeasured | unit tests pass; device check open |
| Fullscreen, layouts, stop | Linux build under Xvfb + openbox | `_NET_WM_STATE_FULLSCREEN` on F, restored on Esc; columns on L; stop saves the session to History with a snackbar link |

**Bugs the verification found and fixed** (each would have shipped otherwise):

- **2026-10-07, macOS system audio permission:** explicitly preflight/request
  screen capture access before enumerating ScreenCaptureKit content, add
  the usage description, and describe missing/stale authorization without
  claiming the user denied it. Local builds should use a stable signing
  certificate after dylib bundling so grants can survive rebuilds; the
  user still needs to enable capture in macOS Settings.
- **2026-10-07, microphone selection:** live setup now lists input devices
  with a system-default option and refresh button. Persist the platform
  device ID, pass the selected device to `record`'s PCM stream, and reject
  a disconnected selection instead of silently recording another input.
  Config round-trip and widget selection/persistence tests cover this.
- **2026-10-07, stateful live recognition:** use CrispASR's reported stream
  implementation instead of assuming every live model needs repeated-window
  transcription. Nemotron retains its encoder/RNN-T caches across new PCM
  chunks with the fixed German prompt; Qwen uses prefix rollback; Voxtral
  enables live decoding and gets cumulative updates from its delta API.
  Streams flush on pause/stop and close before the parent session. Offline
  recognizers retain buffered-window decoding. The toolbar tooltip and log
  identify the actual mode. On macOS Nemotron uses the CPU path rather than
  Metal's high small-graph dispatch overhead. Lag uses capture timestamps, since audio buffers
  cannot advance during a blocking call in the recognition isolate.
  Native library/package changes live in sibling `CrispASR-streaming-local`.
  Verified locally: 1,720 existing app tests, 2 model-free stateful worker
  cases (native and prefix), German Nemotron live-worker replay, and both
  Nemotron/Qwen public-ABI feed-partition/reopen tests. Build 96 bundles the
  new native engine and is installed as `~/Applications/CrisperWeaver-local-fixed.app`.
  Reviewed CrispASR #513: its slow ASR/translation revisions, final marker
  and backlog policy live in the CLI sink. They are compatible with these
  backend changes; the app does not yet implement that separate slow-pass UI.
- **2026-10-07, German live model selection:** Moonshine Streaming Tiny is
  English-only. CrispASR deliberately returns null when asked for German;
  the live UI repeated a generic transcription error instead of rejecting
  the setup. Tag the curated English Moonshine rows and validate the fixed
  source language against current catalogue metadata before starting.
  Nemotron also exposes language control tokens such as `<de-DE>` through
  its segment text and timed words; remove those on the live path. This is
  output cleanup, not a demonstrated fix for its poor recognition quality.
- **2026-10-07, MacBook M1:** overlapping VAD revisions could append a
  retained older speech span after newer spans. The pause detector then
  invented a long trailing silence and split continuous German speech into
  short utterances, losing recognition context. Keep the timeline sorted.
  Using the installed v0.14.0 engine and downloaded Parakeet v3 Q4_K, the
  FLEURS German fixture went from seven fragmented utterances (including
  dropped/duplicated words) to one complete German utterance. Regression:
  `test/live_translate/fixed_german_live_test.dart` (invocation in its header).
  Direct C-ABI decoding of the same fixture also passed on CPU and Metal.
  The original microphone audio was not retained, so its exact failure
  still needs a microphone retest. Parakeet auto-detects from audio and
  ignores the source-language hint; fixed mode labels/routes its output,
  rather than constraining its vocabulary to German.
- Linux system audio never captured anything — `parec --device=@DEFAULT_SINK@.monitor`
  is not a valid device; now `@DEFAULT_MONITOR@`, and a capture tool that
  dies surfaces as an error instead of a silent stream. Also fixes the
  transcription screen's system-audio mode.
- Whisper without a language hint transcribes as English — German speech came
  out translated. Live mode now passes `auto` until the language is decided,
  and recogniser/text reports label sentence by sentence instead of locking
  the utterance to its first report.
- Stop re-decoded the open audio and, on a busy machine, ran out of time and
  dropped it; stop now commits the hypothesis already on screen.
- A fixed 3-minute model-load deadline failed starts on a swapping machine;
  loading now waits (Stop cancels it), and a worker that dies fails at once.
- Sentences committed in one step all got that step's time; units now carry
  their last word's timestamp (History segments use it).

**2026-10-17 — CrispASR 369029c9 (0.8.43) and coverage round.**

- **Opus-MT (`marian`), 24 directions** in the catalogue (generated from the
  registry). `LiveTranslatorWorker` routes per sentence: the pair's model,
  else English pivot, else the general translator; one-direction models are
  never offered as "the" translator. Setup shows per-path coverage and
  downloads the missing models (`opus_mt_plan.dart`, unit-tested).
  Verified live (Parakeet v3 + CLD3, Opus-MT only): every sentence
  translated in 130–550 ms at load ~13 vs 0.6–1.9 s for M2M-100 earlier,
  with better text.
- **Second pass** (upstream `--translate-revise`): `RevisionPlanner`
  (unit-tested: paragraph per utterance/language, ≤4 sentences, backlog 3,
  only while the fast translator is idle) feeds a second translator isolate;
  a revision replaces its sentences' fast lines (✓ under the last one,
  earlier ones folded) on the board, in Copy and in History. Verified in
  the Linux release build under Xvfb (mic via PulseAudio null sink,
  Opus-MT fast pass, Hy-MT2 second pass).
- **Voice cloning**: `bt2-tts` (+transcript), `irodori-tts`,
  `moss-tts-local` added to `cloneCapableBackends`, checked against the
  engine's `crispasr_session_set_voice` arms; `bark` (`.npz`), `melotts`
  (needs an OpenVoice2 session), `outetts` (JSON) stay out.
- **ONNX Runtime on Linux**: `scripts/build_linux.sh`, `bundle_linux_libs.sh`
  and the release job fetch the pinned SDK and ship `libonnxruntime.so.1`
  next to `libwhisper.so` (`moonshine-onnx`, German Moonshine exports). Where
  the engine has no ONNX Runtime (Windows, mobile), `ModelService` no longer
  offers `moonshine-onnx` rows. `backend_dispatch_test` passes against a
  369029c9 build with ONNX Runtime.
- **Not added: Hikari** (English speech → de/ja/ru, `hikari` backend).
  Upstream: 1.7–2.8 s compute per audio-second on CPU, ~1.8 s on M1 — real
  time only on NVIDIA GPUs, which the app's release engines do not use.
- **Open, found here, not caused by this round:** under heavy load (steps of
  15–22 s, load 13–22) the live recogniser intermittently loses or merges
  sentences and audio LID mislabels a whole half; one run dropped two German
  sentences, another kept them but labelled the English half German. Needs a
  run on a normally loaded machine before it is called a bug or a load
  artefact; the 2026-10-06 runs of the same clip were complete.

**Not verified — do not claim.**

- Latency on real hardware. This VPS ran Parakeet at ~0.5–0.75× real time
  under load; upstream measured ~30 ms per audio second on an M1. The loop
  degrades gracefully when behind, but "keeps up live" is only shown upstream.
- macOS and Windows native code (fullscreen channel, wakelock plugin): built by
  CI (`build-macos`, and the new `build-windows` job), not run. Android/iOS
  immersive mode and wakelock: release builds only, not run on a device.
- Index-Echo at live speed (needs a GPU).

**Open, in the order they would help.**

1. Measure sentence → translation latency on an Apple Silicon Mac and a CUDA
   box; record it next to upstream's numbers in its `docs/streaming.md`.
2. Measure Nemotron native-streaming accuracy and latency on live microphone
   audio; its stateful session is now connected through the session bindings.
3. Optional second-screen output (board on the projector, setup on the
   laptop).

---

## 1. Engine status

Two engines behind the `TranscriptionEngine` interface (`lib/engines/transcription_engine.dart`):

| Engine            | State                                                                      |
| ----------------- | -------------------------------------------------------------------------- |
| `CrispASREngine`  | ✅ Primary. Dart FFI to `libcrispasr` / `libwhisper`. Dispatches across all 10 backends via `CrispasrSession`. |
| `MockEngine`      | ✅ Deterministic fake responses — used for UI work and CI.                 |

Earlier prototypes had separate `WhisperCppEngine` and `CoreMLEngine` values (method-channel wrappers). Dropped: whisper.cpp ships inside CrispASR, and CoreML acceleration will land as an opt-in inside libwhisper (`WHISPER_USE_COREML`) rather than a separate engine. `EngineType.sherpaOnnx` was dropped earlier for being a placeholder.

## 2. Model-family status

All 10 CrispASR backends are runtime-ready through `CrispasrSession`. The bundled `libcrispasr` must be linked with each backend's shared library; `CrispasrSession.availableBackends()` reports live at startup which ones this build has.

| Family               | Download | Runtime FFI                      | Notes                                    |
| -------------------- | :------: | :------------------------------: | ---------------------------------------- |
| Whisper              | ✅       | ✅ (default path)                 | Full features (word-ts, lang-detect, streaming, VAD) |
| Parakeet             | ✅       | ✅ via `CrispasrSession`          | Fast English ASR, native word timestamps  |
| Canary               | ✅       | ✅ via `CrispasrSession`          | Speech translation X ↔ en                 |
| Qwen3-ASR            | ✅       | ✅ via `CrispasrSession`          | 30+ langs incl. Chinese dialects          |
| Cohere               | ✅       | ✅ via `CrispasrSession`          | High-accuracy Conformer decoder           |
| Granite Speech       | ✅       | ✅ via `CrispasrSession`          | Instruction-tuned                         |
| FastConformer-CTC    | ✅       | ✅ via `CrispasrSession`          | Low-latency CTC                           |
| Canary-CTC           | ✅       | ✅ via `CrispasrSession`          | Shared canary_ctc_* pipeline              |
| Voxtral Mini 3B      | ✅       | ✅ via `CrispasrSession`          | Shared VoxtralFamilyOps loop              |
| Voxtral Mini 4B      | ✅       | ✅ via `CrispasrSession`          | Realtime variant, same loop               |
| Wav2Vec2             | ✅       | ✅ via `CrispasrSession`          | Self-supervised, public C++ API sufficed  |
| OmniASR (LLM)        | ✅       | ✅ via `CrispasrSession`          | Multilingual LLM-based ASR (300M)         |
| FireRed ASR2         | ✅       | ✅ via `CrispasrSession`          | AED Mandarin/English                       |
| Kyutai STT 1B        | ✅       | ✅ via `CrispasrSession`          | Streaming-style STT                        |
| GLM-ASR Nano         | ✅       | ✅ via `CrispasrSession`          | GLM-family multilingual                    |
| VibeVoice ASR        | ✅       | ✅ via `CrispasrSession`          | Large multilingual (~4.5 GB)               |
| MiMo ASR             | ✅       | ✅ via `CrispasrSession`          | XiaomiMiMo MiMo-Audio                      |
| MOSS-Audio 4B        | ✅       | ✅ via `CrispasrSession`          | ASR + audio QA + scene description          |
| LFM2-Audio 1.5B      | ✅       | ✅ via `CrispasrSession`          | ASR + TTS + S2S (English + Japanese)        |
| Mini-Omni2           | ✅       | ✅ via `CrispasrSession`          | ASR + TTS + S2S (Whisper + Qwen2)           |
| Parakeet-RNNT        | ✅       | ✅ via `CrispasrSession`          | RNN-Transducer variants (0.6B/1.1B)        |
| Higgs-STT            | ✅       | ✅ via `CrispasrSession`          | Whisper-v3 enc + Qwen3-1.7B dec             |
| ARK-ASR 3B           | ✅       | ✅ via `CrispasrSession`          | Whisper-RoPE + Qwen2.5-3B, 19 langs        |
| MOSS-Transcribe 2B   | ✅       | ✅ via `CrispasrSession`          | Qwen3-Omni enc + Qwen3 dec, streaming       |
| Gemma4-E4B           | ✅       | ✅ via `CrispasrSession`          | Larger Gemma4 variant (4B dec)               |
| ReazonSpeech v2      | ✅       | ✅ via `CrispasrSession`          | Japanese RNNT (619M, parakeet backend)       |
| Parakeet-CTC JA      | ✅       | ✅ via `CrispasrSession`          | Japanese CTC 1.1B (parakeet backend)         |
| DoTs-TTS             | ✅       | ✅ via `CrispasrSession`          | 2B AR + flow-matching TTS, voice cloning     |

The same unified dispatcher is shared with the Python (`crispasr.Session`) and Rust (`crispasr::Session`) wrappers — one C-ABI, three languages.

## 3. Platform status

| Platform | State | Blocker                                                                                      |
| -------- | ----- | -------------------------------------------------------------------------------------------- |
| macOS    | ✅    | None. `flutter build macos` + `scripts/bundle_macos_dylibs.sh` produces a runnable `.app`.   |
| Linux    | ✅    | None. CI `build-linux` job bundles all `.so`'s; local build needs a Linux host.              |
| Windows  | ✅    | Released via `release.yml`; `.zip` with `whisper.dll` + sibling backend DLLs produced on every tag. AVX-512 disabled (`GGML_NATIVE=OFF`, pinned to AVX2+FMA) to avoid crash on Zen3 CPUs (#19). |
| Android  | ⚠️    | KTS gradle only (Groovy + legacy CMakeLists removed). APK builds with Mock engine out of the box; real ASR needs `libwhisper.so` cross-built via `CrispASR/build-android.sh` and dropped into `android/app/src/main/jniLibs/<abi>/`. That wiring isn't automated in CI. File picker uses `FileType.audio` (broad MIME) + post-filter for reliable extension display. Adaptive icon enabled (API 26+). |
| iOS      | ⚠️    | Podfile rewritten to a clean minimal Flutter template. `pod install` should now succeed, but hasn't been CI-verified; the Xcode project still contains a Runner-Bridging-Header.h reference that's now a no-op. App icons regenerated with `remove_alpha_ios: true` — App Store alpha-channel rejection fixed. |
| Web      | ✅    | **HfSpaceEngine** routes ASR + TTS through the `cstr/CrispASR` HF Space via OpenAI-compatible HTTP API. Auto-selected on web; configurable server URL in settings. File picker uses `PlatformFile.bytes` (no filesystem). **CrispEmbed WASM** (1.1 MB) runs text embeddings client-side (~50-100ms/sentence) with Q4_K model (~19 MB) fetched from HuggingFace. `platform_utils.dart` guards all `Platform.*` calls. `deploy-web.yml` auto-deploys to Vercel on push. Live at `crisperweaver-web.vercel.app`. |

## 4. Feature status

| Feature                                    | State                                                                 |
| ------------------------------------------ | --------------------------------------------------------------------- |
| Model download + resume + cancel + delete  | ✅                                                                    |
| Quantised variants (q4_0 / q5_0 / q8_0)    | ✅ from `cstr/whisper-ggml-quants`                                    |
| Checksum skip toggle                       | ✅ in *Settings → Debugging*                                           |
| History (persisted)                        | ✅ `<app-docs>/history/*.json`                                         |
| Exports (TXT / SRT / VTT / JSON)           | ✅ via share sheet                                                    |
| Performance readout (RTF, WPS)             | ✅                                                                    |
| Logging + log viewer                       | ✅ ring buffer + optional file sink                                   |
| Inbound share (audio → app)                | ✅ Android intent filters, iOS doc types, macOS UTI open-in           |
| Desktop drag-and-drop                      | ✅ `desktop_drop` on transcription screen                             |
| Audio decoding (WAV / MP3 / FLAC)          | ✅ `crispasr_audio_load` FFI via miniaudio — no ffmpeg dep            |
| Compressed decode (MP3 / Opus; AAC)        | ✅ MP3/Opus via bundled `libglint` (§5.1.11), AAC via the operating system's decoder (`lib/native/system_audio.dart`) — tried before the ffmpeg/MediaCodec fallbacks, graceful WAV fallback when absent |
| Compressed export (MP3 / Opus)             | ✅ `GlintCodecService` / `AudioEditService.exportEncoded` via `libglint` — no external ffmpeg (§5.1.11) |
| Word-level timestamps (Whisper)            | ✅ via CrispASR 0.2.0                                                 |
| Language auto-detect (Whisper)             | ✅ via CrispASR 0.2.0 `crispasr_detect_language`                      |
| VAD (Silero) — end to end                  | ✅ shipped in v0.1.7 via CrispASR 0.4.4 `crispasr_session_transcribe_vad`; single Advanced Options toggle, Silero GGUF bundled as asset, whisper + session paths both wired |
| Streaming transcription (Whisper)          | ✅ via CrispASR 0.3.0 `crispasr_stream_*` — 10s window / 3s step       |
| i18n (en + de)                             | ✅ `flutter_localizations` + `lib/l10n/*.arb` (866 keys each, full en/de parity). All screens + widgets migrated, including the Model Management HF-repo dialogs and the speaker-enroll flow (May 2026) plus 33 newly-migrated strings for §5.25 features (June 2026). `flutter gen-l10n` succeeds on Flutter 3.35.1. Two paths stay deliberately inline (documented in-code): the Android-only "All files access" Settings dialog and the Translate auto-detect niche path — both carry an explicit "keep inline" rationale. |
| Real speaker diarization (library API)     | ✅ via CrispASR 0.4.5 `crispasr_diarize_segments_abi` — `lib/services/diarization_service.dart` now calls the shared lib (energy / xcorr / vad-turns / pyannote). MFCC/k-means stopgap removed. |
| Language auto-detect for non-Whisper backends | ✅ via CrispASR 0.4.6 `crispasr_detect_language_pcm` — `LidService` (`lib/services/lid_service.dart`) runs whisper-tiny LID before session backends when the user picks "auto" and any multilingual whisper model is downloaded. |
| Word timestamps for LLM backends           | ✅ via CrispASR 0.4.7 `crispasr_align_words_abi` — `AlignerService` (`lib/services/aligner_service.dart`) runs canary-CTC / qwen3-fa as a post-step for qwen3 / voxtral / granite when the user has word-timestamps enabled and an aligner GGUF is on disk. |
| Punctuation restoration (FireRedPunc)      | ✅ via CrispASR 0.5.x `PuncModel` — `PuncService` (`lib/services/punc_service.dart`) plus an "Restore punctuation" toggle in Advanced Options. Loads `fireredpunc-*.gguf` lazily; silently no-ops when the model isn't downloaded. |
| Dynamic backend discovery from libcrispasr | ✅ `ModelService.refreshFromCrispasrRegistry()` — calls `CrispasrSession.availableBackends()` + `crispasr.registryLookup` per backend, merges every linked backend's canonical GGUF into the model picker without any CrisperWeaver code change. Runs on every Model Management screen open. |

---

## 5. Open roadmap items

> **Archived 2026-06-12:** Shipped sections (§5.1 shipped items,
> §5.8 shipped items, §5.9, §5.23, §5.24 A/B/C/F-text-LID/G,
> §5.25, §5.26) moved to
> [HISTORY.md → "June 2026 — Shipped items archived from PLAN.md"](HISTORY.md).
> Earlier §5.2–§5.7, §5.11–§5.21 write-ups were already in HISTORY.md.

### 5.1 Competitor-gap features — remaining open items

Most of §5.1 is shipped — full write-ups in
[HISTORY.md](HISTORY.md). Only pending items below.

* **Platform-native share / receive — remaining tail:**
  - Windows file association: manual smoke test on a real Windows
    machine still pending.

* **5.1.9 Subtitle burning into video** — User selects a video
  file + transcript, gets a video with hardcoded subs. FFmpeg
  subprocess. ~1 day desktop-only. Misaligned with the
  cross-platform "no FFmpeg on the editing path" line we've
  held everywhere else — would need a Dart-side ffmpeg-kit
  wrapper or a pure-Dart muxer to fit. Deferred until either
  exists.

#### Tier D — skip / wait for demand

* Cloud sync (high effort, splits the privacy story)
* Web UI on top of the HTTP server (desktop app covers this
  audience already)
* Final Cut / Premiere XML export (real niche)
* Voice commands during recording (low value vs. UX complexity)

### 5.8 Advanced-Options — remaining open items

Most of §5.8 is shipped — see [HISTORY.md](HISTORY.md).
What's still pending (low priority — v1 covers the common case):

* **Alt-token follow-ups:**
  - **Beam-search alt capture**. Beam siblings are
    beam-conditional, not greedy alternatives, so v1 only
    fires on greedy. A meaningful beam-aware "show the K
    sibling beams' divergence point" UX would need a different
    whisper-side capture path and a different chip shape
    (sibling-walk rather than tap-to-pick). Defer until a
    user actually asks.
  - **Full word-level alt enumeration**. Whisper tokens are
    sub-word BPE, so a multi-token word like "kubectl" →
    `["kub","ect","l"]` only surfaces alts for the first
    content token ("kub" → "cub" / "tu" / …). Computing
    alternative WHOLE words would require a per-word
    token-tree expansion — out of scope for v1; the
    first-token alts cover most real ambiguity in practice.
    Documented in the C-ABI helper comment + the UI help
    string.

### 5.18 Test-suite speed — CoreML for whisper still pending

MTLBinaryArchive pipeline cache shipped (38× cold-start speedup)
— see [HISTORY.md](HISTORY.md).

**Still pending**:

| Win | Projected speedup | Status |
|---|---|---|
| CoreML for whisper on Apple Silicon (`WHISPER_USE_COREML=1` + paired `.mlmodelc`) | Whisper-tiny already 6 s; large-v3 → 2–3× | Deferred to a future CrispASR cycle |
| Re-download q4_k variants for vibevoice / orpheus | vibevoice 17:22 → ~4 min projected; orpheus 11:50 → ~5 min | **vibevoice q4_k available** (636 MB, baked June 2026); orpheus q4_k still pending on HF |

### 5.22 iOS on-device verification — pending

Static audit + xcframework bundling + plist cleanup all shipped
— see [HISTORY.md](HISTORY.md). What's left needs an iPhone:

1. **Mic permission prompt** — First `record.hasPermission()` must
   show the system mic prompt (`NSMicrophoneUsageDescription`
   already set). Verify initial-grant + "denied → Settings →
   toggle on" recovery.
2. **Streaming mic** — `AudioRecorder.startStream` with PCM16 @
   16 kHz is documented as iOS-supported but only the macOS path
   has been exercised. Confirm sub-second chunk cadence + live
   heartbeat.
3. **Recording → playback transitions** — `just_audio` configured
   with `AudioSessionConfiguration.speech()`; needs on-device
   confirmation that switching mic → file → mic is smooth.
4. **Background audio continuation** — `UIBackgroundModes =
   [audio]` declared; verify streaming mic survives screen-lock.
5. **Share intake** — "Open in CrisperWeaver" from Files / Mail
   delivers a path through `receive_sharing_intent`; verify the
   path is readable (security-scoped) and picked up correctly.
6. **`FilePicker.pickFiles`** — UIDocumentPicker copies to temp;
   verify the returned path is openable by `just_audio`.
7. **CoreML companion `.mlmodelc`** — verify
   `getApplicationDocumentsDirectory()` is writable for the
   unzip target and that the companion actually loads ("Loading
   Core ML model" in libwhisper logs).
8. ~~**`PrivacyInfo.xcprivacy`**~~ — **shipped**. Full manifest
   at `ios/Runner/PrivacyInfo.xcprivacy` declaring
   NSUserDefaults (CA92.1), FileTimestamp (C617.1), DiskSpace
   (E174.1), SystemBootTime (35F9.1). Audio data declared as
   AppFunctionality, not linked, not tracked.

**Risk:** medium-high. Item 1 (xcframework bundling) was the
only launch-blocker and is done. The rest are quality issues
that surface in use.

**Pre-existing detail on the xcframework bundling +
auto-fix audit:** [HISTORY.md → "iOS feature parity"](HISTORY.md).

### 5.10 Release polish

- Tag-based code signing for macOS + notarization (currently ad-hoc sign only).
- Signed Android APK.
- Windows MSI / EXE installer.

### 5.24 Backend wiring — remaining open items

Shipped items (A, B, C, F text-LID, G) archived to
[HISTORY.md](HISTORY.md) on 2026-06-12.

**D. Verification matrix — still pending:**
- indextts clone audio — roundtrip with indextts as the TTS leg +
  a reference WAV.
- voxcpm2 clone audio — roundtrip with voxcpm2 + a reference WAV.
- madlad + m2m100-wmt21 translation — add an opt-in translate live test
  (translate a known phrase, assert target-language keywords); confirm
  output is sane.
- Android ANR (lazy whisper load + chunked pool) and iOS kokoro
  (espeak-ng) still need on-device runs (see §5.22).

**G. CrispASR 110fd5ce integration backlog (surveyed 2026-08-26).**
The pin moved v0.8.25 → `110fd5ce` (534 commits). Behavioural fixes we
inherit without writing any Dart:

- **#350** — `transcribe_chunked` on non-JA Parakeet. Between 0.8.24 and
  0.8.28 (i.e. in shipped v0.9.9) a `chunk_seconds = 0` call collapsed to
  ONE full-length decode that silently dropped whole spans of speech. The
  app calls `transcribeChunked` with `chunkSeconds: 0` by default, so
  every Parakeet long-form transcript in v0.9.9 is suspect.
- **#385** — session progress never moved on the unified long-form
  dispatch, so the app's progress bar and `getTranscriptionProgress()`
  poll sat still for the whole decode on those routes.
- **#393** — the Windows cache probe missed GGUFs larger than 2 GiB and
  re-downloaded them every launch.
- **#384** — bare voice names now resolve against the voice dir in five
  TTS adapters.
- **punc** — XLM-R punctuation models returned EMPTY output on the
  default path; `PuncService` gets that back for free.
- **#388** — inter-utterance pause preserved (whisper.cpp#2279 backport).
- **#324** — WeSpeaker/spectral diarization now reaches Accelerate and
  has an opt-in GPU embedder.

New Dart-visible surface, not yet wired, in rough value order:

1. `session.outputSampleRate` / `inputSampleRate` (#332) — **DONE**,
   `TtsService._probeOutputSampleRate`. Was the fix for playing every
   backend at an assumed 24 kHz.
2. `setSensitivity(...)` — **DONE**. Preset picker at the head of the
   fallback-thresholds tile. Preset and the four sliders are mutually
   exclusive by construction: the C side treats a later
   `set_fallback_thresholds()` as overriding a preset, and we fire those
   unconditionally, so sending both would discard the preset every time.
   Wired on BOTH arms — `CrispASREngine` and `transcription_worker` — the
   pooled one being the default route.
   *Also fixed in passing:* the pool never forwarded the four thresholds
   at all, so those sliders were inert on the default path.
3. Diarization `minSpeakers` / `maxSpeakers` / `numSpeakers` +
   `foxnoseEmbedderPath` (#324) — **DONE**. `wespeaker-resnet34-lm`
   catalogued (23 MB, `ModelKind.diarize`), `_findFoxnoseEmbedder()`
   mirrors the pyannote resolver and degrades to vad-turns on a miss.
   The three hints had been accepted-but-ignored since the API was
   written; foxNose is the first method that consumes them.
4. `setSpeakerIdentity(...)` — **PARTLY DONE**. `TtsService.prepare`
   declares `real_person` for a user-supplied reference WAV and
   `synthetic` otherwise. The other half is per-voice provenance: a baked
   preset speaker MAY be a named donor or a corpus speaker (VCTK p225),
   and Art. 3(60) attaches to the audio resembling that person — but the
   catalogue carries no provenance per voice, and asserting `real_person`
   for every preset would make the Art. 50(4) reminder meaningless.
   Needs a provenance field on the voice entries. See §15.2g.
5. `setTtsReferenceLanguage` (#329) — **DONE**, `TtsService.prepare`
   (`referenceLanguage:`). No UI yet: callers pass it, the synthesize
   screen does not ask for it.
6. `setMinSpeechTokens` (#360) — **DONE**, `TtsService.prepare`
   (`minSpeechTokens:`). No UI; MOSS TTS is the only consumer.
7. Chat C ABI abort — **DONE**, `LlmAbortFlag` +
   `local_llm_cleanup_service.cleanupBatch`. A SendPort cannot deliver a
   cancel to the worker: its event loop is blocked inside the synchronous
   native `generate` for the whole generation. So the flag is one `Int32`
   on the shared native heap — isolates share no Dart heap but do share a
   process — polled by the `shouldContinue` predicate from inside the
   native call. `CleanupCancelToken` was previously only read BETWEEN
   segments. **Unverified on a real model**: needs a chat-capable
   libcrispasr plus a 3B GGUF; the shared-word mechanism itself is
   covered by `test/llm_abort_flag_test.dart` across a real isolate
   boundary.
   `countTokens` — **DONE**. `LocalLlmBackend.countTokens` +
   a `count_tokens` worker command, used as a pre-flight in
   `cleanupSegment`: prompt tokens + the reply reserve must fit `nCtx` or
   the segment is returned unchanged. The failure it prevents is silent —
   llama.cpp drops the overflow rather than erroring, so the model tidies a
   TRUNCATED transcript and returns confident prose for text it never saw,
   which the caller cannot distinguish from a good result. A null count
   (dylib without the symbol) proceeds rather than blocking.

Held back deliberately: **confucius4-tts** is in `engineOnly` — see the
reasoning in `test/backend_dispatch_test.dart`. Short version: zero-shot
only (unintelligible without `--voice`, the #22 failure shape), the
session `set_voice` arm still wants `CRISPASR_CONFUCIUS4_COND_DIR`
externally-computed w2v-BERT features, and it needs three GGUFs.

**E. Process.** Each new engine backend follows: CrispASR dispatch (in a
worktree) → app `ModelDefinition` + `BackendRepo` → drop from guard
`pending` after the dylib rebuild → release. The guard test fails any
catalogue entry whose backend has no dispatch arm, so catalogue and
engine can't silently drift.

**G. MOSS-Diarize + MOSS-TTS — DONE (2026-07).**
Both already compiled into the CrispASR flutter-bundle lib (unconditional
`add_library` + auto-pulled into crispasr-lib), so this was pure catalog
wiring: `moss-diarize` (backend `moss-diarize`, repo
`cstr/MOSS-Transcribe-Diarize-GGUF`) — single-pass ASR + speaker
diarization + timestamps, surfaces as an ASR model with the Ask +
source-language fields enabled; and `moss-tts` (backend `moss-tts`, repo
`cstr/moss-tts-v1.5-GGUF`) — voice-cloning TTS (Qwen3-8B) with the
`moss-tts-v1.5-codec` companion (loaded via setCodecPath) + a reference
voice WAV. Added: 3 `ModelDefinition`s, 2 `recommendedDefaultModels`, 2
`BackendRepo`s, `kindForBackend` tts entry, capability sets, and the
build-script `BACKEND_TARGETS` for early-error parity. Live download +
run validation pending (moss-tts is desktop-class: ~5 GB + ~3.4 GB codec).

**H. CrispASR 0.8.10 backend catch-up — DONE (2026-07, v0.9.1).**
The `backend_dispatch` guard (runs only with the real dylib) flagged
engine backends the catalog had drifted behind on. Added `omnivoice`
(TTS, +tokenizer companion), `irodori-tts` (TTS-JA, +DAC-VAE companion),
`voxtral-tts` (TTS, CC-BY-NC-4.0), `canary-qwen` (ASR), and completed the
partial `nemotron` (ASR) entry; fixed `cosyvoice3-tts` `kindForBackend`
classification. The dispatch guard's allowlists were reconciled:
`tada-1b`/`tada-tts-1b`/`tada-3b-ml` + `reazonspeech` are engine dispatch
aliases (→ `engineOnly`), and `canary-ctc-aligner` is an
AlignerService-consumed forced-aligner, never session-dispatched (→
permanent `pending` exemption). Nemotron ASR live-verified on jfk.wav.

**I. detectBackendFromGguf binding bug — FIXED (2026-07, v0.9.1).**
The `crispasr` package's `detectBackendFromGguf` checked `if (rc != 0)
return null`, but the C ABI returns `strlen(name)` (>0) on a match / 0 on
no-match — so it returned null for EVERY detected backend, silently
killing the #30 GGUF auto-routing and ModelService's post-download
correction. CrisperWeaver now calls the ABI directly with the correct
contract via `lib/native/crispasr_detect_native.dart`; the engine +
ModelService use it. Verified live: the real `cohere-transcribe-arabic`
GGUF resolves to `cohere` and transcribes through the cohere arm (#30).

**F. bidirlm-omni embedding — DONE (§12.3b, §12.8f).**
`bidirlm-omni-2.5b` wired end-to-end: catalog entry, CrispEmbed
stub parity (`encodeAudio`, `hasAudio`), `SemanticSearchService`
cross-modal scoring, `HistoryService.computeAudioEmbedding()` path
verified with JSON round-trip test. Live validation pending on a
machine with the 1.7 GB omni model downloaded.

---

## 6. Adding a new backend

Three-step recipe:

1. In `CrispASR/src/CMakeLists.txt`, in the *Dart FFI multi-backend linkage* section, add:
   ```cmake
   if (TARGET canary) target_link_libraries(whisper PUBLIC canary) endif()
   ```
2. Add a `#if __has_include("canary.h")` block to `CrispASR/src/crispasr_dart_helpers.cpp`, plus a `case "canary":` arm in `crispasr_session_open_explicit` and `crispasr_session_transcribe`.
3. `cmake --build build --target whisper` and copy both `libwhisper.dylib` + `libcanary.dylib` into the app bundle's `Contents/Frameworks/`.

CrisperWeaver picks up new backends automatically through `CrispasrSession.availableBackends()` — no Dart changes needed. If the user picks a backend the bundled libwhisper wasn't linked with, the load error names exactly which backends ARE available.

## 7. Server modes — built-in vs CrispASR-CLI

**Built-in** (round 5, May 2026): CrisperWeaver ships its own
Dart-side `shelf` HTTP server, toggleable from *Settings → Local
HTTP server*. Bound to `127.0.0.1:8765` by default. Exposes:

- `POST /v1/audio/transcriptions` (multipart upload, OpenAI-shaped
  json/text/srt/vtt response) — routes through the loaded ASR.
- `POST /v1/audio/speech` (JSON in, 24 kHz mono WAV out) — routes
  through `TtsService`.
- `POST /v1/translations` (JSON in, JSON out) — routes through
  `TextTranslationService`.
- `GET /health` (liveness check).

This is the parity path for both desktop and mobile (iOS can't
spawn subprocesses), and avoids loading two copies of every backend
into RAM.

**CLI alternative** (still available for advanced users): CrispASR
ships an HTTP server binary (`examples/cli/crispasr_server.cpp`)
with `POST /inference`, `POST /v1/audio/transcriptions` (OpenAI-
compatible), `POST /load`, `GET /backends`. Desktop builds *could*
bundle the `crispasr` binary and spawn it in server mode for users
who want process isolation or fewer dylibs. We don't bundle it —
the in-app server already covers the use case end-to-end.

---



---

## Archived sections

§0 and §8–§17 lived here until 2026-08-03 and are now in
[HISTORY.md](HISTORY.md) under their original numbers:

| § | What it was |
|---|---|
| 0 | CrispASR 0.6.x parity sweep (May 2026) |
| 8 | Codebase optimisation plan |
| 9 | CrispASR parity + full test coverage + CLI/server parity |
| 10–12 | CrispASR 0.7.x / 0.8.x / 0.8.7 parity + integration sweeps |
| 13 | EU AI Act compliance (July 2026) — the original sweep |
| 14 | CrispASR 0.8.12 + CrispEmbed 0.15.1 dependency update |
| 15–17 | EU AI Act audit remediation; audit round 2; store-readiness round 7 |

§18 (issue #35 — every reported workflow break, 2026-08-29) was written
straight into HISTORY.md; it never lived here.

Audit rounds 3–6 were written up in `docs/AI_ACT_RISK.md` §9 rather than
here, and that document stays **live**.

## E. German Moonshine coverage — local work 2026-10-07

Audit requested checkpoints and inherited licenses. Add MIT German Tiny and
Streaming Tiny/Small with isolated companions; wire ONNX execution through
CrispASR. Keep non-commercial fidoriel derivatives excluded from release builds.
Validate model loading and German recognition before rebuilding the local app.

Completed locally in build 99: six MIT deployment variants installed for testing,
38 catalog artifact hashes verified, 18 native batch results and six real-audio
live-worker replays passed. Fixed low-level VAD input and protected its warm-up
history from rewriting earlier speech. A deterministic fixture verifies one
stream/flush and stop-tail preservation. Analyzer clean; 52 focused regression
tests pass. Full Zoom recording transcribed locally with Whisper large-v3-turbo;
audio, transcript and validation artifacts are outside Git. CrispASR checkout
also includes merged PR #513, whose revision CLI tests pass. No changes pushed.


## F. Headless live microphone CLI — local work 2026-10-07

Implemented locally: `live` with macOS input listing/selection, reusable GUI ASR worker,
16 kHz PCM capture independent of decoding, WAV + JSONL diagnostics, graceful
stop and bounded startup/shutdown. Validate against file replay and the attached
Sennheiser SP 20 for Lync. Cohere drafts wait for 3 s and keep up to 25 s acoustic
context, rather than cutting near each committed word. Setup/usage: [docs/CLI_LIVE.md](docs/CLI_LIVE.md).
Validation: 50 focused tests pass (one unrelated optional TTS test skips); actual 30 s Sennheiser capture and matched real-time
Cohere/Moonshine replay retained under `~/Documents/CrisperWeaver/live/validation-20261007/`.
Changed-file analysis is clean. Full analysis retains pre-existing lint notices and
two base-pubspec sibling-path warnings (local dependency overrides resolve the packages).
The installed Flutter app has not been rebuilt for these latest worker changes.

Further local calibration: 119.936 s Sennheiser capture, matched 5 s-cadence
replay, and raw/gain/light-cleanup decoding on three 30 s snippets are saved in
`~/Documents/CrisperWeaver/live/sustained-20261007/`. Cohere kept pace under
concurrent machine load, with occasional 6–8 s processing spikes. Preprocessing
showed no consistent transcript improvement. Added reproducible comparison
script, richer timing summaries and first-draft scheduling fix. 50 focused tests
pass; the 22 worker/committer tests also pass after the scheduling change.

## G. Release 0.14.1 build 100 — 2026-10-07

Requested local GUI rebuild and GitHub CI delivery to both TestFlight groups.
Backend fixes published in CrispASR PR #515, immutable pin cacb2cb1. Full app
suite: 1,737 passed, 121 optional/model-dependent skips. Full analysis has only
two existing sibling-path warnings on this Mac (the local overrides resolve
those packages); lint notices were fixed. The CI checkout creates those siblings.
Four TestFlight client tests pass and existing Apple builds/groups were inspected
read-only. CI now includes explicit group assignment and external beta-review
submission after both Apple upload jobs. Build/release results are pending.

Release preflight after version synchronization: 1,737 tests pass, 121 skip;
changed-file analysis is clean; web release build passes. Backend CI follow-up
fixes Dart formatting and optional-ONNX configuration auditing.


Release follow-up: build 100 was built, signature-checked, installed and launched
locally. GitHub's clean downloadable macOS build exposed an extra directory
level in the official ONNX SDK archive. The fetcher now normalizes the layout;
a real download, cache reuse and C++ header compile pass. Release 0.14.2 build
101 pins this repair (2bf39c58), superseding the failed 0.14.1 release attempt
without moving its tag. TestFlight delivery remains pending.

---

## H. Local speech-production workflows — independent requirements (2026-12-19)

**Status:** proposed, no implementation or feature-completion claims. A
public-documentation-only product survey of VoiceStudio at
[`24370011211a`](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/README.md)
(v0.6.2-beta.1 merge) identifies useful workflow patterns. It is not a
proposal to port the AGPL-3.0 application, its look, or its code. CrisperWeaver
is already AGPL-3.0-or-later; that existing project licence stays unchanged,
and the stricter ecosystem rule against importing third-party copyleft
implementation remains in force. The survey did not inspect VoiceStudio
source code, run its app, or establish that all documented features work.

**Baseline / non-goals.** We already have local ASR/TTS, models and
companion downloads/resume, a browser runtime, presets, persistent batch
queue, watched folders, system hotkeys, waveform/transcript editing,
speaker renaming, comparison, glossary, voice design/cloning, caption
exports, live spoken translation (§D), and an opted-in local HTTP
server (§7). Build on them, not parallel versions. What is missing from
that documented baseline is an integrated, revision-aware offline
production flow: corrections that preserve the source, editable timed
projects, resumable per-item synthesis, trustworthy output quality and
model/resource readiness, and controlled automation. CrispASR owns
inference, truthful capability/quality reports, and engine/pure-audio
primitives; CrisperWeaver owns persistence, all screens, orchestration,
human review, consent, disclosures and export routes.

Keep B1–B6 as the ship and on-device verification priorities. H0 is a
condition of every H item; H1/H2/H6 are independently useful and are the
first incremental app work. H3 is the MVP production flow; H4/H5 extend
it; H7 is subsequent automation, not a prerequisite for dubbing. Desktop
first for nontrivial media/background work, then separately prove mobile
and browser/Lite limits. No requirement implies a network request,
download or cloud fallback without the existing explicit user choice.
Remote inference, remote GPU workers, telephony/voice agents, voice
conversion, arbitrary plugins and music generation are out of scope.

### H0. Clean-room and dependency/preflight gate (standing, P0)

- [ ] Keep this requirements section and the cited public-facing
  descriptions as the handoff; do not copy VoiceStudio's code (including
  scripts, tests, algorithms expressed as source, schemas or API payloads),
  UI arrangement/artwork, prompts, fixtures, model bundles, voice samples,
  build/install logic or docs wording. Build independent Flutter/Dart
  workflows over our own existing services and CrispASR ABI. Keep
  competitive research and implementation separate; future implementation
  reviews these requirements and independently licensed upstream specs,
  not VoiceStudio sources. Record implementer provenance/independent
  references and design choices in PRs.
- [ ] Before enabling any new dependency or downloadable bundle, inventory
  the exact library, executable/runtime, codec, transitive dependencies,
  weights/checkpoint, tokenizer, voice, companions, data and respective
  SPDX/licence terms, origin and immutable revision/hash. Prefer MIT,
  BSD, Apache-2.0; only use an explicitly approved licence exception
  (e.g. accepted MPL-2.0) after obligations review. Unknown, noncommercial,
  incompatible copyleft and execution-only licensing are not grounds for
  shipping in the production path (including model packs); keep existing
  intentional exclusions. VoiceStudio's default OmniVoice checkpoint is
  documented as noncommercial; do not infer eligible weights from an
  engine's source licence or from catalogue presence. No new download
  host or opaque executable is introduced by this plan.
- [ ] Re-open §B5's compliance audit and update PRIVACY.md, AI_ACT_RISK.md,
  user disclosures/claims for any changed surface. In particular no
  emotion/affect recognition or inference from reference recordings, no
  open-roster identification, no automatic voice cloning from diarisation
  or imported audio, and no authority/consent inferred from access to a
  file. Cloning remains explicitly consent-gated with local-only
  biometric/reference handling and current synthetic-content controls.
- **Done when:** PR licence/provenance matrix independently confirms
  every shipped asset and code dependency; source/screenshot/test fixture
  copying is absent; the existing licensing and compliance tests and
  documented platform/flavour path audit cover the new routes.
  Block unresolved cases, do not lower existing requirements to claim parity.

### H1. Preserve raw recognition and editable transcript revisions (P1)

**Inspiration:** [documented transcription review](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/electron-transcriptions.md).
Reuse HistoryService, transcript editor, cleanup and AlignerService.
Existing in-place editing updates History JSON; retain that UX but add
a versioned, reversible source/edited/cleaned-or-translated representation
with distinct origin information and stable segment IDs. Keep original
timing/confidence tied to the source words; altered/inserted text has
unknown timing unless independently aligned against the audio. Explicit
compare, restore and re-export the selected revision. An interrupted or
failed background recognition/cleanup must not destroy the last complete
revision; no automatic rerun. Depend on CrispASR timed-ASR quality metadata
(CRVS03), not invented word timings.

- [ ] Versioned backward-compatible migration of History and export
  selection; revision lineage, original snapshot and user-selected current
  edition; reuse existing disclosure fields and alignment service.
- **Done when:** model-free multi-cue tests edit one word, remove a
  sentence and insert text; source stays byte-equivalent, edited timing is
  not falsely presented as recognized/aligned, restore survives restart,
  and exports identify version/origin and never silently lose AI marks.
  Legacy histories load, failed/cancelled jobs preserve the selected
  completed copy, and deleting the history removes linked revisions.

### H2. Model readiness planner and real device evidence (P1)

**Inspiration:** [model download guidance](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/downloading-models.md)
and [README platform/model claims](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/README.md).
Extend ModelService, StarterModels, memory/diagnostics and §B0 rather
than replacing their current catalogue/cache. A task-oriented installation
plan (e.g. transcription, translation, narration, timed speech) presents
the *minimal eligible* ASR/TTS/translator/aligner and required companion
set, exact missing download bytes versus cached bytes when known, disk
headroom, available/unsupported capabilities, licences and model/device
limits before asking to fetch. Show indeterminate status honestly when
unknown. Consume CrispASR capability/license manifests (CRVS01) and
runtime/device/phase telemetry (CRVS02). Keep curated installed-model
path explicit; expose a non-invasive local health probe for an installed
model on its actual supported runtime and actionable CPU fallback
warnings. No pretend GPU success from an adapter name or silent
downgrade/change of model. Do not copy external model-pack definitions,
downloaders, mirror lists, or installer commands. No automatic mirror.

- [ ] Add thin app-side readiness and preflight UI for existing downloads,
  runtime discovery, local-only phase/duration/memory/RTF diagnostics.
  Evaluate throughput bottlenecks before any extra parallel-range download
  work; retain byte-exact resumability/integrity and explicit URL policy.
- **Done when:** EN/DE task fixture with a cached asset and a missing
  companion gives correct remaining bytes (or explicit unknown),
  licence/availability gating and cancel/resume; offline, low-disk,
  missing-runtime, wrong-language and failed-GPU probes give specific
  results. Tests prove rejected/cancelled manifests do not publish partial
  files and no second AI provider is used. Record actual measured cold/warm
  performance on representative M1, CPU and accelerator hosts, report
  device and artifact revision, and do not broaden supported claims without
  real-built-app evidence; browser/Lite policy remains unchanged.

### H3. Offline timed-language production project (P1 after H1/H2)

**Inspiration:** [documented dubbing workflow](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/electron-dubbing.md).
This is a non-live project using our audio editor/history,
TextTranslationService, glossary and TtsService, not a second live-caption
mode. Initial MVP uses local audio or local SRT/VTT, optionally paired
source and target subtitles; no new video stack or URL downloader.
Prepare/import separately from inference, persist stable source-relative
cue identifiers, original transcript, reviewed per-language text and
timing, anonymous speaker labels, per-cue manual timing edits, and user
selected preset/synthetic voice assignment per speaker. Existing
speaker renaming must not implicitly identify a person or enroll a clone.
Imported, user-written and translated text have distinct provenance; an
intentional silent cue is not a translation failure. Let users edit,
search, review, audition, undo, and re-open a cue after seeking the
source; preserve original and other language editions. Existing glossary
is shared; translator and local models are explicitly selected.
Keep independently reviewed per-language voice assignments and timing.
If a user chooses cloning for a speaker, reuse our consent-gated wizard
individually; saved consent and identity must remain appropriate for each
use/output, and withdrawal/deletion must invalidate dependent takes.
No deriving a reference voice automatically from a source clip.

- [ ] Persist project revisions atomically, distinguish source/translation/
  speech/assembled-export readiness, and validate inputs before
  model initialization (malformed subtitles, missing/ambiguous languages,
  cue windows and reference consent). Add independent, accessible Flutter
  project/editor UX with progress and localized strings.
- [ ] Reuse existing ASR/diarisation/alignment for source audio; skip ASR
  when accepted source subtitles suffice; skip translation on provided
  target text. Generate through capability-aware TTS and fixed source-time
  windows, warn about overflow/quality and offer manual shortening or
  timing adjustment; never silently truncate speech or shift downstream
  cues. Depend on independently validated CrispASR cue-fit primitives
  (CRVS04); until available, fail an overlong cue with an actionable
  warning instead of intrusive automatic processing.
- **Done when:** a two-speaker, multi-cue fixture can be imported from
  audio or subtitle-only, translated into two languages, saved/reopened,
  edited and auditioned with original timing and per-language edits
  intact. No overlap/cumulative drift on supported nonoverlapping cue
  exports; explicitly reject unsupported overlap cases. Output standalone
  WAV and reviewed subtitle formats first; unfilled cues and missing
  voices block generation; only permitted consent-checked voices can
  render. Verify on a real model and built desktop app with synthetic or
  consented fixtures.

### H4. Durable rendering and long-form narration (P2 after H3)

**Inspiration:** [dubbing guidance](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/electron-dubbing.md) and
[long-form narration](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/electron-longform.md). Extend existing
BatchQueueService/BatchPersistenceService rather than spawning an unrelated
queue. Generate local per-cue/per-section artifacts with independently
documented cache identity derived only from effective inputs (text, timing
and voice/consent version, language, supported style/speed/seed, complete
model identity, synthesis and postprocess settings). Changing a cue or
voice invalidates dependent artifacts; assembly settings invalidate only
assembly. Keep limited alternate takes with explicit audition and
selection; prepare a work estimate and per-item status, support cancel
and resume after verified committed checkpoints, and preserve the prior
published playable mix until replacement completes. Changed or cancelled
jobs must not publish stale outputs as current. Audio must remain playable
without an available inference model. Add chapter/script narration from
TXT/Markdown, named projects and a chapter cue sheet using actual export
durations; richer document import or M4B/video containers only after
licence/platform feasibility review. Bound disk, memory and parallel job
resources, preserve references and allow erasure; no private data in Git.

- [ ] Add durable per-item generation and assembly, explicit progress/
  failure/cancel states, verified artifact reuse, render revision and export
  validation. Reuse the same TTS and synthetic-output pipeline for
  narration, timed projects and standalone synthesis.
- **Done when:** a four-cue test changes one line and only rerenders that
  line plus assembly (other checked artifact digests unchanged); change
  inherited model/voice settings and all dependent takes rerender; consent
  withdrawal blocks old-dependent exports. Killing/reopening midway
  resumes a verified remainder only on request, prior mix still plays and
  chapter/time totals match final audio. Long fixtures show bounded memory
  and cancellation before a replacement is published, with actual model
  smoke on a built desktop release. All generated and mixed output surfaces
  re-enter marking/disclosure checks rather than assuming input marks
  survive processing.

### H5. Studio output quality and repeatable takes (P2; H2 first)

**Inspiration:** [documented audio quality](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/audio-quality.md)
and [voice design](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/electron-voice-design.md). Augment the
existing synthesis and pronunciation lexicon, not another design screen.
For backends reporting support, expose explicit repeatable sampling/seed,
speed, optional duration and user-specified neutral acoustic settings
only; no affect recognition from input. Saved settings create a revision,
not a promise of bit-for-bit repeatability on unsupported runtimes.
Separate original/native-rate editing master from delivery export.
Offer editing precision and actual channel/sample rate/size only where
CrispASR CRVS05 or our existing codec can preserve it, never label
upsampled/quantized PCM as higher-precision original. Provide opt-in,
non-destructive local signal checks (clipping, silence, invalid samples,
duration/level) with seek-to-time warnings, not unsupported voice similarity
or subjective quality claims. Optional ASR loopback compares intelligibility
to the script without collecting user audio or identifying speakers; expose
limitations.

- [ ] Quality controls use a capability matrix and current lawful
  provenance/marking on audition, saved takes, compressed output, server
  and export. Optional mastering remains separate, with version/format
  evidence; reapply/verify marks on newly processed output. Any video
  container/stem mix work is separately deferred behind H0 and the
  existing §5.1.9 restriction, not a hidden FFmpeg dependency. For a
  future media path, prefer reuse of CrispAudio with independently
  audited codecs and legally usable synthetic fixtures.
- **Done when:** fixtures verify finite samples, actual header/sample
  precision and channel/rate, seekable warnings without modification,
  backend's supported settings only, no asserted reproducibility absent
  measurement, final playback and published bytes match the chosen
  version, and audio marking/disclosure survives each output route or
  publication fails explicitly. Baked, designed and consented clone
  cases all pass compliance-boundary tests; add actual engine A/B
  measurements with public or self-recorded fixtures and document scope.

### H6. Reliable desktop dictation handoff (P1, independent of H3–H5)

**Inspiration:** [documented dictation experience](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/features/dictation.md).
Our system hotkey already supports push/toggle recording. Improve the
short-form result handoff (optional floating status, truthful elapsed
status, local preset vocabulary, explicit paste/copy and recoverable
transcript) while reusing existing capture/permissions and local engine.
Bind insertion to the originally selected user target only; if that
window/focus/permission changes, do not inject into another window or
auto-submit anything. Offer an explicit copy or result panel instead.
If using the clipboard, preserve its original contents on successful
insert only while still our own value; never overwrite a later user copy.
Respect OS-specific accessibility/input permission; skip unsupported
platforms. No reading background application contents.

- [ ] Add target tracking, cancel/fallback/status and per-app integration
  tests using only platform-native, permitted APIs. No new network
  destination and no assumption a Wayland/macOS/Windows integration
  works before actual testing.
- **Done when:** push and toggle work in a built app; focus switch,
  cancellation, denied permission, destroyed target and intervening user
  clipboard change leave speech retrievable but never inserted into a
  wrong field. No clipboard overwrite on a later copy. Record real
  macOS/Windows/Linux results and supported paths, EN/DE ARB parity.

### H7. Typed local recipes and least-privilege automation (P3)

**Inspiration:** [documented local workflow feature](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/calls.md)
(audio/text workflow portions only) and [MCP guide](https://github.com/debpalash/VoiceStudio/blob/24370011211af4dd5b58e3844cb4da656849c999/docs/mcp.md).
A minimal reusable preset extension can compose local file→ASR→local
translation→TTS→export, or text→narration; use our services/queue with
typed, validated linear steps, explicit inputs/outputs/models and
capabilities. No arbitrary code/action nodes, plugins, telephony or
remote scheduler. Require explicit run/retry, show a changed-settings
or dependency readiness indicator, checkpoint steps as in H4, never
auto-launch inference on reopen. Validate all settings and licence/
consent requirements before work; cancellation stops scheduling. No new
cloud fallback and no biometric profile access via recipes. After the
queue/recipes work, evaluate common CrispASR service contracts (CRVS06)
and an optional authenticated local MCP adapter over the existing §7
server, independently designed for **installed legal-model inventory,
health, user-approved transcription/narration jobs, job status and
cancellation**, not an API-compatible VoiceStudio clone. No arbitrary
filesystem / history dump / voice enrolment or cloning via automation;
user-selected existing synthetic voices only. Scope file access to
explicit grants, bound inputs/work/retention, do not return unbounded
audio inline, redact log/diagnostic data, and require explicit
per-job approval for generation. Remain off by default and ordinarily
loopback-only; respect Full/Lite and mobile/browser policy, never enable
network ingress to make a local feature work.

- [ ] Reuse the same validated queue, model readiness, selected local
  services, disclosure/consent and artifact publishing boundaries across
  UI and optional adapter.
- **Done when:** model-free tests catch invalid step types,
  unsupported models, and missing grants before compute; cancel/restart
  checkpoint and dependency invalidation tests run; deleting the recipe
  removes only its owned work and not original user media.
  Built desktop smoke runs one local recipe and optionally a real local
  MCP client; unauthorized reads/jobs, remote connections, ungated clone
  requests and Lite policy violations remain refused, and output matches
  direct-app disclosures. Keep optional automation off builds that
  cannot enforce these controls.

**Verification discipline for H:** new code must pass §C's Flutter
analysis/full test suite, real-engine dispatch tests (not only mocked
FFI), independent UI tests for all enabled surfaces, and §B6's real
build walk-through. Add focused EN/DE fixtures using entirely original
or clearly licensed recordings/text; no source or media from the
survey. Preserve documented limitations and keep each item unchecked
until its acceptance evidence exists.

### Piper catalogue provenance

- Piper catalogue provenance (2026-12-31): exact December Cori/MLS/Thorsten-emotional payloads only; legacy Lessac/Ryan and unpinned M-AILABS held. No deletion. Resolve the original May ONNX revision and weight rights before reinstatement; qualify replacement Thorsten-medium from rdh. HF card write access is pending.
