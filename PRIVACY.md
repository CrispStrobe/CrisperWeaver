# Privacy Policy — CrisperWeaver

**Effective date:** 2026-07-10
**Last updated:** 2026-12-20

CrisperWeaver is an offline-first audio transcription and speech
synthesis app. This policy explains what data the app accesses, how
it is used, and your rights.

**CrisperWeaver Lite:** Remote AI processing is disabled in the Lite build.
The cloud features described below apply to the full app. Lite retains model
downloads for on-device processing and can connect to an optional model
server on the same device using a literal loopback address. It does not send
AI requests to external hosts or follow redirects from local model servers.
A separately managed local server controls its own network access; configure
it for local inference before use. The built-in model runtimes process data
within the app. Import-only Lite builds additionally disable model and audio
URL downloads.

---

## 1. Data We Collect

**We do not collect, transmit, or store any personal data on our
servers.** CrisperWeaver is designed to run entirely on your device,
and has no servers of its own to send anything to.

Two optional features do use the network once you switch them on:
cloud transcription (§3.2) and cloud cleanup/summarisation (§3.3).
Both are off by default, and both send data to an endpoint **you**
choose, not to us.

### 1.1 Audio Data

The app records audio through your device's microphone or processes
audio files you provide. All audio data stays on your device and is
never uploaded to any server unless you explicitly choose to use the
optional cloud transcription feature (HuggingFace Space), in which
case audio is sent to the third-party endpoint you configure.

The optional **Android dictation keyboard** records only after you tap
Record, for up to 30 seconds. It holds audio in memory and transcribes
on the device, even when cloud transcription is enabled in the app.
It does not read surrounding text, use the clipboard, or save recordings
or transcripts to History. It inserts the result into the original text
field. The receiving app then handles that text under its own privacy
policy. Cancelling discards the result, even if local processing is
already underway. You can disable the keyboard in Android settings.

### 1.2 Transcription Data

Transcripts, history entries, speaker profiles, and embeddings are
stored locally on your device in the app's documents directory.
Speaker profiles and voice embeddings are never transmitted
off-device under any setting. Transcript **text** likewise stays on
the device unless you turn on cloud cleanup or cloud summarisation,
which send it to an endpoint you configure — see §3.3.

In the browser builds, transcript history is stored locally in IndexedDB
for the site's origin. Browser storage clearing or eviction can remove it.

### 1.3 Model Files

When you download speech recognition, text-to-speech, or embedding
models, the app fetches model files (including GGUF and ONNX) from HuggingFace
(huggingface.co). These downloads are standard HTTPS requests. Audio,
text and transcripts are not sent as part of a model download. Downloaded
models are cached locally on your device. Download hosts receive normal
connection information, including your IP address. If you configure an
optional HuggingFace access token, native model discovery and downloads
send it as an authentication header. No access token is required for public
model downloads.

Browser speech runtimes are served with the app by its hosting provider;
model and tokenizer downloads use HuggingFace/CDN HTTPS requests. These
services receive ordinary connection/request information, including your
IP address. Local browser inference does not upload the audio or transcript
to those download hosts. The Lite experimental-model setting only expands
the local model list; it does not enable remote AI processing.

Browser download checkpoints are stored locally in IndexedDB. The Models
screen can delete model caches and incomplete downloads without deleting
transcript history. Local timing and allocation diagnostics retain only the
last 20 measurements, including model/provider, elapsed time and audio
duration; they contain no audio or transcript and are not uploaded. GPU
processing, when selected after its warning, remains on this device.

### 1.4 Crash Data and Analytics

CrisperWeaver does **not** include any analytics SDKs, crash
reporters, or tracking libraries. No usage data, device
identifiers, or telemetry is collected.

## 2. Permissions

The app requests the following permissions:

| Permission | Purpose | When |
|---|---|---|
| Microphone | Record audio for transcription | When you tap Record |
| Storage / Files | Save and load audio files, models, transcripts | When you import/export files or download models |
| Internet | Download models from HuggingFace; optional cloud transcription; optional cloud text processing | When you download a model, use cloud ASR, or use cloud cleanup/summarisation |
| Background Audio | Continue recording when the app is backgrounded | When recording with the screen locked |
| Local Network | Flutter debugging (development only) | Debug builds only |

The app does **not** use the camera. The camera permission
declaration in the iOS build is a placeholder inherited from
Flutter's default template and will be removed.

## 3. Third-Party Services

### 3.1 HuggingFace (huggingface.co)

Model downloads are fetched from HuggingFace's CDN. HuggingFace's
own privacy policy applies to their servers. Model requests do not include
your audio or transcripts. They include normal connection information and,
when configured, your optional access token for authenticated downloads.

### 3.2 Optional Cloud Transcription

If you enable cloud transcription (Settings > Engine > CrispASR
Cloud), audio is sent to a CrispASR HuggingFace Space for
processing. This is **opt-in** and **off by default**. The default
engine is fully on-device.

### 3.3 Optional Cloud Text Processing (BYOK)

Transcript cleanup and meeting summarisation can run either
on-device (local GGUF language model) or against a cloud endpoint
you configure yourself — Settings > Cleanup > Cloud LLM. The cloud
mode is **opt-in**, **off by default**, and inert until you supply
both an API URL and an API key.

When it is enabled, **the transcript text is sent to the endpoint
you configured** as an OpenAI-compatible
`/v1/chat/completions` request — cleanup sends it segment by
segment, summarisation sends the passage being summarised. That
endpoint is whatever you point it at (OpenAI, OpenRouter, Groq,
Anthropic via a proxy, or a llama-server on your own machine), and
**that provider's privacy policy governs what happens to the text**,
including whether it is retained or used for training. CrisperWeaver
has no relationship with it and cannot make commitments on its
behalf.

