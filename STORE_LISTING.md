# Store Listing Metadata — CrisperWeaver

Use this file to fill in Google Play Console and App Store Connect
fields. All text is pre-formatted to fit character limits.

---

## App Name
**CrisperWeaver** (14 chars — fits 30-char limit on both stores)

## Short Description (80 chars — Google Play)
Offline speech-to-text & text-to-speech. 40+ ASR models, no cloud required.

## Subtitle (30 chars — App Store)
Offline Transcription & TTS

## Promotional Text (170 chars — App Store, editable without review)
Transcribe audio to text on your own device. 40+ speech recognition models,
20+ text-to-speech voices, real-time streaming, word timestamps, and more.

## Full Description (4000 chars — both stores)

CrisperWeaver is an offline-first audio transcription and speech synthesis
app. Transcription and synthesis run on your device — no accounts, no
analytics, no tracking. Models are downloaded once from HuggingFace, and
two optional features use the network only if you switch them on (see
PRIVACY below).

SPEECH RECOGNITION
- 40+ ASR model families: Whisper, Parakeet, Canary, Qwen3-ASR, Voxtral,
  Granite Speech, FastConformer, Wav2Vec2, SenseVoice, Moonshine, and more
- Word-level timestamps with CTC forced alignment
- Voice activity detection (Silero, FireRed, MarbleNet)
- Speaker diarization (energy, cross-correlation, Pyannote)
- Language detection (99+ languages via Whisper, CLD3, GlotLID)
- Punctuation restoration (FireRedPunc)
- Real-time streaming transcription
- Batch processing with watch-folder automation

TEXT-TO-SPEECH
- 20+ TTS engines: Kokoro, VibeVoice, Qwen3-TTS, Orpheus, Chatterbox,
  DOTS-TTS, CSM, and more
- Voice cloning from a single audio sample
- Emotion control tags for Chatterbox ([laugh], [whispering], [angry])
- Speed, temperature, and sampling controls

SEARCH & ORGANIZATION
- Semantic transcript search with embedding models
- Cross-encoder reranker for precision search
- Cross-modal audio+text search (BidirLM-Omni)
- Full transcript history with export (TXT, SRT, VTT, JSON)
- Meeting summarization via local or cloud LLMs
- Transcript cleanup and tidying

DOCUMENT PROCESSING
- Math formula OCR (pix2tex, HMER, BTTR, PosFormer)
- Document OCR (Granite Vision, DeepSeek-OCR2)
- Scan preprocessing (deskew, crop, whitening, denoising)

INTEGRATION
- OpenAI-compatible HTTP server (local network)
- Wyoming protocol server for Home Assistant
- Command-line interface (dart run)

PRIVACY
- Transcription, synthesis, speaker profiles and voice embeddings stay
  on your device
- No analytics, no tracking, no accounts, no ads
- Models are downloaded once from HuggingFace and cached locally
- Two optional features send data off-device, and only once you turn them
  on. Cloud transcription sends audio to a HuggingFace Space. Cloud
  cleanup and summarisation send transcript text to an endpoint you
  configure yourself, under that provider's privacy policy. Both are
  off by default; speaker profiles, voice embeddings and audio are never
  sent to a cloud language model
- Open source (GitHub: CrispStrobe/CrisperWeaver)

Available on macOS, Linux, Windows, Android, iOS, and Web.

## Keywords (100 chars — App Store)
transcription,speech-to-text,offline,whisper,tts,voice,audio,dictation,ASR,captions

## Category
- **Google Play:** Tools (or Productivity)
- **App Store:** Productivity (LSApplicationCategoryType already set)