Two things to be aware of before enabling it:

- A transcript can contain personal data about people who are not
  you — other meeting participants, for instance — and sending it
  onward is a disclosure to a third party. Decide whether you have a
  lawful basis for that.
- Your API key is stored on this device and sent only to the
  endpoint you configured.

The local model path does the same work with no network traffic at
all, and is the default. Speaker profiles, voice embeddings, and
audio are never sent to a cloud LLM under either mode.

## 4. Data Storage and Retention

All data is stored locally on your device:

- **Audio recordings:** in the app's documents directory
- **Transcripts and history:** JSON files in the app's documents
  directory
- **Downloaded models:** in the app's models directory
- **Settings:** via platform-standard preferences (NSUserDefaults
  on iOS, SharedPreferences on Android)

The web builds use IndexedDB for transcript history, browser caches for
model files, and browser local storage for settings. These are scoped to
the site's origin; Full and Lite deployments have separate storage.

You can delete all data at any time by:
- Deleting individual transcripts from the History screen
- Deleting models from the Models screen
- Uninstalling the app (removes all app data)

## 5. Biometric Data (GDPR Art. 9 / EU AI Act)

CrisperWeaver's speaker identification feature processes **biometric
data** in the form of voice embeddings (TitaNet neural speaker
representations).

### 5.1 What We Process

When you enroll a speaker, the app extracts a fixed-length voice
embedding vector from the reference audio. This embedding is
biometric data under GDPR Art. 9 because it uniquely identifies a
natural person by their voice characteristics.

### 5.2 Legal Basis

Processing is based on **explicit consent** (GDPR Art. 9(2)(a)). The
app displays a consent dialog before enrolling a speaker, which
explains:

- Voice embeddings are biometric data under GDPR Art. 9
- Data is stored on-device only and never transmitted
- You can delete your data at any time (GDPR Art. 17 right to
  erasure)

A consent record (`.consent.json`) is saved alongside each speaker
profile, documenting: speaker name, consent timestamp, purpose,
lawful basis, and storage location.

**One thing that is deliberately not gated, and why** (added
2026-08-02; earlier revisions said the dialog appeared before "any
biometric processing", which was too broad). **Speaker diarisation** —
working out who spoke when, without naming anyone — computes the same
kind of voice vector for every speaker in a recording, whether or not
they are enrolled. Those vectors exist only in memory for the length of
the run: they are never written to disk, never compared against your
enrolled profiles, and never linked to a name. Under GDPR Art. 9 the
special-category rules apply to biometric data processed *for the
purpose of uniquely identifying* someone, and separating voices within
one file is not that. Enrolment is, which is why enrolment is where the
consent gate sits. See `docs/AI_ACT_RISK.md` §2.12 and `docs/DPIA.md`
§1.2 for the full assessment.

### 5.3 Storage and Security

- Voice embeddings (`.spk` files) are stored **exclusively on your
  device** in the app's documents directory.
- No biometric data is transmitted to any server, cloud service,
  or third party.
- No remote biometric identification is performed.
- No real-time biometric identification in publicly accessible
  spaces is performed (EU AI Act Art. 5 compliance).

### 5.4 Your Rights

- **Right to erasure (Art. 17):** Delete any speaker profile and its
  consent record from the Speaker Management screen. Both the
  embedding file and the consent record are permanently deleted.
- **Right to data portability (Art. 20):** Export all stored data for
  any speaker via the export function.
- **Right to withdraw consent:** Delete the speaker profile at any
  time. Processing ceases immediately.

### 5.5 Voice Cloning

Voice cloning (TTS with a reference voice) generates synthetic audio
that replicates a voice's characteristics. Under EU AI Act Art. 50(4),
synthetic audio that resembles a specific person's voice must be
disclosed as AI-generated. CrisperWeaver:

- Applies and checks audio watermarking, with native C2PA signing when available
  and successful; the fallback is an explicitly unsigned application receipt
- Prepends an audible beep disclaimer to voice-cloned output
- Requires explicit attestation that the user has rights to clone
  the voice before proceeding
- Logs all voice-cloning consent attestations for audit

## 6. Children's Privacy

CrisperWeaver is not directed at children under 13. We do not
knowingly collect data from children.

## 7. Your Rights

Since all data stays on your device, you have full control:

- **Access:** All your data is visible in the app (History, Models)
- **Deletion:** Delete any transcript, model, or recording at any
  time
- **Portability:** Export transcripts as TXT, SRT, VTT, or JSON
- **No account required:** The app does not require registration or
  login

## 8. Changes to This Policy

We may update this policy when new features are added. The
"Last updated" date at the top reflects the most recent revision.

## 9. Contact

For questions about this privacy policy:

- GitHub Issues:
  [CrispStrobe/CrisperWeaver](https://github.com/CrispStrobe/CrisperWeaver/issues)
- Email: See the repository's profile page

---

**Summary:** CrisperWeaver processes everything locally on your
device by default. No data is collected, no analytics are used, no
accounts are required. Network traffic happens only for model
downloads from HuggingFace (your choice) and for the two opt-in,
off-by-default cloud features — cloud transcription (§3.2) and cloud
cleanup/summarisation (§3.3), which send audio or transcript text to
a provider you configure. Speaker profiles and voice embeddings
never leave your device.