## Content Rating
- **Violence:** None
- **Sexual content:** None
- **Language:** None
- **Controlled substance:** None
- **User-generated content:** No (all content is user's own audio)
- **In-app purchases:** None
- **Ads:** None
- **Account creation:** Not required

**Recommended rating:** Everyone / 4+ (iOS)

## App Privacy questionnaire (App Store Connect) / Data safety (Play)

Answer these from the PRIVACY section above, not from "it's an offline
app". There is no developer backend; optional cloud features and model
downloads still communicate with third parties. Off-device transmission is
distinct from Apple's retention-based definition of collection. Check the
actual provider practices when completing each store's form.

- **Data collected by the developer:** None. There is no backend, no
  account system and no analytics SDK.
- **AI data transmitted off-device in Full:** Cloud transcription transmits
  **audio** to a HuggingFace Space; cloud
  cleanup/summarisation transmits **transcript text** to a user-supplied
  endpoint. Neither is enabled by default, and neither routes through
  infrastructure this project operates.
- **Tracking:** None. `NSPrivacyTracking` is false and there are no
  tracking domains.
- **Third-party SDKs:** None that collect data. Model downloads are
  plain HTTPS GETs to HuggingFace without audio or transcripts. Download
  hosts receive connection metadata; native authenticated model requests
  also include an optional user-configured access token.

Lite disables the cloud-processing routes above. Its model downloads still
expose connection information and optional authentication. See the
[Lite handoff](docs/appstore-2026-10-03/README.md#lite-privacy-form-evidence)
and [Apple's collection definition](https://developer.apple.com/app-store/app-privacy-details/).
Revisit privacy answers whenever network behavior or provider retention changes.

## Screenshots Required

### Google Play (min 2, max 8 per device type)
- Phone: 1080x1920 or 1440x2560
- 7" tablet: 1200x1920
- 10" tablet: 1600x2560

### App Store (current App Store Connect requirements)
App Store Connect scales the largest set down for the smaller sizes, so you
only need one iPhone set and one iPad set:
- **iPhone 6.9"**: 1320x2868 portrait. Upload to the 6.9" slot (`APP_IPHONE_67`).
- **iPad 13"**: 2064x2752, or **12.9"** 2048x2732, portrait. Upload to the
  13"/12.9" iPad Pro slot (`APP_IPAD_PRO_3GEN_129`).

The older 6.7"/6.5"/5.5" iPhone sizes no longer need their own sets.

### Where the screenshots live and how to regenerate them
Captured screenshots are committed under `fastlane/screenshots/<locale>/`
(`en-US`, `de-DE`, ...) and named `<flavor>_<device>_<locale>_NN_<screen>.png`,
for example `full_iphone_en_02_history.png`.

They come from `integration_test/screenshots_test.dart`. The test seeds the app
(onboarding done, locale set, sample history) and renders every shot at the exact
store size through `tester.view`, so any booted simulator of the right family
works. The CI equivalent is `.github/workflows/screenshots.yml`. To capture
locally, boot a simulator and run:

```sh
flutter test integration_test/screenshots_test.dart -d <simulator-udid> \
  --dart-define=SHOT_DEVICE=iphone \
  --dart-define=SHOT_LOCALE=en \
  --dart-define=CW_FLAVOR=full --dart-define=SHOT_FLAVOR=full \
  --dart-define=CW_LITE_DOWNLOADS=true \
  --dart-define=SHOT_PREFIX=full_iphone_en \
  --dart-define=SHOT_HOST_DIR="$PWD/fastlane/screenshots/en-US"
```

- `SHOT_DEVICE`: `iphone` (1320x2868), `ipad` (2064x2752), `ipad129`
  (2048x2732) or `mac` (2880x1800, run with `-d macos`).
- `SHOT_LOCALE`: `en` or `de`.
- `SHOT_FLAVOR` / `CW_FLAVOR`: `full` or `lite`.
- `SHOT_PREFIX`: the file-name prefix.
- `SHOT_HOST_DIR`: the output folder. If the app cannot write there, the PNGs go
  to `<system temp>/cw-shots/` inside the app's sandbox instead.

Verify the sizes with `sips -g pixelWidth -g pixelHeight <file>` before uploading.

The 1.0.1 upload used shots `01` (transcript), `02` (history), `04` (synthesize),
`05` (models), `07` (translate) and `08` (settings) for iPhone (en) and 12.9" iPad
(en, de). Shots `03` (transcribe) and `06` (music) were not uploaded.

### Suggested screenshot content
1. Main transcription screen with audio waveform
2. Transcript output with word timestamps highlighted
3. Model management screen showing available models
4. Synthesize screen with TTS controls
5. History screen with search results
6. Settings screen showing engine options

## What's New (release notes for store update)
- Semantic search with cross-encoder reranking
- Chatterbox emotion tags ([laugh], [whispering], [angry])
- Math formula & document OCR
- Wyoming server for Home Assistant
- Streaming partial results during transcription
- 369 models in catalog from 120 HuggingFace repos

## Support URL
https://github.com/CrispStrobe/CrisperWeaver/issues

## Privacy Policy URL
https://github.com/CrispStrobe/CrisperWeaver/blob/main/PRIVACY.md

## Lite Mac App Store listing

Use this copy only for `com.crispstrobe.crisperweaver.lite`. Screenshots must
come from a Lite build and show its actual settings and available engines.

**App name:** CrisperWeaver Lite

**Subtitle:** Local Transcription & TTS

**Keywords:** transcription,dictation,voice,audio,offline,local,speech,notes,translation,search

**Promotional text:** Transcribe audio, generate speech, search transcripts,
and tidy meeting notes using models on your Mac. Local processing with no
cloud inference services.

**Description:**

CrisperWeaver Lite is an audio transcription and speech synthesis workspace
with on-device AI processing. Use local speech recognition, speech synthesis,
document recognition, transcript search, cleanup, translation and summaries.

- Transcribe recordings and microphone audio on your Mac
- Generate speech with locally installed voice models
- Search and organize transcripts with on-device embeddings
- Export transcripts as TXT, SRT, VTT and JSON
- Clean transcripts and summarize meetings using a local language model
- Recognize text in documents with locally installed models
- Integrate with a model server running on the same Mac

Cloud transcription, cloud speech synthesis, remote translation and external
language-model endpoints are unavailable in Lite. Local model servers must
be configured for local inference; their network access is managed separately.
No account, analytics or tracking. Model downloads retrieve weights for
on-device processing. Models can also be supplied from a local folder.

For an import-only build, replace the last two sentences with: “Models are
supplied from a local folder. In-app model downloads are disabled.”

**Review Notes draft — confirm against the submitted artifact:**

This is the Lite app with bundle ID com.crispstrobe.crisperweaver.lite. Remote
AI processing is disabled at build time. Cloud ASR, TTS and translation cannot
be selected or instantiated. HTTP language-model requests are restricted to
literal loopback addresses on the same Mac, without redirects or proxies.
Previously saved remote endpoints cannot bypass these restrictions. Local
model server settings require a server configured for on-device inference.
The built-in model runtimes perform inference on-device. This listing and its
screenshots contain no references to the providers identified in the prior
review. Please advise whether further restrictions on local synthesis or
local generative models are required for China mainland distribution.

## German App Store listing (de-DE)

Translation of the live en-US listing for the iOS app. App Store Connect does
not accept a new localization once a version is submitted, so this goes in
with the next version. The German iPad screenshots are in
`fastlane/screenshots/de-DE`; iPhone falls back to the en-US set.

**Name:** CrisperWeaver

**Subtitle (27/30):** Offline-Transkription & TTS

**Description:** Eine leistungsstarke, intuitive App für fortgeschrittene
Spracherkennung und Sprachsynthese.

**Keywords (95/100):** Transkription,Spracherkennung,offline,Diktat,Sprachausgabe,TTS,Whisper,Untertitel,Audio,Stimme

**What's New (1.0.1):** CrisperWeaver unterstützt jetzt Cohere Transcribe 2.0
und Transcribe 2.0 Nano. Lade eines der beiden Modelle unter „Modelle“
herunter und transkribiere offline in 14 Sprachen, mit automatischer
Spracherkennung und Wort-Zeitstempeln.

**Support, marketing and privacy URLs:** the same as en-US.
