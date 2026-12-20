import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('zh')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'CrisperWeaver'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Audio transcription with speaker diarization'**
  String get appTagline;

  /// No description provided for @menuHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get menuHistory;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @menuModels.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get menuModels;

  /// No description provided for @menuSynthesize.
  ///
  /// In en, this message translates to:
  /// **'Synthesize speech'**
  String get menuSynthesize;

  /// No description provided for @menuTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate text'**
  String get menuTranslate;

  /// No description provided for @menuLogs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get menuLogs;

  /// No description provided for @menuAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get menuAbout;

  /// No description provided for @menuOpenMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get menuOpenMore;

  /// No description provided for @tabInput.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get tabInput;

  /// No description provided for @tabRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get tabRun;

  /// No description provided for @tabOutput.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get tabOutput;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Transcribe'**
  String get navHome;

  /// No description provided for @engineReady.
  ///
  /// In en, this message translates to:
  /// **'Engine ready'**
  String get engineReady;

  /// No description provided for @engineStarting.
  ///
  /// In en, this message translates to:
  /// **'Engine starting…'**
  String get engineStarting;

  /// No description provided for @audioInput.
  ///
  /// In en, this message translates to:
  /// **'Audio input'**
  String get audioInput;

  /// No description provided for @noFileSelected.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get noFileSelected;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get browse;

  /// No description provided for @urlInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Or enter audio URL'**
  String get urlInputLabel;

  /// No description provided for @urlInputHint.
  ///
  /// In en, this message translates to:
  /// **'https://example.com/audio.mp3'**
  String get urlInputHint;

  /// No description provided for @advancedOptions.
  ///
  /// In en, this message translates to:
  /// **'Advanced options'**
  String get advancedOptions;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect'**
  String get languageAuto;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @transcribe.
  ///
  /// In en, this message translates to:
  /// **'Transcribe'**
  String get transcribe;

  /// No description provided for @transcribing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing…'**
  String get transcribing;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @transcriptionOutput.
  ///
  /// In en, this message translates to:
  /// **'Transcription output'**
  String get transcriptionOutput;

  /// No description provided for @noTranscriptionYet.
  ///
  /// In en, this message translates to:
  /// **'No transcription yet'**
  String get noTranscriptionYet;

  /// No description provided for @noTranscriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Select an audio file and start transcription'**
  String get noTranscriptionHint;

  /// No description provided for @searchTranscription.
  ///
  /// In en, this message translates to:
  /// **'Search transcription…'**
  String get searchTranscription;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @noResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get noResultsHint;

  /// No description provided for @tabSegments.
  ///
  /// In en, this message translates to:
  /// **'Segments'**
  String get tabSegments;

  /// No description provided for @tabFullText.
  ///
  /// In en, this message translates to:
  /// **'Full Text'**
  String get tabFullText;

  /// No description provided for @sharePlain.
  ///
  /// In en, this message translates to:
  /// **'Share plain text'**
  String get sharePlain;

  /// No description provided for @copyClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get copyClipboard;

  /// No description provided for @saveAsTxt.
  ///
  /// In en, this message translates to:
  /// **'Save as .txt'**
  String get saveAsTxt;

  /// No description provided for @saveAsSrt.
  ///
  /// In en, this message translates to:
  /// **'Save as .srt'**
  String get saveAsSrt;

  /// No description provided for @saveAsVtt.
  ///
  /// In en, this message translates to:
  /// **'Save as .vtt'**
  String get saveAsVtt;

  /// No description provided for @saveAsJson.
  ///
  /// In en, this message translates to:
  /// **'Save as .json'**
  String get saveAsJson;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @perfRtf.
  ///
  /// In en, this message translates to:
  /// **'RTF'**
  String get perfRtf;

  /// No description provided for @perfAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get perfAudio;

  /// No description provided for @perfWall.
  ///
  /// In en, this message translates to:
  /// **'Wall'**
  String get perfWall;

  /// No description provided for @perfWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get perfWords;

  /// No description provided for @perfWps.
  ///
  /// In en, this message translates to:
  /// **'WPS'**
  String get perfWps;

  /// No description provided for @perfEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get perfEngine;

  /// No description provided for @perfModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get perfModel;

  /// No description provided for @perfFasterThanRealtime.
  ///
  /// In en, this message translates to:
  /// **'faster than real-time'**
  String get perfFasterThanRealtime;

  /// No description provided for @perfSlowerThanRealtime.
  ///
  /// In en, this message translates to:
  /// **'slower than real-time'**
  String get perfSlowerThanRealtime;

  /// No description provided for @diarizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaker diarization'**
  String get diarizationTitle;

  /// No description provided for @diarizationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Identify different speakers in audio recordings'**
  String get diarizationSubtitle;

  /// No description provided for @diarizationEnableTooltip.
  ///
  /// In en, this message translates to:
  /// **'Labels every part of the transcript with who spoke it (Speaker 1, Speaker 2, …). Turn it on for interviews and meetings; it adds processing time.'**
  String get diarizationEnableTooltip;

  /// No description provided for @diarizationModel.
  ///
  /// In en, this message translates to:
  /// **'Diarization model'**
  String get diarizationModel;

  /// No description provided for @diarizationModelHelper.
  ///
  /// In en, this message translates to:
  /// **'Which diarizer runs over the audio. Speech-turn detection needs no extra model; Pyannote and FoxNose need their GGUF; the stereo methods need two-channel audio.'**
  String get diarizationModelHelper;

  /// No description provided for @minSpeakers.
  ///
  /// In en, this message translates to:
  /// **'Min. speakers'**
  String get minSpeakers;

  /// No description provided for @minSpeakersHelper.
  ///
  /// In en, this message translates to:
  /// **'Lower bound for the number of speakers. Auto lets the diarizer estimate the count.'**
  String get minSpeakersHelper;

  /// No description provided for @maxSpeakers.
  ///
  /// In en, this message translates to:
  /// **'Max. speakers'**
  String get maxSpeakers;

  /// No description provided for @maxSpeakersHelper.
  ///
  /// In en, this message translates to:
  /// **'Upper bound for the number of speakers. Auto lets the diarizer estimate the count.'**
  String get maxSpeakersHelper;

  /// No description provided for @diarizationSpeakerBoundsNote.
  ///
  /// In en, this message translates to:
  /// **'Only FoxNose is handed these bounds directly. With the other methods the upper bound still caps the speaker re-clustering pass (needs a speaker embedder) and the lower bound may be ignored.'**
  String get diarizationSpeakerBoundsNote;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsAppLanguage;

  /// No description provided for @settingsInterfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get settingsInterfaceLanguage;

  /// No description provided for @settingsSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsSystemDefault;

  /// No description provided for @settingsEngineSection.
  ///
  /// In en, this message translates to:
  /// **'Transcription engine'**
  String get settingsEngineSection;

  /// No description provided for @settingsEnginePreferred.
  ///
  /// In en, this message translates to:
  /// **'Preferred engine'**
  String get settingsEnginePreferred;

  /// No description provided for @settingsSelectEngine.
  ///
  /// In en, this message translates to:
  /// **'Select engine'**
  String get settingsSelectEngine;

  /// No description provided for @settingsEngineSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched to {engine}'**
  String settingsEngineSwitched(String engine);

  /// No description provided for @settingsEngineSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'Engine switch failed'**
  String get settingsEngineSwitchFailed;

  /// No description provided for @settingsAudioQualityCurrent.
  ///
  /// In en, this message translates to:
  /// **'Recording quality: {percent}%'**
  String settingsAudioQualityCurrent(int percent);

  /// No description provided for @settingsCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared successfully'**
  String get settingsCacheCleared;

  /// No description provided for @settingsHfToken.
  ///
  /// In en, this message translates to:
  /// **'HuggingFace API token'**
  String get settingsHfToken;

  /// No description provided for @settingsHfTokenNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set (required for gated models)'**
  String get settingsHfTokenNotSet;

  /// No description provided for @settingsModelsDir.
  ///
  /// In en, this message translates to:
  /// **'Models directory'**
  String get settingsModelsDir;

  /// No description provided for @settingsModelsDirDefault.
  ///
  /// In en, this message translates to:
  /// **'Default (in app data directory)'**
  String get settingsModelsDirDefault;

  /// No description provided for @settingsModelsDirPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick models directory'**
  String get settingsModelsDirPickTitle;

  /// No description provided for @settingsModelsDirCurrentDefault.
  ///
  /// In en, this message translates to:
  /// **'Currently using the default application data directory. Pick a custom directory to share GGUFs with other tools (e.g. an external drive).'**
  String get settingsModelsDirCurrentDefault;

  /// No description provided for @settingsModelsDirCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current: {path}'**
  String settingsModelsDirCurrent(String path);

  /// No description provided for @settingsModelsDirPick.
  ///
  /// In en, this message translates to:
  /// **'Pick…'**
  String get settingsModelsDirPick;

  /// No description provided for @settingsModelsDirReset.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get settingsModelsDirReset;

  /// No description provided for @settingsModelsDirSet.
  ///
  /// In en, this message translates to:
  /// **'Models directory set to {path}'**
  String settingsModelsDirSet(String path);

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @languageDe.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get languageDe;

  /// No description provided for @languageEs.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageEs;

  /// No description provided for @languageFr.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageFr;

  /// No description provided for @languageIt.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get languageIt;

  /// No description provided for @languagePt.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get languagePt;

  /// No description provided for @languageZh.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get languageZh;

  /// No description provided for @languageJa.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get languageJa;

  /// No description provided for @languageKo.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get languageKo;

  /// No description provided for @languageRu.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageRu;

  /// No description provided for @modelSize.
  ///
  /// In en, this message translates to:
  /// **'Size: {size}'**
  String modelSize(String size);

  /// No description provided for @modelDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String modelDeleteConfirm(String name);

  /// No description provided for @historyCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get historyCopy;

  /// No description provided for @historyExportSrt.
  ///
  /// In en, this message translates to:
  /// **'Export SRT'**
  String get historyExportSrt;

  /// No description provided for @historyExportTxt.
  ///
  /// In en, this message translates to:
  /// **'Export TXT'**
  String get historyExportTxt;

  /// No description provided for @historyExportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get historyExportJson;

  /// No description provided for @historyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get historyDelete;

  /// No description provided for @historyFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load history: {error}'**
  String historyFailedToLoad(String error);

  /// No description provided for @historySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {path}'**
  String historySaved(String path);

  /// No description provided for @historyExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String historyExportFailed(String error);

  /// No description provided for @recorderDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete recording'**
  String get recorderDeleteTitle;

  /// No description provided for @recorderDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this recording?'**
  String get recorderDeleteBody;

  /// No description provided for @recorderQueuedForTranscription.
  ///
  /// In en, this message translates to:
  /// **'Recording queued for transcription.'**
  String get recorderQueuedForTranscription;

  /// No description provided for @recorderStream.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get recorderStream;

  /// No description provided for @recorderStreamTooltip.
  ///
  /// In en, this message translates to:
  /// **'Live mic transcribe (Whisper sliding window). Partial text appears as you speak.'**
  String get recorderStreamTooltip;

  /// No description provided for @recorderSystemAudioTooltip.
  ///
  /// In en, this message translates to:
  /// **'Capture system audio (Zoom call, browser tab, podcast app) and transcribe live. macOS 13+ only; first use prompts for Screen Recording permission.'**
  String get recorderSystemAudioTooltip;

  /// No description provided for @recorderSystemAudioPermission.
  ///
  /// In en, this message translates to:
  /// **'Screen Recording permission denied. Open System Settings → Privacy & Security → Screen Recording and tick CrisperWeaver, then try again.'**
  String get recorderSystemAudioPermission;

  /// No description provided for @recorderSystemAudioUnsupported.
  ///
  /// In en, this message translates to:
  /// **'System audio capture is not yet supported on this platform. Tracked in PLAN.md §5.1.1.'**
  String get recorderSystemAudioUnsupported;

  /// No description provided for @outputShowTimestamps.
  ///
  /// In en, this message translates to:
  /// **'Show timestamps'**
  String get outputShowTimestamps;

  /// No description provided for @outputShowSpeakers.
  ///
  /// In en, this message translates to:
  /// **'Show speakers'**
  String get outputShowSpeakers;

  /// No description provided for @outputShowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Show confidence'**
  String get outputShowConfidence;

  /// No description provided for @outputCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get outputCopyAll;

  /// No description provided for @outputPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get outputPlay;

  /// No description provided for @outputCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get outputCopy;

  /// No description provided for @outputEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get outputEdit;

  /// No description provided for @outputPlaySegment.
  ///
  /// In en, this message translates to:
  /// **'Play segment'**
  String get outputPlaySegment;

  /// No description provided for @outputCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get outputCopyText;

  /// No description provided for @outputEditSegment.
  ///
  /// In en, this message translates to:
  /// **'Edit segment'**
  String get outputEditSegment;

  /// No description provided for @outputEditNotImplemented.
  ///
  /// In en, this message translates to:
  /// **'Segment editing not yet implemented'**
  String get outputEditNotImplemented;

  /// No description provided for @outputEditAltSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Alternative candidates'**
  String get outputEditAltSuggestions;

  /// No description provided for @outputEditAltSuggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a word to swap it for a runner-up Whisper picked at that step. Uses the alternative-candidate slider in Advanced Options.'**
  String get outputEditAltSuggestionsHint;

  /// No description provided for @outputEditAltPickTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pick an alternative candidate for this word'**
  String get outputEditAltPickTooltip;

  /// No description provided for @outputRenameSpeakerTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename speaker'**
  String get outputRenameSpeakerTitle;

  /// No description provided for @outputRenameSpeakerOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original label: {original}'**
  String outputRenameSpeakerOriginal(String original);

  /// No description provided for @outputRenameSpeakerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to original'**
  String get outputRenameSpeakerReset;

  /// No description provided for @outputSegmentCopied.
  ///
  /// In en, this message translates to:
  /// **'Segment copied to clipboard'**
  String get outputSegmentCopied;

  /// No description provided for @outputAllCopied.
  ///
  /// In en, this message translates to:
  /// **'All transcription copied to clipboard'**
  String get outputAllCopied;

  /// No description provided for @outputPlayingSegment.
  ///
  /// In en, this message translates to:
  /// **'Playing segment: {time}'**
  String outputPlayingSegment(String time);

  /// No description provided for @settingsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get settingsLoading;

  /// No description provided for @transcribeLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get transcribeLanguageLabel;

  /// Transcribe button label during the model-load phase. `model` is the model's display name optionally followed by ' (size)' e.g. 'Whisper Base (140 MB)'.
  ///
  /// In en, this message translates to:
  /// **'Loading {model}…'**
  String transcribeLoadingButton(String model);

  /// No description provided for @transcribeLoadingFallback.
  ///
  /// In en, this message translates to:
  /// **'Loading model…'**
  String get transcribeLoadingFallback;

  /// Inline status row under the output panel during the model-load phase.
  ///
  /// In en, this message translates to:
  /// **'Loading model: {model} — first transcribe on this model takes ~5–15 s while the worker pool spawns and the weights map into memory.'**
  String transcribeLoadingDetail(String model);

  /// No description provided for @transcribeStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting download: {model}'**
  String transcribeStarting(String model);

  /// No description provided for @transcribeUnsupportedFile.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file type: {name}'**
  String transcribeUnsupportedFile(String name);

  /// No description provided for @transcribeLoadedFile.
  ///
  /// In en, this message translates to:
  /// **'Loaded {name}'**
  String transcribeLoadedFile(String name);

  /// No description provided for @aboutEmail.
  ///
  /// In en, this message translates to:
  /// **'Email: {email}'**
  String aboutEmail(String email);

  /// No description provided for @aboutPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone: {phone}'**
  String aboutPhone(String phone);

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'On-device speech recognition via ggml / CrispASR'**
  String get aboutTagline;

  /// No description provided for @settingsTranscription.
  ///
  /// In en, this message translates to:
  /// **'Transcription'**
  String get settingsTranscription;

  /// No description provided for @settingsDefaultModel.
  ///
  /// In en, this message translates to:
  /// **'Default model'**
  String get settingsDefaultModel;

  /// No description provided for @settingsDefaultLanguage.
  ///
  /// In en, this message translates to:
  /// **'Default language'**
  String get settingsDefaultLanguage;

  /// No description provided for @settingsDictationKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Dictation keyboard'**
  String get settingsDictationKeyboard;

  /// No description provided for @settingsDictationKeyboardHint.
  ///
  /// In en, this message translates to:
  /// **'Enable CrisperWeaver in Android keyboard settings. Offline dictation uses your default language and downloaded default speech model (single file).'**
  String get settingsDictationKeyboardHint;

  /// No description provided for @settingsKeyboardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Open Android settings and search for keyboards to enable CrisperWeaver.'**
  String get settingsKeyboardUnavailable;

  /// No description provided for @settingsAutoDetectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect language'**
  String get settingsAutoDetectLanguage;

  /// No description provided for @settingsAutoDetectLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically detect audio language'**
  String get settingsAutoDetectLanguageSubtitle;

  /// No description provided for @settingsWordTimestamps.
  ///
  /// In en, this message translates to:
  /// **'Word timestamps'**
  String get settingsWordTimestamps;

  /// No description provided for @settingsWordTimestampsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate timestamps for individual words'**
  String get settingsWordTimestampsSubtitle;

  /// No description provided for @settingsAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get settingsAudio;

  /// No description provided for @settingsAudioQuality.
  ///
  /// In en, this message translates to:
  /// **'Audio quality'**
  String get settingsAudioQuality;

  /// No description provided for @settingsKeepAudioFiles.
  ///
  /// In en, this message translates to:
  /// **'Keep audio files'**
  String get settingsKeepAudioFiles;

  /// No description provided for @settingsKeepAudioFilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep downloaded / recorded audio files after transcription'**
  String get settingsKeepAudioFilesSubtitle;

  /// No description provided for @settingsDiarization.
  ///
  /// In en, this message translates to:
  /// **'Speaker diarization'**
  String get settingsDiarization;

  /// No description provided for @settingsEnableDiarizationByDefault.
  ///
  /// In en, this message translates to:
  /// **'Enable by default'**
  String get settingsEnableDiarizationByDefault;

  /// No description provided for @settingsEnableDiarizationByDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically enable diarization for new transcriptions'**
  String get settingsEnableDiarizationByDefaultSubtitle;

  /// No description provided for @settingsStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get settingsStorage;

  /// No description provided for @settingsAppDataDirectory.
  ///
  /// In en, this message translates to:
  /// **'Application data directory'**
  String get settingsAppDataDirectory;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get settingsClearCache;

  /// No description provided for @settingsClearCacheSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clear temporary files and cache'**
  String get settingsClearCacheSubtitle;

  /// No description provided for @settingsManageModels.
  ///
  /// In en, this message translates to:
  /// **'Manage models'**
  String get settingsManageModels;

  /// No description provided for @settingsManageModelsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download, update, or delete transcription models'**
  String get settingsManageModelsSubtitle;

  /// No description provided for @settingsStorageBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Storage breakdown'**
  String get settingsStorageBreakdown;

  /// No description provided for @settingsStorageBreakdownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See per-backend disk usage and free up space'**
  String get settingsStorageBreakdownSubtitle;

  /// No description provided for @storageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage breakdown'**
  String get storageTitle;

  /// No description provided for @storageRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get storageRefresh;

  /// No description provided for @storageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No model files on disk yet.'**
  String get storageEmpty;

  /// No description provided for @storageTotalUsed.
  ///
  /// In en, this message translates to:
  /// **'Total on disk'**
  String get storageTotalUsed;

  /// No description provided for @storageBackendCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 backend} other{{count} backends}}'**
  String storageBackendCount(int count);

  /// No description provided for @storageFilesCount.
  ///
  /// In en, this message translates to:
  /// **'{size} • {count, plural, one{1 file} other{{count} files}}'**
  String storageFilesCount(String size, int count);

  /// No description provided for @storageDeleteAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete all models for this backend'**
  String get storageDeleteAllTooltip;

  /// No description provided for @storageDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all {backend} models?'**
  String storageDeleteTitle(String backend);

  /// No description provided for @storageDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This will free {size} across {count, plural, one{1 file} other{{count} files}} and cannot be undone.'**
  String storageDeleteMessage(String size, int count);

  /// No description provided for @storageDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get storageDeleteConfirm;

  /// No description provided for @storageDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Freed {size}'**
  String storageDeletedSnack(String size);

  /// No description provided for @settingsDebugging.
  ///
  /// In en, this message translates to:
  /// **'Debugging & development'**
  String get settingsDebugging;

  /// No description provided for @settingsLogLevel.
  ///
  /// In en, this message translates to:
  /// **'Log level'**
  String get settingsLogLevel;

  /// No description provided for @settingsLogLevelCurrent.
  ///
  /// In en, this message translates to:
  /// **'Currently {level}'**
  String settingsLogLevelCurrent(String level);

  /// No description provided for @settingsMirrorLogs.
  ///
  /// In en, this message translates to:
  /// **'Mirror logs to file'**
  String get settingsMirrorLogs;

  /// No description provided for @settingsMirrorLogsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Writes to logs/session.log in the application data directory'**
  String get settingsMirrorLogsSubtitle;

  /// No description provided for @settingsSkipChecksum.
  ///
  /// In en, this message translates to:
  /// **'Skip checksum verification'**
  String get settingsSkipChecksum;

  /// No description provided for @settingsSkipChecksumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept downloaded models even if SHA-1 does not match'**
  String get settingsSkipChecksumSubtitle;

  /// No description provided for @settingsSkipMemoryPreflight.
  ///
  /// In en, this message translates to:
  /// **'Skip memory pre-flight'**
  String get settingsSkipMemoryPreflight;

  /// No description provided for @settingsSkipMemoryPreflightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start long transcriptions even when the estimated memory exceeds this machine. Can freeze the system.'**
  String get settingsSkipMemoryPreflightSubtitle;

  /// No description provided for @advancedSensitivityPreset.
  ///
  /// In en, this message translates to:
  /// **'Sensitivity preset'**
  String get advancedSensitivityPreset;

  /// No description provided for @advancedSensitivityPresetHelper.
  ///
  /// In en, this message translates to:
  /// **'Moves the four thresholds below as a set. Manual keeps the individual sliders.'**
  String get advancedSensitivityPresetHelper;

  /// No description provided for @advancedSensitivityManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get advancedSensitivityManual;

  /// No description provided for @advancedSensitivityConservative.
  ///
  /// In en, this message translates to:
  /// **'Conservative'**
  String get advancedSensitivityConservative;

  /// No description provided for @advancedSensitivityBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get advancedSensitivityBalanced;

  /// No description provided for @advancedSensitivityAggressive.
  ///
  /// In en, this message translates to:
  /// **'Aggressive'**
  String get advancedSensitivityAggressive;

  /// No description provided for @settingsGroupBatchByBackend.
  ///
  /// In en, this message translates to:
  /// **'Group batch by backend'**
  String get settingsGroupBatchByBackend;

  /// No description provided for @settingsGroupBatchByBackendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reorder queued files so consecutive jobs reuse the same model session'**
  String get settingsGroupBatchByBackendSubtitle;

  /// No description provided for @settingsMaxConcurrent.
  ///
  /// In en, this message translates to:
  /// **'Concurrent transcriptions'**
  String get settingsMaxConcurrent;

  /// No description provided for @settingsMaxConcurrentCurrent.
  ///
  /// In en, this message translates to:
  /// **'Concurrent transcriptions: {n}'**
  String settingsMaxConcurrentCurrent(int n);

  /// No description provided for @settingsMaxConcurrentSessions.
  ///
  /// In en, this message translates to:
  /// **'Parallel sessions'**
  String get settingsMaxConcurrentSessions;

  /// No description provided for @settingsMaxConcurrentSessionsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Parallel sessions: {n}'**
  String settingsMaxConcurrentSessionsCurrent(int n);

  /// No description provided for @settingsMaxConcurrentSessionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'1 = single session (default). 2+ spins up N worker isolates each holding its own model copy in RAM. Cost is N × model size; pre-flight clamps down if it wouldn\'t fit on this device.'**
  String get settingsMaxConcurrentSessionsSubtitle;

  /// No description provided for @settingsMemoryProjection.
  ///
  /// In en, this message translates to:
  /// **'Projected RAM: {projected} of {total} (per-worker: {per})'**
  String settingsMemoryProjection(String projected, String total, String per);

  /// No description provided for @settingsMemoryProjectionClamped.
  ///
  /// In en, this message translates to:
  /// **'Clamped to {affordable} of {requested} workers — model is too big for available RAM'**
  String settingsMemoryProjectionClamped(int affordable, int requested);

  /// No description provided for @batchResumedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Recovered 1 interrupted transcription} other{Recovered {n} interrupted transcriptions}} — hit Start to resume'**
  String batchResumedSnackbar(int n);

  /// No description provided for @settingsMaxConcurrentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'1 = serial (current behaviour). 2+ pre-decodes the next file\'s audio in a worker isolate while the current file is being transcribed — extra parallelism without extra model copies in RAM.'**
  String get settingsMaxConcurrentSubtitle;

  /// No description provided for @settingsOpenLogViewer.
  ///
  /// In en, this message translates to:
  /// **'Open log viewer'**
  String get settingsOpenLogViewer;

  /// No description provided for @settingsSpeakers.
  ///
  /// In en, this message translates to:
  /// **'Speakers'**
  String get settingsSpeakers;

  /// No description provided for @settingsSpeakersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enrol voices for automatic speaker labels in diarisation.'**
  String get settingsSpeakersSubtitle;

  /// No description provided for @speakersTitle.
  ///
  /// In en, this message translates to:
  /// **'Speakers'**
  String get speakersTitle;

  /// No description provided for @speakersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No speakers enrolled yet. Tap + to add one.'**
  String get speakersEmpty;

  /// No description provided for @speakersPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Voice profiles are stored on-device only. Nothing is uploaded.'**
  String get speakersPrivacyNote;

  /// No description provided for @speakersDownloadModelHint.
  ///
  /// In en, this message translates to:
  /// **'Download the TitaNet model from Model Management before enrolling.'**
  String get speakersDownloadModelHint;

  /// No description provided for @speakersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add speaker'**
  String get speakersAdd;

  /// No description provided for @speakersDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete enrolled speaker?'**
  String get speakersDeleteTitle;

  /// No description provided for @speakersDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s voice profile will be removed from this device.'**
  String speakersDeleteBody(String name);

  /// No description provided for @speakersDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete profile.'**
  String get speakersDeleteFailed;

  /// No description provided for @speakersEnrolTitle.
  ///
  /// In en, this message translates to:
  /// **'Enrol speaker'**
  String get speakersEnrolTitle;

  /// No description provided for @speakersSourceRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get speakersSourceRecord;

  /// No description provided for @speakersSourceFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get speakersSourceFile;

  /// No description provided for @speakersName.
  ///
  /// In en, this message translates to:
  /// **'Speaker name'**
  String get speakersName;

  /// No description provided for @speakersNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get speakersNameRequired;

  /// No description provided for @speakersNameTaken.
  ///
  /// In en, this message translates to:
  /// **'A speaker with this name is already enrolled.'**
  String get speakersNameTaken;

  /// No description provided for @speakersNoSample.
  ///
  /// In en, this message translates to:
  /// **'Record or pick an audio sample first.'**
  String get speakersNoSample;

  /// No description provided for @speakersEnrolButton.
  ///
  /// In en, this message translates to:
  /// **'Enrol'**
  String get speakersEnrolButton;

  /// No description provided for @speakersEnrolFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not enrol — try a clearer sample.'**
  String get speakersEnrolFailed;

  /// No description provided for @speakersRecord.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get speakersRecord;

  /// No description provided for @speakersRecordStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get speakersRecordStop;

  /// No description provided for @speakersRecordHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to record a {seconds} s sample of this person speaking.'**
  String speakersRecordHint(int seconds);

  /// No description provided for @speakersRecordingCountdown.
  ///
  /// In en, this message translates to:
  /// **'Recording… {seconds} s left'**
  String speakersRecordingCountdown(int seconds);

  /// No description provided for @speakersRecordingDone.
  ///
  /// In en, this message translates to:
  /// **'Captured {seconds} s of audio.'**
  String speakersRecordingDone(int seconds);

  /// No description provided for @speakersRecordNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission was denied.'**
  String get speakersRecordNoPermission;

  /// No description provided for @speakersPickHint.
  ///
  /// In en, this message translates to:
  /// **'Pick any audio file with a clear sample of this person speaking.'**
  String get speakersPickHint;

  /// No description provided for @speakersPickButton.
  ///
  /// In en, this message translates to:
  /// **'Choose audio file'**
  String get speakersPickButton;

  /// No description provided for @settingsSystemInfo.
  ///
  /// In en, this message translates to:
  /// **'System information'**
  String get settingsSystemInfo;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsAboutCrisperWeaver.
  ///
  /// In en, this message translates to:
  /// **'About CrisperWeaver'**
  String get settingsAboutCrisperWeaver;

  /// No description provided for @settingsBuildInfoCopied.
  ///
  /// In en, this message translates to:
  /// **'Build info copied to clipboard'**
  String get settingsBuildInfoCopied;

  /// No description provided for @settingsAboutCrisperWeaverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Author, contact, disclaimer, licenses'**
  String get settingsAboutCrisperWeaverSubtitle;

  /// No description provided for @settingsHfTokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face API Token'**
  String get settingsHfTokenTitle;

  /// No description provided for @settingsHfTokenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Required for gated or private repositories.'**
  String get settingsHfTokenSubtitle;

  /// No description provided for @settingsHfTokenSave.
  ///
  /// In en, this message translates to:
  /// **'SAVE'**
  String get settingsHfTokenSave;

  /// No description provided for @settingsHfTokenCancel.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get settingsHfTokenCancel;

  /// No description provided for @transcriptionNoModelsFound.
  ///
  /// In en, this message translates to:
  /// **'No models found'**
  String get transcriptionNoModelsFound;

  /// No description provided for @transcriptionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get transcriptionRetry;

  /// No description provided for @transcriptionLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Load failed: {error}'**
  String transcriptionLoadFailed(String error);

  /// No description provided for @transcriptionSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved {path}'**
  String transcriptionSavedTo(String path);

  /// No description provided for @transcriptionSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String transcriptionSaveFailed(String error);

  /// No description provided for @transcriptionCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get transcriptionCopiedToClipboard;

  /// No description provided for @transcriptionShareSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Share or save'**
  String get transcriptionShareSheetTitle;

  /// No description provided for @transcriptionSharePlainText.
  ///
  /// In en, this message translates to:
  /// **'Share plain text'**
  String get transcriptionSharePlainText;

  /// No description provided for @transcriptionCopyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get transcriptionCopyToClipboard;

  /// No description provided for @transcriptionSaveAsTxt.
  ///
  /// In en, this message translates to:
  /// **'Save as TXT'**
  String get transcriptionSaveAsTxt;

  /// No description provided for @transcriptionSaveAsSrt.
  ///
  /// In en, this message translates to:
  /// **'Save as SRT'**
  String get transcriptionSaveAsSrt;

  /// No description provided for @transcriptionSaveAsVtt.
  ///
  /// In en, this message translates to:
  /// **'Save as VTT'**
  String get transcriptionSaveAsVtt;

  /// No description provided for @transcriptionSaveAsJson.
  ///
  /// In en, this message translates to:
  /// **'Save as JSON'**
  String get transcriptionSaveAsJson;

  /// No description provided for @transcriptionDownloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download Model'**
  String get transcriptionDownloadModel;

  /// No description provided for @transcriptionDownload.
  ///
  /// In en, this message translates to:
  /// **'DOWNLOAD'**
  String get transcriptionDownload;

  /// No description provided for @advancedBestOfSingle.
  ///
  /// In en, this message translates to:
  /// **'Best-of-N: single decode (1)'**
  String get advancedBestOfSingle;

  /// No description provided for @advancedBestOfCurrent.
  ///
  /// In en, this message translates to:
  /// **'Best-of-N: {n} decodes'**
  String advancedBestOfCurrent(int n);

  /// No description provided for @advancedBestOfHelper.
  ///
  /// In en, this message translates to:
  /// **'1 = single decode (default). >1 runs N independent decodes and picks the highest-scoring result. Whisper consumes this internally; other backends loop externally and pick the highest-mean-confidence transcript. Cost is N× per-call decode time.'**
  String get advancedBestOfHelper;

  /// No description provided for @advancedTemperatureGreedy.
  ///
  /// In en, this message translates to:
  /// **'Decoder temperature: greedy (0.00)'**
  String get advancedTemperatureGreedy;

  /// No description provided for @advancedTemperatureCurrent.
  ///
  /// In en, this message translates to:
  /// **'Decoder temperature: {value}'**
  String advancedTemperatureCurrent(String value);

  /// No description provided for @advancedTemperatureHelper.
  ///
  /// In en, this message translates to:
  /// **'0.00 = greedy / reproducible. > 0 = stochastic sampling — useful when greedy decoding hallucinates a repetition. Whisper has its own internal fallback ladder; this affects sampling backends (canary, cohere, parakeet, moonshine).'**
  String get advancedTemperatureHelper;

  /// No description provided for @downloadModelPrompt.
  ///
  /// In en, this message translates to:
  /// **'The model \"{name}\" is not yet downloaded. Would you like to download it now (~{size})?'**
  String downloadModelPrompt(String name, String size);

  /// No description provided for @tooltipDeleteRecording.
  ///
  /// In en, this message translates to:
  /// **'Delete recording'**
  String get tooltipDeleteRecording;

  /// No description provided for @tooltipUseForTranscription.
  ///
  /// In en, this message translates to:
  /// **'Use for transcription'**
  String get tooltipUseForTranscription;

  /// No description provided for @tooltipModelSelectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Model selection help'**
  String get tooltipModelSelectionHelp;

  /// No description provided for @tooltipDownloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download model'**
  String get tooltipDownloadModel;

  /// No description provided for @tooltipDisplayLevel.
  ///
  /// In en, this message translates to:
  /// **'Display level'**
  String get tooltipDisplayLevel;

  /// No description provided for @tooltipPauseAutoScroll.
  ///
  /// In en, this message translates to:
  /// **'Pause auto-scroll'**
  String get tooltipPauseAutoScroll;

  /// No description provided for @tooltipResumeAutoScroll.
  ///
  /// In en, this message translates to:
  /// **'Resume auto-scroll'**
  String get tooltipResumeAutoScroll;

  /// No description provided for @labelApiToken.
  ///
  /// In en, this message translates to:
  /// **'API Token'**
  String get labelApiToken;

  /// No description provided for @streamingRequiresWhisper.
  ///
  /// In en, this message translates to:
  /// **'Streaming requires the Whisper engine. Switch backend in Settings.'**
  String get streamingRequiresWhisper;

  /// No description provided for @streamingMicUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Microphone unavailable for streaming.'**
  String get streamingMicUnavailable;

  /// No description provided for @streamingEngineNoSession.
  ///
  /// In en, this message translates to:
  /// **'Engine returned no streaming session.'**
  String get streamingEngineNoSession;

  /// No description provided for @playbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Playback failed: {error}'**
  String playbackFailed(String error);

  /// No description provided for @synthesizeFailed.
  ///
  /// In en, this message translates to:
  /// **'Synthesize failed: {error}'**
  String synthesizeFailed(String error);

  /// No description provided for @logsShowLevel.
  ///
  /// In en, this message translates to:
  /// **'Show {level} and above'**
  String logsShowLevel(String level);

  /// No description provided for @diarizationAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get diarizationAuto;

  /// No description provided for @diarizationModelSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Diarization Model Selection'**
  String get diarizationModelSelectionTitle;

  /// No description provided for @diarizationTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips for better results'**
  String get diarizationTipsTitle;

  /// No description provided for @diarizationTipsBody.
  ///
  /// In en, this message translates to:
  /// **'• Use clean audio with minimal background noise\n• Recordings where speakers don\'t talk over each other work better\n• FoxNose is the method that can be told how many speakers to find\n• Set min/max speakers if you know how many to expect'**
  String get diarizationTipsBody;

  /// No description provided for @diarizationPerformanceNote.
  ///
  /// In en, this message translates to:
  /// **'Diarization may take longer than standard transcription'**
  String get diarizationPerformanceNote;

  /// No description provided for @diarizationModelHelpIntro.
  ///
  /// In en, this message translates to:
  /// **'Which diarizer runs over the audio:\n'**
  String get diarizationModelHelpIntro;

  /// No description provided for @diarizationModelHelpVadTurns.
  ///
  /// In en, this message translates to:
  /// **'• Speech-turn detection: no extra model, mono-friendly, alternates speakers at pauses. The default.'**
  String get diarizationModelHelpVadTurns;

  /// No description provided for @diarizationModelHelpPyannote.
  ///
  /// In en, this message translates to:
  /// **'• Pyannote v3: ML segmentation (needs pyannote-*.gguf), up to 3 speakers per slice.'**
  String get diarizationModelHelpPyannote;

  /// No description provided for @diarizationModelHelpFoxnose.
  ///
  /// In en, this message translates to:
  /// **'• FoxNose: WeSpeaker embeddings + clustering (needs wespeaker-*.gguf). The only method that honours the min/max speaker bounds directly.'**
  String get diarizationModelHelpFoxnose;

  /// No description provided for @diarizationModelHelpStereo.
  ///
  /// In en, this message translates to:
  /// **'• Channel energy / cross-correlation: stereo only — one speaker per channel, e.g. a two-track interview.'**
  String get diarizationModelHelpStereo;

  /// No description provided for @diarizationModelHelpFooter.
  ///
  /// In en, this message translates to:
  /// **'Methods that need a model file are marked \"(Not downloaded)\" until you fetch them in Model Management. Picking one anyway is safe: the run falls back to speech-turn detection and logs why.'**
  String get diarizationModelHelpFooter;

  /// No description provided for @aboutServiceProvider.
  ///
  /// In en, this message translates to:
  /// **'Service Provider'**
  String get aboutServiceProvider;

  /// No description provided for @aboutContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get aboutContact;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get aboutPrivacy;

  /// No description provided for @aboutDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get aboutDisclaimer;

  /// No description provided for @aboutLicense.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get aboutLicense;

  /// No description provided for @aboutOpenSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get aboutOpenSourceLicenses;

  /// No description provided for @aboutPrivacyText.
  ///
  /// In en, this message translates to:
  /// **'CrisperWeaver processes all audio locally on your device. No audio data, transcripts, or recordings are sent to any server. Model downloads fetch GGUF weights directly from HuggingFace over HTTPS; nothing else leaves the device.'**
  String get aboutPrivacyText;

  /// No description provided for @aboutDisclaimerText.
  ///
  /// In en, this message translates to:
  /// **'This software is provided \"as is\", without warranty of any kind, express or implied, including but not limited to the warranties of merchantability, fitness for a particular purpose and noninfringement. In no event shall the authors be liable for any claim, damages or other liability arising from, out of or in connection with the software or its use.'**
  String get aboutDisclaimerText;

  /// No description provided for @aboutLicenseText.
  ///
  /// In en, this message translates to:
  /// **'CrisperWeaver is free software, licensed under the GNU Affero General Public License v3.0 (AGPL-3.0). You may redistribute and modify it under the terms of that license. In particular, if you run a modified version of CrisperWeaver as a network service, you must make your source code available to its users.'**
  String get aboutLicenseText;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Transcription history'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transcriptions yet'**
  String get historyEmpty;

  /// No description provided for @historyEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Run a transcription and it will show up here.'**
  String get historyEmptyHint;

  /// No description provided for @historyRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get historyRefresh;

  /// No description provided for @historyClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get historyClearAll;

  /// No description provided for @historySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search title or transcript…'**
  String get historySearchHint;

  /// No description provided for @historySearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No history entries match \"{query}\"'**
  String historySearchNoResults(String query);

  /// No description provided for @historySearchMatchCount.
  ///
  /// In en, this message translates to:
  /// **'{matched, plural, =1{1 of {total} matched} other{{matched} of {total} matched}}'**
  String historySearchMatchCount(int matched, int total);

  /// No description provided for @historyClearAllPrompt.
  ///
  /// In en, this message translates to:
  /// **'Remove every saved transcription from this device. This cannot be undone.'**
  String get historyClearAllPrompt;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @logsTitle.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logsTitle;

  /// No description provided for @logsFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filter by message, tag, or error…'**
  String get logsFilterHint;

  /// No description provided for @logsCopyVisible.
  ///
  /// In en, this message translates to:
  /// **'Copy visible'**
  String get logsCopyVisible;

  /// No description provided for @logsCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get logsCopyAll;

  /// No description provided for @logsExport.
  ///
  /// In en, this message translates to:
  /// **'Export to file'**
  String get logsExport;

  /// No description provided for @logsShare.
  ///
  /// In en, this message translates to:
  /// **'Share as file'**
  String get logsShare;

  /// No description provided for @logsVisibleCopied.
  ///
  /// In en, this message translates to:
  /// **'Visible lines copied'**
  String get logsVisibleCopied;

  /// No description provided for @logsAllCopied.
  ///
  /// In en, this message translates to:
  /// **'All logs copied'**
  String get logsAllCopied;

  /// No description provided for @logsExportedTo.
  ///
  /// In en, this message translates to:
  /// **'Exported to {path}'**
  String logsExportedTo(String path);

  /// No description provided for @modelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Model management'**
  String get modelsTitle;

  /// No description provided for @modelsNoneAvailable.
  ///
  /// In en, this message translates to:
  /// **'No models available'**
  String get modelsNoneAvailable;

  /// No description provided for @modelsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get modelsRetry;

  /// No description provided for @modelsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get modelsDownload;

  /// No description provided for @modelsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete model'**
  String get modelsDelete;

  /// No description provided for @modelsDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get modelsDownloaded;

  /// No description provided for @modelsNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get modelsNotDownloaded;

  /// No description provided for @modelsDownloadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String modelsDownloadingPercent(String percent);

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @settingsDefaultBackend.
  ///
  /// In en, this message translates to:
  /// **'Default backend'**
  String get settingsDefaultBackend;

  /// No description provided for @settingsSelectBackend.
  ///
  /// In en, this message translates to:
  /// **'Select default backend'**
  String get settingsSelectBackend;

  /// No description provided for @settingsSelectModel.
  ///
  /// In en, this message translates to:
  /// **'Select default model ({backend})'**
  String settingsSelectModel(String backend);

  /// No description provided for @settingsSelectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select default language'**
  String get settingsSelectLanguage;

  /// No description provided for @settingsSelectInterfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select interface language'**
  String get settingsSelectInterfaceLanguage;

  /// No description provided for @settingsNoModelsForBackend.
  ///
  /// In en, this message translates to:
  /// **'No models known for backend \"{backend}\". Use the model manager → cloud-download icon to probe HuggingFace.'**
  String settingsNoModelsForBackend(String backend);

  /// No description provided for @modelFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filter models (name / quant)'**
  String get modelFilterHint;

  /// No description provided for @modelAnyBackend.
  ///
  /// In en, this message translates to:
  /// **'Any backend'**
  String get modelAnyBackend;

  /// No description provided for @modelNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No models match this filter.'**
  String get modelNoMatch;

  /// No description provided for @modelsRefreshFromHf.
  ///
  /// In en, this message translates to:
  /// **'Refresh quants from HuggingFace'**
  String get modelsRefreshFromHf;

  /// No description provided for @modelsReloadLocal.
  ///
  /// In en, this message translates to:
  /// **'Reload local state'**
  String get modelsReloadLocal;

  /// No description provided for @modelsQuickStartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get modelsQuickStartTooltip;

  /// No description provided for @quickStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get quickStartTitle;

  /// No description provided for @quickStartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Grab a small starter set — transcribe, synthesise speech, and tidy up text — in one tap.'**
  String get quickStartSubtitle;

  /// No description provided for @quickStartDownloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download all missing'**
  String get quickStartDownloadAll;

  /// No description provided for @quickStartInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get quickStartInstalled;

  /// No description provided for @quickStartAllInstalled.
  ///
  /// In en, this message translates to:
  /// **'All starter models are installed.'**
  String get quickStartAllInstalled;

  /// No description provided for @modelsProbedCountZero.
  ///
  /// In en, this message translates to:
  /// **'No new quants discovered on HuggingFace.'**
  String get modelsProbedCountZero;

  /// No description provided for @modelsProbedCount.
  ///
  /// In en, this message translates to:
  /// **'Discovered {count} new quant variant{plural}.'**
  String modelsProbedCount(int count, String plural);

  /// No description provided for @batchQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch queue'**
  String get batchQueueTitle;

  /// No description provided for @batchQueueSummary.
  ///
  /// In en, this message translates to:
  /// **'{queued} queued · {running} running · {done} done · {errored} failed'**
  String batchQueueSummary(int queued, int running, int done, int errored);

  /// No description provided for @batchClearCompleted.
  ///
  /// In en, this message translates to:
  /// **'Clear done'**
  String get batchClearCompleted;

  /// No description provided for @batchRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from queue'**
  String get batchRemove;

  /// No description provided for @batchEnqueueAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} file(s) added to queue.'**
  String batchEnqueueAdded(int count);

  /// No description provided for @batchRunAll.
  ///
  /// In en, this message translates to:
  /// **'Transcribe all'**
  String get batchRunAll;

  /// No description provided for @batchStop.
  ///
  /// In en, this message translates to:
  /// **'Stop batch'**
  String get batchStop;

  /// No description provided for @batchQueueDropHint.
  ///
  /// In en, this message translates to:
  /// **'Drop audio files here to queue them'**
  String get batchQueueDropHint;

  /// No description provided for @advancedSection.
  ///
  /// In en, this message translates to:
  /// **'Advanced decoding'**
  String get advancedSection;

  /// No description provided for @advancedSectionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Controls how the model turns audio into text. The defaults suit most recordings — change these only when a transcript comes out wrong.'**
  String get advancedSectionTooltip;

  /// No description provided for @advancedVadTrim.
  ///
  /// In en, this message translates to:
  /// **'Trim silence (VAD)'**
  String get advancedVadTrim;

  /// No description provided for @advancedVadTrimSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Skip leading and trailing silence via Silero VAD. Faster on meetings / long recordings with silent padding.'**
  String get advancedVadTrimSubtitle;

  /// No description provided for @advancedTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate to English'**
  String get advancedTranslate;

  /// No description provided for @advancedTranslateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Whisper only — forces output to English regardless of source.'**
  String get advancedTranslateSubtitle;

  /// No description provided for @advancedBeamSearch.
  ///
  /// In en, this message translates to:
  /// **'Beam search'**
  String get advancedBeamSearch;

  /// No description provided for @advancedBeamSearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Slower, usually more accurate. Default is greedy.'**
  String get advancedBeamSearchSubtitle;

  /// No description provided for @advancedBeamSize.
  ///
  /// In en, this message translates to:
  /// **'Beam width: {n}'**
  String advancedBeamSize(int n);

  /// No description provided for @advancedBeamSizeHelper.
  ///
  /// In en, this message translates to:
  /// **'Number of beams for beam search. 0 = backend default (typically 5).'**
  String get advancedBeamSizeHelper;

  /// No description provided for @advancedHotwordsBoost.
  ///
  /// In en, this message translates to:
  /// **'Hotwords boost: {value}'**
  String advancedHotwordsBoost(String value);

  /// No description provided for @advancedHotwordsBoostHelper.
  ///
  /// In en, this message translates to:
  /// **'Boost factor for CTC/TDT hotword biasing (granite, parakeet). 0 = off.'**
  String get advancedHotwordsBoostHelper;

  /// No description provided for @advancedChunkSeconds.
  ///
  /// In en, this message translates to:
  /// **'Chunk window: {n}s'**
  String advancedChunkSeconds(int n);

  /// No description provided for @advancedChunkSecondsHelper.
  ///
  /// In en, this message translates to:
  /// **'Transcription chunk size in seconds. 0 = per-model default (~30s). Smaller values reduce peak memory on long files.'**
  String get advancedChunkSecondsHelper;

  /// No description provided for @advancedInitialPrompt.
  ///
  /// In en, this message translates to:
  /// **'Initial prompt (vocabulary / context)'**
  String get advancedInitialPrompt;

  /// No description provided for @advancedInitialPromptHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"CrispASR, Flutter, Riverpod, Sprecher-Unterscheidung\"'**
  String get advancedInitialPromptHint;

  /// No description provided for @advancedInitialPromptHelper.
  ///
  /// In en, this message translates to:
  /// **'Context the model reads before the audio: names, jargon or a spelling it should follow. Used by Whisper-style models; CTC models (Parakeet, Canary, Wav2Vec2) ignore it.'**
  String get advancedInitialPromptHelper;

  /// No description provided for @advancedRestorePunctuation.
  ///
  /// In en, this message translates to:
  /// **'Restore punctuation (FireRedPunc)'**
  String get advancedRestorePunctuation;

  /// No description provided for @advancedRestorePunctuationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Capitalize and punctuate raw output. Useful for CTC backends (wav2vec2, fastconformer-ctc, firered-asr). Requires fireredpunc-*.gguf in Model Management.'**
  String get advancedRestorePunctuationSubtitle;

  /// No description provided for @advancedSourceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Source language (override autodetect)'**
  String get advancedSourceLanguage;

  /// No description provided for @advancedSourceLanguageAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto / use main picker'**
  String get advancedSourceLanguageAuto;

  /// No description provided for @advancedSourceLanguageHelper.
  ///
  /// In en, this message translates to:
  /// **'Pin the source language when whisper\'s autodetect is unreliable on noisy audio. Empty = fall back to the main language dropdown / autodetect.'**
  String get advancedSourceLanguageHelper;

  /// No description provided for @advancedTargetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Translate to (target language)'**
  String get advancedTargetLanguage;

  /// No description provided for @advancedTargetLanguageNone.
  ///
  /// In en, this message translates to:
  /// **'No translation (verbatim)'**
  String get advancedTargetLanguageNone;

  /// No description provided for @advancedTargetLanguageHelper.
  ///
  /// In en, this message translates to:
  /// **'Visible only for translation-capable backends (Canary, Voxtral, Qwen3, Cohere, Whisper). Leave at \"No translation\" for verbatim transcription.'**
  String get advancedTargetLanguageHelper;

  /// No description provided for @advancedAskPrompt.
  ///
  /// In en, this message translates to:
  /// **'Ask the audio (Q&A mode)'**
  String get advancedAskPrompt;

  /// No description provided for @advancedAskPromptHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"Summarize\" or \"What was decided?\"'**
  String get advancedAskPromptHint;

  /// No description provided for @advancedAskPromptHelper.
  ///
  /// In en, this message translates to:
  /// **'Voxtral / Qwen3-ASR only. When set, the LLM ANSWERS your question instead of producing a verbatim transcript, and the answer is marked as AI-generated wherever it is exported. Leave empty for normal transcription. Questions about a speaker\'s emotions, mood, tone, or intent are refused — see Acceptable Use.'**
  String get advancedAskPromptHelper;

  /// No description provided for @askPromptRefusedAffectiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Prompt refused'**
  String get askPromptRefusedAffectiveTitle;

  /// No description provided for @askPromptRefusedAffective.
  ///
  /// In en, this message translates to:
  /// **'This question asks the model to infer an emotional or intent-bearing attribute of a speaker (matched \"{term}\"). Inferring emotions from a voice is emotion recognition under the EU AI Act — prohibited in workplaces and schools, and high-risk elsewhere. CrisperWeaver does not do it. Ask about what was said rather than how the speaker sounded.'**
  String askPromptRefusedAffective(String term);

  /// No description provided for @editAudioOpen.
  ///
  /// In en, this message translates to:
  /// **'Open in audio editor'**
  String get editAudioOpen;

  /// No description provided for @editAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit audio'**
  String get editAudioTitle;

  /// No description provided for @editAudioLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t decode audio: {error}'**
  String editAudioLoadFailed(String error);

  /// No description provided for @editAudioSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Save edited audio as…'**
  String get editAudioSaveAs;

  /// No description provided for @editAudioSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String editAudioSavedTo(String path);

  /// No description provided for @editAudioTrim.
  ///
  /// In en, this message translates to:
  /// **'Trim'**
  String get editAudioTrim;

  /// No description provided for @editAudioCut.
  ///
  /// In en, this message translates to:
  /// **'Cut middle'**
  String get editAudioCut;

  /// No description provided for @editAudioAddSplitMark.
  ///
  /// In en, this message translates to:
  /// **'Add split mark'**
  String get editAudioAddSplitMark;

  /// No description provided for @editAudioRunSplit.
  ///
  /// In en, this message translates to:
  /// **'Split into {n} files'**
  String editAudioRunSplit(int n);

  /// No description provided for @editAudioClearMarks.
  ///
  /// In en, this message translates to:
  /// **'Clear marks'**
  String get editAudioClearMarks;

  /// No description provided for @editAudioClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get editAudioClearSelection;

  /// No description provided for @editAudioNeedSelection.
  ///
  /// In en, this message translates to:
  /// **'Drag on the waveform to select a region first.'**
  String get editAudioNeedSelection;

  /// No description provided for @editAudioNeedSplitMarks.
  ///
  /// In en, this message translates to:
  /// **'Add at least one split mark first.'**
  String get editAudioNeedSplitMarks;

  /// No description provided for @editAudioSelectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Selection: {start} – {end}'**
  String editAudioSelectionLabel(String start, String end);

  /// No description provided for @editAudioSplitSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {n} files.'**
  String editAudioSplitSaved(int n);

  /// No description provided for @editAudioHowto.
  ///
  /// In en, this message translates to:
  /// **'Tap waveform to seek. Drag to select a region. Use Trim to keep [start, end]; Cut middle to remove [start, end] and splice the rest; Add split mark to drop a split point at the current playhead, then Split to write one WAV per region.'**
  String get editAudioHowto;

  /// No description provided for @editAudioToggleTranscriptShow.
  ///
  /// In en, this message translates to:
  /// **'Show transcript'**
  String get editAudioToggleTranscriptShow;

  /// No description provided for @editAudioToggleTranscriptHide.
  ///
  /// In en, this message translates to:
  /// **'Hide transcript'**
  String get editAudioToggleTranscriptHide;

  /// No description provided for @editAudioTranscriptHeading.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get editAudioTranscriptHeading;

  /// No description provided for @editAudioTranscriptEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transcript yet. Transcribe the audio first, then return here to use it for navigation and cut-region markers.'**
  String get editAudioTranscriptEmpty;

  /// No description provided for @editAudioTranscriptSegmentTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a line to seek the playhead. Long-press a line for cut / trim options.'**
  String get editAudioTranscriptSegmentTapHint;

  /// No description provided for @editAudioMarkSegmentForCut.
  ///
  /// In en, this message translates to:
  /// **'Mark segment for split'**
  String get editAudioMarkSegmentForCut;

  /// No description provided for @editAudioTrimToSegment.
  ///
  /// In en, this message translates to:
  /// **'Trim to this segment'**
  String get editAudioTrimToSegment;

  /// No description provided for @editAudioSelectSegment.
  ///
  /// In en, this message translates to:
  /// **'Select this segment'**
  String get editAudioSelectSegment;

  /// No description provided for @editAudioSegmentMarkedForCut.
  ///
  /// In en, this message translates to:
  /// **'Marked split point at {time}.'**
  String editAudioSegmentMarkedForCut(String time);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @presetsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presetsTooltip;

  /// No description provided for @presetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presetsTitle;

  /// No description provided for @presetsHelp.
  ///
  /// In en, this message translates to:
  /// **'Save the current backend, model, language and Advanced Options as a named preset. Apply later to restore all settings in one tap.'**
  String get presetsHelp;

  /// No description provided for @presetsSaveCurrent.
  ///
  /// In en, this message translates to:
  /// **'Save current settings as preset'**
  String get presetsSaveCurrent;

  /// No description provided for @presetsSaveCurrentTitle.
  ///
  /// In en, this message translates to:
  /// **'Save preset'**
  String get presetsSaveCurrentTitle;

  /// No description provided for @presetsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Preset name'**
  String get presetsNameLabel;

  /// No description provided for @presetsNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Podcast prep, Voice memos, Multilingual interview'**
  String get presetsNameHint;

  /// No description provided for @presetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No presets yet. Save the current settings to start.'**
  String get presetsEmpty;

  /// No description provided for @presetsApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get presetsApply;

  /// No description provided for @presetsApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied preset \"{name}\".'**
  String presetsApplied(String name);

  /// No description provided for @presetsRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename preset'**
  String get presetsRenameTitle;

  /// No description provided for @presetsRenameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get presetsRenameTooltip;

  /// No description provided for @presetsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete preset?'**
  String get presetsDeleteTitle;

  /// No description provided for @presetsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete preset \"{name}\"? This can\'t be undone.'**
  String presetsDeleteConfirm(String name);

  /// No description provided for @presetsDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get presetsDeleteTooltip;

  /// No description provided for @outputSummarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize…'**
  String get outputSummarize;

  /// No description provided for @outputOcrImage.
  ///
  /// In en, this message translates to:
  /// **'OCR image…'**
  String get outputOcrImage;

  /// No description provided for @outputRealignTimestamps.
  ///
  /// In en, this message translates to:
  /// **'Re-align timestamps'**
  String get outputRealignTimestamps;

  /// No description provided for @outputNoAudioLoaded.
  ///
  /// In en, this message translates to:
  /// **'No audio file loaded'**
  String get outputNoAudioLoaded;

  /// No description provided for @outputRealigned.
  ///
  /// In en, this message translates to:
  /// **'Re-aligned {aligned}/{total} segments'**
  String outputRealigned(int aligned, int total);

  /// No description provided for @outputAlignmentFailed.
  ///
  /// In en, this message translates to:
  /// **'Alignment failed: {error}'**
  String outputAlignmentFailed(String error);

  /// No description provided for @outputNoOcrModels.
  ///
  /// In en, this message translates to:
  /// **'No OCR models downloaded. Download one from the Models screen.'**
  String get outputNoOcrModels;

  /// No description provided for @outputOcrNoText.
  ///
  /// In en, this message translates to:
  /// **'No text recognized.'**
  String get outputOcrNoText;

  /// No description provided for @outputCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get outputCopiedToClipboard;

  /// No description provided for @outputOcrFailed.
  ///
  /// In en, this message translates to:
  /// **'OCR failed: {error}'**
  String outputOcrFailed(String error);

  /// No description provided for @outputDetectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Detect language'**
  String get outputDetectLanguage;

  /// No description provided for @outputSummarizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Summarize transcript'**
  String get outputSummarizeTitle;

  /// No description provided for @outputSummarizeHelp.
  ///
  /// In en, this message translates to:
  /// **'Sends the transcript to {model} and asks for a structured summary. Output is Markdown-formatted bullet lists.'**
  String outputSummarizeHelp(String model);

  /// No description provided for @outputSummarizeUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'No cloud LLM endpoint configured. Open Settings → Cloud LLM cleanup to add one — the same endpoint is used for both cleanup and summarisation.'**
  String get outputSummarizeUnconfigured;

  /// No description provided for @outputSummarizeKindActionItems.
  ///
  /// In en, this message translates to:
  /// **'Action items'**
  String get outputSummarizeKindActionItems;

  /// No description provided for @outputSummarizeKindKeyTopics.
  ///
  /// In en, this message translates to:
  /// **'Key topics'**
  String get outputSummarizeKindKeyTopics;

  /// No description provided for @outputSummarizeKindDecisions.
  ///
  /// In en, this message translates to:
  /// **'Decisions'**
  String get outputSummarizeKindDecisions;

  /// No description provided for @outputSummarizeRun.
  ///
  /// In en, this message translates to:
  /// **'Summarize'**
  String get outputSummarizeRun;

  /// No description provided for @outputSummarizeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick sections and run.'**
  String get outputSummarizeEmpty;

  /// No description provided for @outputSummarizeNothing.
  ///
  /// In en, this message translates to:
  /// **'The model returned no items for the selected sections.'**
  String get outputSummarizeNothing;

  /// No description provided for @outputCleanup.
  ///
  /// In en, this message translates to:
  /// **'Tidy transcript…'**
  String get outputCleanup;

  /// No description provided for @outputCleanupTitle.
  ///
  /// In en, this message translates to:
  /// **'Tidy transcript'**
  String get outputCleanupTitle;

  /// No description provided for @outputCleanupHelp.
  ///
  /// In en, this message translates to:
  /// **'Deterministic cleanup of common ASR artifacts. Pick what to apply, preview the result, then Apply to all.'**
  String get outputCleanupHelp;

  /// No description provided for @outputCleanupRemoveFillers.
  ///
  /// In en, this message translates to:
  /// **'Remove filler words (um, uh, ah, …)'**
  String get outputCleanupRemoveFillers;

  /// No description provided for @outputCleanupCollapseRepeats.
  ///
  /// In en, this message translates to:
  /// **'Collapse repeated words (the the → the)'**
  String get outputCleanupCollapseRepeats;

  /// No description provided for @outputCleanupSentenceCase.
  ///
  /// In en, this message translates to:
  /// **'Capitalise sentence starts'**
  String get outputCleanupSentenceCase;

  /// No description provided for @outputCleanupFixPunctuation.
  ///
  /// In en, this message translates to:
  /// **'Fix punctuation (… , doubled commas, stray dots)'**
  String get outputCleanupFixPunctuation;

  /// No description provided for @outputCleanupNormalizeWhitespace.
  ///
  /// In en, this message translates to:
  /// **'Normalise whitespace'**
  String get outputCleanupNormalizeWhitespace;

  /// No description provided for @outputCleanupStripAnnotations.
  ///
  /// In en, this message translates to:
  /// **'Strip annotation tags'**
  String get outputCleanupStripAnnotations;

  /// No description provided for @outputCleanupStripAnnotationsHelp.
  ///
  /// In en, this message translates to:
  /// **'Removes [laughter], (applause), <noise>. Off by default — useful for accessibility.'**
  String get outputCleanupStripAnnotationsHelp;

  /// No description provided for @outputCleanupCustomFillers.
  ///
  /// In en, this message translates to:
  /// **'Custom filler words'**
  String get outputCleanupCustomFillers;

  /// No description provided for @outputCleanupCustomFillersHint.
  ///
  /// In en, this message translates to:
  /// **'Comma- or space-separated, e.g. like, basically, you know'**
  String get outputCleanupCustomFillersHint;

  /// No description provided for @outputCleanupPreviewHeading.
  ///
  /// In en, this message translates to:
  /// **'Preview (first 3 segments)'**
  String get outputCleanupPreviewHeading;

  /// No description provided for @outputCleanupPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No segments to preview.'**
  String get outputCleanupPreviewEmpty;

  /// No description provided for @outputCleanupApply.
  ///
  /// In en, this message translates to:
  /// **'Apply to all'**
  String get outputCleanupApply;

  /// No description provided for @outputCleanupLlmPass.
  ///
  /// In en, this message translates to:
  /// **'Also run LLM pass (cloud)'**
  String get outputCleanupLlmPass;

  /// No description provided for @outputCleanupLlmPassHelp.
  ///
  /// In en, this message translates to:
  /// **'After the deterministic pass, send each segment to {model} for a context-aware cleanup. Slower; uses your configured API key.'**
  String outputCleanupLlmPassHelp(String model);

  /// No description provided for @outputCleanupLlmPassUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Configure a cloud LLM endpoint in Settings → Cloud LLM cleanup to enable this.'**
  String get outputCleanupLlmPassUnconfigured;

  /// No description provided for @outputCleanupLlmRunning.
  ///
  /// In en, this message translates to:
  /// **'Running LLM cleanup pass…'**
  String get outputCleanupLlmRunning;

  /// No description provided for @outputCleanupLlmMode.
  ///
  /// In en, this message translates to:
  /// **'LLM pass'**
  String get outputCleanupLlmMode;

  /// No description provided for @outputCleanupLlmModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get outputCleanupLlmModeOff;

  /// No description provided for @outputCleanupLlmModeCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get outputCleanupLlmModeCloud;

  /// No description provided for @outputCleanupLlmModeLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get outputCleanupLlmModeLocal;

  /// No description provided for @outputCleanupLlmModeCloudHelp.
  ///
  /// In en, this message translates to:
  /// **'After the deterministic pass, send each segment to {model} (cloud, BYOK). Slower; uses your configured API key.'**
  String outputCleanupLlmModeCloudHelp(String model);

  /// No description provided for @outputCleanupLlmModeLocalHelp.
  ///
  /// In en, this message translates to:
  /// **'After the deterministic pass, run each segment through {model} on this device. No network, no API key; first run loads the model into memory.'**
  String outputCleanupLlmModeLocalHelp(String model);

  /// No description provided for @outputCleanupLlmModeCloudUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Configure a cloud LLM endpoint in Settings → Cloud LLM cleanup to enable this.'**
  String get outputCleanupLlmModeCloudUnconfigured;

  /// No description provided for @outputCleanupLlmModeLocalUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Point at a GGUF chat model in Settings → Local LLM cleanup to enable this.'**
  String get outputCleanupLlmModeLocalUnconfigured;

  /// No description provided for @settingsLocalLlmCleanup.
  ///
  /// In en, this message translates to:
  /// **'Local LLM cleanup (on-device)'**
  String get settingsLocalLlmCleanup;

  /// No description provided for @settingsLocalLlmCleanupOff.
  ///
  /// In en, this message translates to:
  /// **'Off (point at a GGUF chat model to enable)'**
  String get settingsLocalLlmCleanupOff;

  /// No description provided for @settingsLocalLlmHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Loads a GGUF chat model on this device and runs every Tidy / Summarize pass against it. No network, no API key. Needs ~2–8 GB of free RAM depending on model size; Metal / CUDA acceleration is used when available.'**
  String get settingsLocalLlmHelp;

  /// No description provided for @settingsLocalLlmModelPath.
  ///
  /// In en, this message translates to:
  /// **'Chat model file (GGUF)'**
  String get settingsLocalLlmModelPath;

  /// No description provided for @settingsLocalLlmModelPathEmpty.
  ///
  /// In en, this message translates to:
  /// **'No model selected'**
  String get settingsLocalLlmModelPathEmpty;

  /// No description provided for @settingsLocalLlmModelPick.
  ///
  /// In en, this message translates to:
  /// **'Browse…'**
  String get settingsLocalLlmModelPick;

  /// No description provided for @settingsLocalLlmModelClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsLocalLlmModelClear;

  /// No description provided for @settingsLocalLlmAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced parameters'**
  String get settingsLocalLlmAdvanced;

  /// No description provided for @settingsLocalLlmNGpuLayers.
  ///
  /// In en, this message translates to:
  /// **'GPU layers: {n}'**
  String settingsLocalLlmNGpuLayers(int n);

  /// No description provided for @settingsLocalLlmNGpuLayersAll.
  ///
  /// In en, this message translates to:
  /// **'GPU layers: all'**
  String get settingsLocalLlmNGpuLayersAll;

  /// No description provided for @settingsLocalLlmNGpuLayersHelp.
  ///
  /// In en, this message translates to:
  /// **'-1 = offload every layer to the GPU (default; Metal on macOS / CUDA on Linux+Windows when available). 0 = CPU only. Positive values are partial offload for low-VRAM machines.'**
  String get settingsLocalLlmNGpuLayersHelp;

  /// No description provided for @settingsLocalLlmNCtx.
  ///
  /// In en, this message translates to:
  /// **'Context window (tokens): {n}'**
  String settingsLocalLlmNCtx(int n);

  /// No description provided for @settingsLocalLlmNCtxDefault.
  ///
  /// In en, this message translates to:
  /// **'Context window: model default'**
  String get settingsLocalLlmNCtxDefault;

  /// No description provided for @settingsLocalLlmNCtxHelp.
  ///
  /// In en, this message translates to:
  /// **'0 keeps the GGUF\'s baked-in default. Raise this when summarising long transcripts; lower it on memory-constrained hosts.'**
  String get settingsLocalLlmNCtxHelp;

  /// No description provided for @settingsLocalLlmNThreads.
  ///
  /// In en, this message translates to:
  /// **'CPU threads: {n}'**
  String settingsLocalLlmNThreads(int n);

  /// No description provided for @settingsLocalLlmNThreadsAuto.
  ///
  /// In en, this message translates to:
  /// **'CPU threads: auto'**
  String get settingsLocalLlmNThreadsAuto;

  /// No description provided for @settingsLocalLlmMaxTokens.
  ///
  /// In en, this message translates to:
  /// **'Max output tokens per call: {n}'**
  String settingsLocalLlmMaxTokens(int n);

  /// No description provided for @settingsLocalLlmTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature: {t}'**
  String settingsLocalLlmTemperature(String t);

  /// No description provided for @settingsLocalLlmUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This libcrispasr build doesn\'t expose the chat ABI — needs CrispASR 0.7.0 or newer.'**
  String get settingsLocalLlmUnsupported;

  /// No description provided for @outputCleanupLocalLlmRunning.
  ///
  /// In en, this message translates to:
  /// **'Running local LLM cleanup pass…'**
  String get outputCleanupLocalLlmRunning;

  /// No description provided for @outputCleanupLocalLlmLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading local LLM (first run may take a few seconds)…'**
  String get outputCleanupLocalLlmLoading;

  /// No description provided for @settingsHotkey.
  ///
  /// In en, this message translates to:
  /// **'Global hotkey'**
  String get settingsHotkey;

  /// No description provided for @settingsHotkeyOff.
  ///
  /// In en, this message translates to:
  /// **'Off (configure a combo + behaviour to enable)'**
  String get settingsHotkeyOff;

  /// No description provided for @settingsHotkeyHelp.
  ///
  /// In en, this message translates to:
  /// **'Register a system-wide keyboard shortcut so you can start / stop recording without bringing the app forward. Desktop only — iOS / Android don\'t expose a global-shortcut surface.'**
  String get settingsHotkeyHelp;

  /// No description provided for @settingsHotkeyEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable global hotkey'**
  String get settingsHotkeyEnable;

  /// No description provided for @settingsHotkeyCombo.
  ///
  /// In en, this message translates to:
  /// **'Key combination'**
  String get settingsHotkeyCombo;

  /// No description provided for @settingsHotkeyBehavior.
  ///
  /// In en, this message translates to:
  /// **'Behaviour'**
  String get settingsHotkeyBehavior;

  /// No description provided for @settingsHotkeyActionPushToTalk.
  ///
  /// In en, this message translates to:
  /// **'Push to talk'**
  String get settingsHotkeyActionPushToTalk;

  /// No description provided for @settingsHotkeyActionPushToTalkHelp.
  ///
  /// In en, this message translates to:
  /// **'Hold to record, release to stop. Pairs well with combos that include a modifier (e.g. meta+shift+space).'**
  String get settingsHotkeyActionPushToTalkHelp;

  /// No description provided for @settingsHotkeyActionToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get settingsHotkeyActionToggle;

  /// No description provided for @settingsHotkeyActionToggleHelp.
  ///
  /// In en, this message translates to:
  /// **'Press once to start, press again to stop. Simpler mental model; doesn\'t require holding a modifier.'**
  String get settingsHotkeyActionToggleHelp;

  /// No description provided for @settingsHotkeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid combo \"{combo}\". Use modifier+modifier+key, e.g. meta+shift+space.'**
  String settingsHotkeyInvalid(String combo);

  /// No description provided for @settingsCloudLlmCleanup.
  ///
  /// In en, this message translates to:
  /// **'Cloud LLM cleanup (BYOK)'**
  String get settingsCloudLlmCleanup;

  /// No description provided for @settingsCloudLlmCleanupOff.
  ///
  /// In en, this message translates to:
  /// **'Off (paste an OpenAI-compatible URL + API key to enable)'**
  String get settingsCloudLlmCleanupOff;

  /// No description provided for @settingsCloudLlmHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Sends each segment to an OpenAI-compatible /v1/chat/completions endpoint for context-aware cleanup. Works against OpenAI, Anthropic via proxy, OpenRouter, Groq, a local llama-server, etc. Your key stays on this device.'**
  String get settingsCloudLlmHelp;

  /// No description provided for @settingsCloudLlmUrl.
  ///
  /// In en, this message translates to:
  /// **'API URL'**
  String get settingsCloudLlmUrl;

  /// No description provided for @settingsCloudLlmKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get settingsCloudLlmKey;

  /// No description provided for @settingsCloudLlmModel.
  ///
  /// In en, this message translates to:
  /// **'Model id'**
  String get settingsCloudLlmModel;

  /// No description provided for @settingsCloudLlmClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsCloudLlmClear;

  /// No description provided for @outputCleanupApplied.
  ///
  /// In en, this message translates to:
  /// **'Cleanup applied to {n} segment(s).'**
  String outputCleanupApplied(int n);

  /// No description provided for @outputEditSegmentInAudioEditor.
  ///
  /// In en, this message translates to:
  /// **'Edit this segment in audio editor'**
  String get outputEditSegmentInAudioEditor;

  /// No description provided for @outputMarkSegmentInAudioEditor.
  ///
  /// In en, this message translates to:
  /// **'Mark for split in audio editor'**
  String get outputMarkSegmentInAudioEditor;

  /// No description provided for @editAudioSegmentSelected.
  ///
  /// In en, this message translates to:
  /// **'Selection set: {start} – {end}.'**
  String editAudioSegmentSelected(String start, String end);

  /// No description provided for @advancedMaxLen.
  ///
  /// In en, this message translates to:
  /// **'Max tokens per segment: {n}'**
  String advancedMaxLen(int n);

  /// No description provided for @advancedMaxLenOff.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get advancedMaxLenOff;

  /// No description provided for @advancedMaxLenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Whisper-only soft cap. 0 = no cap (default). Pair with \"Split on word\" for SRT-friendly short subtitle lines.'**
  String get advancedMaxLenSubtitle;

  /// No description provided for @advancedSplitOnWord.
  ///
  /// In en, this message translates to:
  /// **'Split on word boundaries'**
  String get advancedSplitOnWord;

  /// No description provided for @advancedSplitOnWordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When the segment cap is hit, break on the next word boundary instead of mid-word. Yields more readable subtitle output.'**
  String get advancedSplitOnWordSubtitle;

  /// No description provided for @advancedSplitOnPunct.
  ///
  /// In en, this message translates to:
  /// **'Split on punctuation'**
  String get advancedSplitOnPunct;

  /// No description provided for @advancedSplitOnPunctSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Split segments at sentence-ending punctuation (. ! ?) for natural subtitle lines. Works with any backend.'**
  String get advancedSplitOnPunctSubtitle;

  /// No description provided for @advancedVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Custom vocabulary'**
  String get advancedVocabulary;

  /// No description provided for @advancedVocabularyHint.
  ///
  /// In en, this message translates to:
  /// **'Type a term and press Enter (e.g. API, kubectl, Alice)'**
  String get advancedVocabularyHint;

  /// No description provided for @advancedVocabularyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add term'**
  String get advancedVocabularyAdd;

  /// No description provided for @advancedVocabularyHelperPrompt.
  ///
  /// In en, this message translates to:
  /// **'Biases the decoder via Whisper\'s initial_prompt. Useful for brand names, acronyms, technical jargon and people\'s names that the model otherwise mishears.'**
  String get advancedVocabularyHelperPrompt;

  /// No description provided for @advancedVocabularyHelperAsk.
  ///
  /// In en, this message translates to:
  /// **'Biases the LLM by prepending these terms to its prompt. Combined with Q&A — your question still runs.'**
  String get advancedVocabularyHelperAsk;

  /// No description provided for @advancedVocabularyHelperUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The active backend is CTC-style and can\'t bias vocabulary at the decoder. Switch to Whisper / Moonshine / an LLM-backend (Voxtral, Qwen3, Granite, …) to enable.'**
  String get advancedVocabularyHelperUnsupported;

  /// No description provided for @advancedHotwords.
  ///
  /// In en, this message translates to:
  /// **'Hotwords'**
  String get advancedHotwords;

  /// No description provided for @advancedHotwordsHint.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated words or phrases (e.g. ACME Corp, TensorFlow, Dr. Smith)'**
  String get advancedHotwordsHint;

  /// No description provided for @advancedHotwordsHelper.
  ///
  /// In en, this message translates to:
  /// **'Biases the decoder toward these words/phrases. Useful for names, brands, or domain terms the model is likely to mishear.'**
  String get advancedHotwordsHelper;

  /// No description provided for @advancedHotwordsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The active backend doesn\'t support hotword biasing. Switch to an LLM-backend or Whisper to enable.'**
  String get advancedHotwordsUnsupported;

  /// No description provided for @voiceCloneOpenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clone a voice…'**
  String get voiceCloneOpenTooltip;

  /// No description provided for @voiceCloneTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice clone wizard'**
  String get voiceCloneTitle;

  /// No description provided for @voiceCloneStepCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get voiceCloneStepCapture;

  /// No description provided for @voiceCloneStepRefText.
  ///
  /// In en, this message translates to:
  /// **'Reference text'**
  String get voiceCloneStepRefText;

  /// No description provided for @voiceCloneStepHandoff.
  ///
  /// In en, this message translates to:
  /// **'Synthesize'**
  String get voiceCloneStepHandoff;

  /// No description provided for @voiceCloneCaptureHeading.
  ///
  /// In en, this message translates to:
  /// **'Capture a reference clip'**
  String get voiceCloneCaptureHeading;

  /// No description provided for @voiceCloneCaptureHelp.
  ///
  /// In en, this message translates to:
  /// **'Record about {seconds} seconds of clean speech, or pick an existing audio file. A single speaker with minimal background noise gives the best clone.'**
  String voiceCloneCaptureHelp(int seconds);

  /// No description provided for @voiceCloneCaptureNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission was denied. Grant it in your system settings and try again.'**
  String get voiceCloneCaptureNoPermission;

  /// No description provided for @voiceCloneRecord.
  ///
  /// In en, this message translates to:
  /// **'Record {seconds} s'**
  String voiceCloneRecord(int seconds);

  /// No description provided for @voiceClonePickFile.
  ///
  /// In en, this message translates to:
  /// **'Pick file'**
  String get voiceClonePickFile;

  /// No description provided for @voiceCloneRecordingCountdown.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s remaining'**
  String voiceCloneRecordingCountdown(int seconds);

  /// No description provided for @voiceCloneRecordingStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get voiceCloneRecordingStop;

  /// No description provided for @voiceClonePreviewPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get voiceClonePreviewPlay;

  /// No description provided for @voiceClonePreviewPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get voiceClonePreviewPause;

  /// No description provided for @voiceCloneCaptureClear.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get voiceCloneCaptureClear;

  /// No description provided for @voiceCloneNonWavWarning.
  ///
  /// In en, this message translates to:
  /// **'That file isn\'t a WAV. Only chatterbox clones from other formats; qwen3-tts, IndexTTS, VibeVoice, F5-TTS and the rest need a WAV and will refuse this clip. Record one here, or convert it to mono 16/24 kHz WAV first.'**
  String get voiceCloneNonWavWarning;

  /// No description provided for @voiceCloneRefTextHeading.
  ///
  /// In en, this message translates to:
  /// **'What was said in the clip?'**
  String get voiceCloneRefTextHeading;

  /// No description provided for @voiceCloneRefTextHelp.
  ///
  /// In en, this message translates to:
  /// **'Qwen3-TTS Base and CosyVoice3 refuse to clone without a verbatim transcript of the clip, and indextts / vibevoice use it for alignment. chatterbox and F5-TTS clone from audio alone. When in doubt, fill it in — an accurate transcript never hurts.'**
  String get voiceCloneRefTextHelp;

  /// No description provided for @voiceCloneRefTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference transcript'**
  String get voiceCloneRefTextLabel;

  /// No description provided for @voiceCloneRefTextHint.
  ///
  /// In en, this message translates to:
  /// **'Type what was said in the reference clip…'**
  String get voiceCloneRefTextHint;

  /// No description provided for @voiceCloneHandoffHeading.
  ///
  /// In en, this message translates to:
  /// **'Ready to synthesize'**
  String get voiceCloneHandoffHeading;

  /// No description provided for @voiceCloneHandoffHelp.
  ///
  /// In en, this message translates to:
  /// **'We\'ll open the Synthesize screen with the clip and reference text pre-populated. Pick a clone-capable model (chatterbox, indextts, qwen3-tts Base, vibevoice-1.5b), type the text you want spoken, and hit Synthesize.'**
  String get voiceCloneHandoffHelp;

  /// No description provided for @voiceCloneHandoffModelHint.
  ///
  /// In en, this message translates to:
  /// **'Tip: chatterbox / F5-TTS clone from audio alone; qwen3-tts Base and CosyVoice3 require the reference transcript, and indextts / vibevoice use it when given.'**
  String get voiceCloneHandoffModelHint;

  /// No description provided for @voiceCloneSummaryReference.
  ///
  /// In en, this message translates to:
  /// **'Reference clip'**
  String get voiceCloneSummaryReference;

  /// No description provided for @voiceCloneSummaryRefText.
  ///
  /// In en, this message translates to:
  /// **'Reference text'**
  String get voiceCloneSummaryRefText;

  /// No description provided for @voiceCloneSummaryRefTextEmpty.
  ///
  /// In en, this message translates to:
  /// **'(none — audio-only clone)'**
  String get voiceCloneSummaryRefTextEmpty;

  /// No description provided for @voiceCloneBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get voiceCloneBack;

  /// No description provided for @voiceCloneNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get voiceCloneNext;

  /// No description provided for @voiceCloneConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice Rights Attestation'**
  String get voiceCloneConsentTitle;

  /// No description provided for @voiceCloneConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Voice cloning creates a synthetic replica of the voice in your reference audio. Under the EU AI Act (Art. 50) and GDPR (Art. 9), you must have explicit consent from the voice owner, or the voice must be your own. Misuse of voice cloning for impersonation is prohibited.'**
  String get voiceCloneConsentBody;

  /// No description provided for @voiceCloneConsentCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I confirm that I have the rights to clone this voice (it is my own voice, or I have explicit consent from the voice owner)'**
  String get voiceCloneConsentCheckbox;

  /// No description provided for @voiceCloneFinish.
  ///
  /// In en, this message translates to:
  /// **'Open in Synthesize'**
  String get voiceCloneFinish;

  /// No description provided for @synthTitle.
  ///
  /// In en, this message translates to:
  /// **'Synthesize'**
  String get synthTitle;

  /// No description provided for @synthModelLabel.
  ///
  /// In en, this message translates to:
  /// **'TTS model'**
  String get synthModelLabel;

  /// No description provided for @synthVoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice / voicepack'**
  String get synthVoiceLabel;

  /// No description provided for @synthCodecLabel.
  ///
  /// In en, this message translates to:
  /// **'Codec / tokenizer'**
  String get synthCodecLabel;

  /// No description provided for @synthTextHint.
  ///
  /// In en, this message translates to:
  /// **'Type text to synthesise…'**
  String get synthTextHint;

  /// No description provided for @synthDiaTextHint.
  ///
  /// In en, this message translates to:
  /// **'[S1] Hello, how are you? [S2] I\'m doing great, thanks!'**
  String get synthDiaTextHint;

  /// No description provided for @synthDiaHelper.
  ///
  /// In en, this message translates to:
  /// **'Dia uses [S1] and [S2] tags to mark different speakers in dialogue. Use 100+ character prompts for best results.'**
  String get synthDiaHelper;

  /// No description provided for @synthS2sToggle.
  ///
  /// In en, this message translates to:
  /// **'Speech-to-Speech mode'**
  String get synthS2sToggle;

  /// No description provided for @synthS2sHelper.
  ///
  /// In en, this message translates to:
  /// **'Transform audio input through the model instead of synthesizing from text. Requires LFM2-Audio or Mini-Omni2.'**
  String get synthS2sHelper;

  /// No description provided for @synthS2sPickAudio.
  ///
  /// In en, this message translates to:
  /// **'No audio file selected'**
  String get synthS2sPickAudio;

  /// No description provided for @synthS2sBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get synthS2sBrowse;

  /// No description provided for @synthRunButton.
  ///
  /// In en, this message translates to:
  /// **'Synthesize'**
  String get synthRunButton;

  /// No description provided for @synthVoiceReferenceRequired.
  ///
  /// In en, this message translates to:
  /// **'This model requires a voice reference — download a voice pack or use the voice clone wizard.'**
  String get synthVoiceReferenceRequired;

  /// No description provided for @synthNoAudioProduced.
  ///
  /// In en, this message translates to:
  /// **'no audio produced — try a different model or quantisation (q8_0 recommended)'**
  String get synthNoAudioProduced;

  /// No description provided for @synthS2sLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load input audio'**
  String get synthS2sLoadFailed;

  /// No description provided for @synthS2sNoAudio.
  ///
  /// In en, this message translates to:
  /// **'S2S produced no audio'**
  String get synthS2sNoAudio;

  /// No description provided for @synthS2sError.
  ///
  /// In en, this message translates to:
  /// **'S2S error: {error}'**
  String synthS2sError(String error);

  /// No description provided for @synthProvenanceNotMarked.
  ///
  /// In en, this message translates to:
  /// **'Last output could NOT be watermarked (too short or near-silent). It carries only container metadata, which is lost on re-encoding — EU AI Act Art. 50(2).'**
  String get synthProvenanceNotMarked;

  /// No description provided for @synthProvenanceMarked.
  ///
  /// In en, this message translates to:
  /// **'AI provenance: watermark + C2PA manifest + WAV/ID3 metadata embedded automatically'**
  String get synthProvenanceMarked;

  /// No description provided for @synthProvenanceClonedSuffix.
  ///
  /// In en, this message translates to:
  /// **'. Cloned voice — an audible beep disclaimer is prepended (EU AI Act Art. 50(4))'**
  String get synthProvenanceClonedSuffix;

  /// No description provided for @synthSpeakersAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} speakers available (0-indexed)'**
  String synthSpeakersAvailable(int count);

  /// No description provided for @synthSpeakerIndexed.
  ///
  /// In en, this message translates to:
  /// **'Speaker {index}'**
  String synthSpeakerIndexed(int index);

  /// No description provided for @synthPlayButton.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get synthPlayButton;

  /// No description provided for @synthStopButton.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get synthStopButton;

  /// No description provided for @synthShareButton.
  ///
  /// In en, this message translates to:
  /// **'Save / share WAV'**
  String get synthShareButton;

  /// No description provided for @synthNoTtsModelsDownloaded.
  ///
  /// In en, this message translates to:
  /// **'No TTS models downloaded yet. Open Models → Models tab → switch to \"TTS\" to fetch one.'**
  String get synthNoTtsModelsDownloaded;

  /// No description provided for @synthOpenModelManagement.
  ///
  /// In en, this message translates to:
  /// **'Open Model Management'**
  String get synthOpenModelManagement;

  /// No description provided for @defaultModelNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Default model \"{modelId}\" isn\'t downloaded yet.'**
  String defaultModelNotDownloaded(String modelId);

  /// Shown at first launch / before the user has downloaded any model. Replaces defaultModelNotDownloaded when there is literally nothing to load.
  ///
  /// In en, this message translates to:
  /// **'No transcription model is downloaded yet — open Models to grab one.'**
  String get noModelsDownloadedYet;

  /// No description provided for @transcribeVerifyWatermark.
  ///
  /// In en, this message translates to:
  /// **'Verify watermark'**
  String get transcribeVerifyWatermark;

  /// No description provided for @transcribeDropOverlay.
  ///
  /// In en, this message translates to:
  /// **'Drop audio file to transcribe'**
  String get transcribeDropOverlay;

  /// No description provided for @transcribeNoModelsMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No models match this filter.'**
  String get transcribeNoModelsMatchFilter;

  /// No description provided for @transcribeNoteTitleDated.
  ///
  /// In en, this message translates to:
  /// **'Transcription {date}'**
  String transcribeNoteTitleDated(String date);

  /// No description provided for @transcribeFasterThanRealtime.
  ///
  /// In en, this message translates to:
  /// **'faster than real-time'**
  String get transcribeFasterThanRealtime;

  /// No description provided for @transcribeSlowerThanRealtime.
  ///
  /// In en, this message translates to:
  /// **'slower than real-time'**
  String get transcribeSlowerThanRealtime;

  /// No description provided for @transcribeEngineInitFailed.
  ///
  /// In en, this message translates to:
  /// **'Engine init failed: {error}'**
  String transcribeEngineInitFailed(String error);

  /// No description provided for @transcribeStoppedByUser.
  ///
  /// In en, this message translates to:
  /// **'Transcription stopped by user'**
  String get transcribeStoppedByUser;

  /// No description provided for @transcribeModelLoadFailedNamed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load model {name}: {error}'**
  String transcribeModelLoadFailedNamed(String name, String error);

  /// No description provided for @watermarkSelectedAudio.
  ///
  /// In en, this message translates to:
  /// **'Selected audio'**
  String get watermarkSelectedAudio;

  /// No description provided for @watermarkTitleDetected.
  ///
  /// In en, this message translates to:
  /// **'Watermark Detected'**
  String get watermarkTitleDetected;

  /// No description provided for @watermarkTitlePossiblyAi.
  ///
  /// In en, this message translates to:
  /// **'Possibly AI-Generated'**
  String get watermarkTitlePossiblyAi;

  /// No description provided for @watermarkTitleNoMarkers.
  ///
  /// In en, this message translates to:
  /// **'No AI Markers Found'**
  String get watermarkTitleNoMarkers;

  /// No description provided for @watermarkSynthetic.
  ///
  /// In en, this message translates to:
  /// **'synthetic'**
  String get watermarkSynthetic;

  /// No description provided for @watermarkNotSynthetic.
  ///
  /// In en, this message translates to:
  /// **'not synthetic'**
  String get watermarkNotSynthetic;

  /// No description provided for @watermarkCwPresent.
  ///
  /// In en, this message translates to:
  /// **'CrisperWeaver watermark: {kind}, {timestamp}'**
  String watermarkCwPresent(String kind, String timestamp);

  /// No description provided for @watermarkCwAbsent.
  ///
  /// In en, this message translates to:
  /// **'No CrisperWeaver watermark'**
  String get watermarkCwAbsent;

  /// No description provided for @watermarkSpreadPresent.
  ///
  /// In en, this message translates to:
  /// **'Spread-spectrum watermark: {percent}% confidence'**
  String watermarkSpreadPresent(String percent);

  /// No description provided for @watermarkSpreadAbsent.
  ///
  /// In en, this message translates to:
  /// **'No spread-spectrum watermark ({percent}%)'**
  String watermarkSpreadAbsent(String percent);

  /// No description provided for @watermarkC2paPresentFallback.
  ///
  /// In en, this message translates to:
  /// **'present'**
  String get watermarkC2paPresentFallback;

  /// No description provided for @watermarkC2paUnsigned.
  ///
  /// In en, this message translates to:
  /// **'C2PA manifest: {generator} (unsigned JSON-LD)'**
  String watermarkC2paUnsigned(String generator);

  /// No description provided for @watermarkC2paSigned.
  ///
  /// In en, this message translates to:
  /// **'C2PA manifest: COSE-signed (cryptographic)'**
  String get watermarkC2paSigned;

  /// No description provided for @watermarkC2paAbsent.
  ///
  /// In en, this message translates to:
  /// **'No C2PA manifest'**
  String get watermarkC2paAbsent;

  /// No description provided for @watermarkHeuristic.
  ///
  /// In en, this message translates to:
  /// **'Heuristic: {percent}% AI likelihood'**
  String watermarkHeuristic(String percent);

  /// No description provided for @watermarkCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Watermark check failed: {error}'**
  String watermarkCheckFailed(String error);

  /// Shown when the OS returns a content:// URI we can't resolve to a real path (typical for Google Drive / OneDrive / Files that haven't been synced).
  ///
  /// In en, this message translates to:
  /// **'This file lives in cloud storage and can\'t be opened directly. Please copy it to local storage (Downloads / Files on this device) and try again.'**
  String get filePickerCloudFileUnsupported;

  /// No description provided for @filePickerFailed.
  ///
  /// In en, this message translates to:
  /// **'File picker failed: {error}'**
  String filePickerFailed(String error);

  /// No description provided for @openModels.
  ///
  /// In en, this message translates to:
  /// **'Open Models'**
  String get openModels;

  /// No description provided for @synthMissingDependency.
  ///
  /// In en, this message translates to:
  /// **'Missing required companion file: {name}'**
  String synthMissingDependency(String name);

  /// No description provided for @synthBackendUnsupported.
  ///
  /// In en, this message translates to:
  /// **'{backend} synthesis isn\'t available in this build yet. This voice will work once an updated engine ships.'**
  String synthBackendUnsupported(String backend);

  /// No description provided for @synthSpeakerLabel.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get synthSpeakerLabel;

  /// No description provided for @synthSpeakerHelper.
  ///
  /// In en, this message translates to:
  /// **'This voice has built-in speakers — pick one.'**
  String get synthSpeakerHelper;

  /// No description provided for @synthPreviewVoice.
  ///
  /// In en, this message translates to:
  /// **'Preview voice'**
  String get synthPreviewVoice;

  /// No description provided for @synthPreviewSample.
  ///
  /// In en, this message translates to:
  /// **'Hello, this is a voice preview.'**
  String get synthPreviewSample;

  /// No description provided for @advancedVadBackend.
  ///
  /// In en, this message translates to:
  /// **'VAD backend'**
  String get advancedVadBackend;

  /// No description provided for @advancedVadBackendHelper.
  ///
  /// In en, this message translates to:
  /// **'Silero is bundled (~885 KB). FireRed / MarbleNet / Whisper-VAD need a Model Management download; missing files fall back to Silero.'**
  String get advancedVadBackendHelper;

  /// No description provided for @advancedVadBackendSilero.
  ///
  /// In en, this message translates to:
  /// **'Silero (bundled, default)'**
  String get advancedVadBackendSilero;

  /// No description provided for @advancedVadBackendFirered.
  ///
  /// In en, this message translates to:
  /// **'FireRedVAD (F1 97.57%, ~3 MB)'**
  String get advancedVadBackendFirered;

  /// No description provided for @advancedVadBackendMarblenet.
  ///
  /// In en, this message translates to:
  /// **'MarbleNet (small, multilingual)'**
  String get advancedVadBackendMarblenet;

  /// No description provided for @advancedVadBackendWhisperEncDec.
  ///
  /// In en, this message translates to:
  /// **'Whisper-VAD-EncDec (experimental EN)'**
  String get advancedVadBackendWhisperEncDec;

  /// No description provided for @advancedVadThreshold.
  ///
  /// In en, this message translates to:
  /// **'VAD threshold: {value}'**
  String advancedVadThreshold(String value);

  /// No description provided for @advancedVadThresholdHelper.
  ///
  /// In en, this message translates to:
  /// **'Higher = fewer / shorter speech regions detected. CrispASR default is 0.50.'**
  String get advancedVadThresholdHelper;

  /// No description provided for @advancedVadMinSpeech.
  ///
  /// In en, this message translates to:
  /// **'Min. speech duration: {ms} ms'**
  String advancedVadMinSpeech(int ms);

  /// No description provided for @advancedVadMinSpeechHelper.
  ///
  /// In en, this message translates to:
  /// **'Shortest voiced run kept as a speech segment.'**
  String get advancedVadMinSpeechHelper;

  /// No description provided for @advancedVadMinSilence.
  ///
  /// In en, this message translates to:
  /// **'Min. silence duration: {ms} ms'**
  String advancedVadMinSilence(int ms);

  /// No description provided for @advancedVadMinSilenceHelper.
  ///
  /// In en, this message translates to:
  /// **'Shortest silence that splits one segment from the next.'**
  String get advancedVadMinSilenceHelper;

  /// No description provided for @advancedVadSpeechPad.
  ///
  /// In en, this message translates to:
  /// **'Speech padding: {ms} ms'**
  String advancedVadSpeechPad(int ms);

  /// No description provided for @advancedVadSpeechPadHelper.
  ///
  /// In en, this message translates to:
  /// **'Extra context added on each side of every speech segment.'**
  String get advancedVadSpeechPadHelper;

  /// No description provided for @advancedLidMethod.
  ///
  /// In en, this message translates to:
  /// **'Language detection method'**
  String get advancedLidMethod;

  /// No description provided for @advancedLidMethodHelper.
  ///
  /// In en, this message translates to:
  /// **'Used when the model lacks native LID and you picked Auto. Whisper reuses any multilingual ggml-*.bin; Silero / Firered / Ecapa each need their own GGUF.'**
  String get advancedLidMethodHelper;

  /// No description provided for @advancedLidMethodWhisper.
  ///
  /// In en, this message translates to:
  /// **'Whisper encoder (reuses an existing model)'**
  String get advancedLidMethodWhisper;

  /// No description provided for @advancedLidMethodSilero.
  ///
  /// In en, this message translates to:
  /// **'Silero (95 languages, ~16 MB GGUF)'**
  String get advancedLidMethodSilero;

  /// No description provided for @advancedLidMethodFirered.
  ///
  /// In en, this message translates to:
  /// **'FireRed (120 languages, ~300 MB GGUF)'**
  String get advancedLidMethodFirered;

  /// No description provided for @advancedLidMethodEcapa.
  ///
  /// In en, this message translates to:
  /// **'ECAPA-TDNN (107 languages, ~42 MB GGUF)'**
  String get advancedLidMethodEcapa;

  /// No description provided for @advancedAlignerModel.
  ///
  /// In en, this message translates to:
  /// **'Word-timing aligner'**
  String get advancedAlignerModel;

  /// No description provided for @advancedAlignerModelAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (best available)'**
  String get advancedAlignerModelAuto;

  /// No description provided for @advancedAlignerModelHelper.
  ///
  /// In en, this message translates to:
  /// **'Adds word-level timestamps when the transcription model does not emit them itself. Auto prefers a Wav2Vec2 model matching the language, otherwise the Canary CTC aligner.'**
  String get advancedAlignerModelHelper;

  /// No description provided for @advancedGrammarTitle.
  ///
  /// In en, this message translates to:
  /// **'GBNF grammar (Whisper only)'**
  String get advancedGrammarTitle;

  /// No description provided for @advancedGrammarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Force a structured output shape (JSON / SKU / phone numbers / …). Empty = no constraint.'**
  String get advancedGrammarSubtitle;

  /// No description provided for @advancedGrammarSubtitleActive.
  ///
  /// In en, this message translates to:
  /// **'Grammar active — output will be constrained to this GBNF.'**
  String get advancedGrammarSubtitleActive;

  /// No description provided for @advancedGrammarTextLabel.
  ///
  /// In en, this message translates to:
  /// **'GBNF source'**
  String get advancedGrammarTextLabel;

  /// No description provided for @advancedGrammarTextHelper.
  ///
  /// In en, this message translates to:
  /// **'GBNF rules restricting what the decoder may output. Leave empty for normal transcription; invalid rules stop the run with an error.'**
  String get advancedGrammarTextHelper;

  /// No description provided for @advancedGrammarRootRule.
  ///
  /// In en, this message translates to:
  /// **'Root rule'**
  String get advancedGrammarRootRule;

  /// No description provided for @advancedGrammarRootRuleHelper.
  ///
  /// In en, this message translates to:
  /// **'Symbol name to start parsing from. The GBNF convention is \"root\".'**
  String get advancedGrammarRootRuleHelper;

  /// No description provided for @advancedGrammarPenalty.
  ///
  /// In en, this message translates to:
  /// **'Grammar penalty: {value}'**
  String advancedGrammarPenalty(String value);

  /// No description provided for @advancedGrammarPenaltyHelper.
  ///
  /// In en, this message translates to:
  /// **'Higher = harder constraint, lower = softer suggestion. Upstream default is 100; useful range is 50..200.'**
  String get advancedGrammarPenaltyHelper;

  /// No description provided for @advancedGrammarStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict grammar'**
  String get advancedGrammarStrict;

  /// No description provided for @advancedGrammarStrictHelper.
  ///
  /// In en, this message translates to:
  /// **'Don\'t stop until the grammar is complete, so a phrase is never cut off (\"knight to f\" instead of \"knight to f3\").'**
  String get advancedGrammarStrictHelper;

  /// No description provided for @advancedTranscribeWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Transcribe window (offset + duration)'**
  String get advancedTranscribeWindowTitle;

  /// No description provided for @advancedTranscribeWindowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Process only a [start, start+duration) slice of the audio. Empty / 0 = transcribe the whole file (default).'**
  String get advancedTranscribeWindowSubtitle;

  /// No description provided for @advancedTranscribeWindowSubtitleActive.
  ///
  /// In en, this message translates to:
  /// **'Active: {start}s..{end}s of the file. Timestamps remain absolute on output.'**
  String advancedTranscribeWindowSubtitleActive(String start, String end);

  /// No description provided for @advancedTranscribeWindowEndOfFile.
  ///
  /// In en, this message translates to:
  /// **'end-of-file'**
  String get advancedTranscribeWindowEndOfFile;

  /// No description provided for @advancedTranscribeWindowStart.
  ///
  /// In en, this message translates to:
  /// **'Start (seconds)'**
  String get advancedTranscribeWindowStart;

  /// No description provided for @advancedTranscribeWindowStartHelper.
  ///
  /// In en, this message translates to:
  /// **'Offset into the file. 0 = start.'**
  String get advancedTranscribeWindowStartHelper;

  /// No description provided for @advancedTranscribeWindowDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration (seconds)'**
  String get advancedTranscribeWindowDuration;

  /// No description provided for @advancedTranscribeWindowDurationHelper.
  ///
  /// In en, this message translates to:
  /// **'0 = transcribe until end-of-file.'**
  String get advancedTranscribeWindowDurationHelper;

  /// No description provided for @advancedFallbackThresholdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Whisper decoder fallbacks'**
  String get advancedFallbackThresholdsTitle;

  /// No description provided for @advancedFallbackThresholdsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tune when the decoder retries at a higher temperature or treats audio as silence. Defaults match stock whisper.cpp.'**
  String get advancedFallbackThresholdsSubtitle;

  /// No description provided for @advancedFallbackThresholdsSubtitleActive.
  ///
  /// In en, this message translates to:
  /// **'Custom thresholds active — defaults are 2.4 / -1.0 / 0.6 / 0.2.'**
  String get advancedFallbackThresholdsSubtitleActive;

  /// No description provided for @advancedFallbackThresholdsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get advancedFallbackThresholdsReset;

  /// No description provided for @advancedEntropyThold.
  ///
  /// In en, this message translates to:
  /// **'Entropy threshold: {value}'**
  String advancedEntropyThold(String value);

  /// No description provided for @advancedEntropyTholdHelper.
  ///
  /// In en, this message translates to:
  /// **'Per-token entropy that triggers a fallback pass. Default 2.4. Lower = stricter (more retries on hard audio); raise to suppress excessive retries.'**
  String get advancedEntropyTholdHelper;

  /// No description provided for @advancedLogprobThold.
  ///
  /// In en, this message translates to:
  /// **'Logprob threshold: {value}'**
  String advancedLogprobThold(String value);

  /// No description provided for @advancedLogprobTholdHelper.
  ///
  /// In en, this message translates to:
  /// **'Average log-probability cutoff that triggers a fallback pass. Default -1.0. More negative = more tolerant of noisy decoding.'**
  String get advancedLogprobTholdHelper;

  /// No description provided for @advancedNoSpeechThold.
  ///
  /// In en, this message translates to:
  /// **'No-speech threshold: {value}'**
  String advancedNoSpeechThold(String value);

  /// No description provided for @advancedNoSpeechTholdHelper.
  ///
  /// In en, this message translates to:
  /// **'Silence detector cutoff. Default 0.6. Higher = less aggressive silence gating (keeps faint speech).'**
  String get advancedNoSpeechTholdHelper;

  /// No description provided for @advancedTemperatureInc.
  ///
  /// In en, this message translates to:
  /// **'Temperature increment: {value}'**
  String advancedTemperatureInc(String value);

  /// No description provided for @advancedTemperatureIncDisabled.
  ///
  /// In en, this message translates to:
  /// **'Temperature increment: 0 (fallback disabled)'**
  String get advancedTemperatureIncDisabled;

  /// No description provided for @advancedTemperatureIncHelper.
  ///
  /// In en, this message translates to:
  /// **'Temperature step per fallback pass. Default 0.2. Set to 0 to disable the fallback loop entirely (= the CLI\'s --no-fallback).'**
  String get advancedTemperatureIncHelper;

  /// No description provided for @advancedWhisperDecodeExtrasTitle.
  ///
  /// In en, this message translates to:
  /// **'Whisper text suppression'**
  String get advancedWhisperDecodeExtrasTitle;

  /// No description provided for @advancedWhisperDecodeExtrasSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Drop non-speech markers, suppress regex-matched tokens, or repeat the initial prompt on every decode window.'**
  String get advancedWhisperDecodeExtrasSubtitle;

  /// No description provided for @advancedWhisperDecodeExtrasSubtitleActive.
  ///
  /// In en, this message translates to:
  /// **'Custom suppression active — defaults are: keep all tokens / no regex / single-window prompt.'**
  String get advancedWhisperDecodeExtrasSubtitleActive;

  /// No description provided for @advancedSuppressNonSpeechTokens.
  ///
  /// In en, this message translates to:
  /// **'Drop non-speech tokens'**
  String get advancedSuppressNonSpeechTokens;

  /// No description provided for @advancedSuppressNonSpeechTokensHelper.
  ///
  /// In en, this message translates to:
  /// **'Strip [LAUGHTER] / [MUSIC] / [NOISE] markers whisper emits on top of the spoken words. Off by default.'**
  String get advancedSuppressNonSpeechTokensHelper;

  /// No description provided for @advancedSuppressTokensRegex.
  ///
  /// In en, this message translates to:
  /// **'Suppress regex (Posix)'**
  String get advancedSuppressTokensRegex;

  /// No description provided for @advancedSuppressTokensRegexHelper.
  ///
  /// In en, this message translates to:
  /// **'Tokens whose text matches this regex get dropped during decoding. Empty disables. Useful for purging hallucinated tokens or speaker-tag patterns.'**
  String get advancedSuppressTokensRegexHelper;

  /// No description provided for @advancedCarryInitialPrompt.
  ///
  /// In en, this message translates to:
  /// **'Carry initial prompt to every window'**
  String get advancedCarryInitialPrompt;

  /// No description provided for @advancedCarryInitialPromptHelper.
  ///
  /// In en, this message translates to:
  /// **'Repeat the initial prompt at the start of every decode window (not just the first). Strengthens vocabulary biasing on long audio at the cost of weakening previous-context conditioning.'**
  String get advancedCarryInitialPromptHelper;

  /// No description provided for @advancedEnhanceAudio.
  ///
  /// In en, this message translates to:
  /// **'Enhance audio (noise reduction)'**
  String get advancedEnhanceAudio;

  /// No description provided for @advancedEnhanceAudioHelper.
  ///
  /// In en, this message translates to:
  /// **'Runs an RNNoise pre-step on the audio before transcription. Reduces HVAC / fan / keyboard noise. Costs ~1× realtime on CPU; off by default.'**
  String get advancedEnhanceAudioHelper;

  /// No description provided for @settingsLocalLlmCatalogueTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested chat models'**
  String get settingsLocalLlmCatalogueTitle;

  /// No description provided for @settingsLocalLlmCatalogueHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap a downloaded model to select it. Tap an undownloaded model to open Model Management and download it.'**
  String get settingsLocalLlmCatalogueHelp;

  /// No description provided for @settingsLocalLlmCatalogueManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get settingsLocalLlmCatalogueManage;

  /// No description provided for @settingsLocalLlmCatalogueDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded · {size}'**
  String settingsLocalLlmCatalogueDownloaded(String size);

  /// No description provided for @settingsLocalLlmCatalogueNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded · {size}'**
  String settingsLocalLlmCatalogueNotDownloaded(String size);

  /// No description provided for @settingsLocalLlmCatalogueDownload.
  ///
  /// In en, this message translates to:
  /// **'DOWNLOAD'**
  String get settingsLocalLlmCatalogueDownload;

  /// No description provided for @modelsKindFilterChatLlm.
  ///
  /// In en, this message translates to:
  /// **'Chat LLM'**
  String get modelsKindFilterChatLlm;

  /// No description provided for @advancedDiarizeMethod.
  ///
  /// In en, this message translates to:
  /// **'Diarisation method'**
  String get advancedDiarizeMethod;

  /// No description provided for @advancedDiarizeMethodHelper.
  ///
  /// In en, this message translates to:
  /// **'Only takes effect when diarisation is enabled. vad-turns is mono-friendly; pyannote requires its segmentation GGUF; energy / xcorr need stereo audio.'**
  String get advancedDiarizeMethodHelper;

  /// No description provided for @advancedDiarizeVadTurns.
  ///
  /// In en, this message translates to:
  /// **'VAD turns (mono, no extra model)'**
  String get advancedDiarizeVadTurns;

  /// No description provided for @advancedDiarizePyannote.
  ///
  /// In en, this message translates to:
  /// **'Pyannote v3 (ML, needs GGUF)'**
  String get advancedDiarizePyannote;

  /// No description provided for @advancedDiarizeEnergy.
  ///
  /// In en, this message translates to:
  /// **'Stereo L/R energy'**
  String get advancedDiarizeEnergy;

  /// No description provided for @advancedDiarizeXcorr.
  ///
  /// In en, this message translates to:
  /// **'Stereo cross-correlation'**
  String get advancedDiarizeXcorr;

  /// No description provided for @advancedDiarizeFoxnose.
  ///
  /// In en, this message translates to:
  /// **'FoxNose (WeSpeaker embeddings, needs GGUF)'**
  String get advancedDiarizeFoxnose;

  /// No description provided for @advancedDiarizeSortformer.
  ///
  /// In en, this message translates to:
  /// **'Sortformer (NVIDIA Nemotron, needs GGUF)'**
  String get advancedDiarizeSortformer;

  /// No description provided for @advancedSpeakerRecognition.
  ///
  /// In en, this message translates to:
  /// **'Identify enrolled speakers'**
  String get advancedSpeakerRecognition;

  /// No description provided for @advancedSpeakerRecognitionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'After diarisation, match each speaker cluster against the on-device speaker DB (Settings → Speakers) and replace \'Speaker N\' with the enrolled name when confident. Requires the TitaNet GGUF.'**
  String get advancedSpeakerRecognitionSubtitle;

  /// No description provided for @advancedTdrz.
  ///
  /// In en, this message translates to:
  /// **'Tinydiarize speaker turns (Whisper only)'**
  String get advancedTdrz;

  /// No description provided for @advancedTdrzSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Insert [SPEAKER_TURN] markers via a Whisper .en.tdrz finetune. No-op on session backends.'**
  String get advancedTdrzSubtitle;

  /// No description provided for @advancedTokenTimestamps.
  ///
  /// In en, this message translates to:
  /// **'Token-level timestamps'**
  String get advancedTokenTimestamps;

  /// No description provided for @advancedTokenTimestampsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'DTW-aligned per-token timing. Slower than word timestamps; useful for fine-grained subtitle tooling.'**
  String get advancedTokenTimestampsSubtitle;

  /// No description provided for @advancedAltN.
  ///
  /// In en, this message translates to:
  /// **'Alternative candidates per word (Whisper only)'**
  String get advancedAltN;

  /// No description provided for @advancedAltNLabel.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Off} other{Top {n}}}'**
  String advancedAltNLabel(int n);

  /// No description provided for @advancedAltNSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Capture the top-N runner-up tokens at each Whisper greedy step. Lets you tap an ambiguous word in the transcript editor and pick a competing candidate (kubectl / cubicle / …). 0 = off (default). Best with greedy decoding — beam search not supported. Pre-0.5.13 dylibs silently ignore.'**
  String get advancedAltNSubtitle;

  /// No description provided for @advancedPuncFamily.
  ///
  /// In en, this message translates to:
  /// **'Punctuation model'**
  String get advancedPuncFamily;

  /// No description provided for @advancedPuncFamilyHelper.
  ///
  /// In en, this message translates to:
  /// **'PCS is all-in-one (punct + truecase + SBD, 47 langs). FireRedPunc and fullstop-punc chain with the truecaser.'**
  String get advancedPuncFamilyHelper;

  /// No description provided for @advancedPuncFamilyPcs.
  ///
  /// In en, this message translates to:
  /// **'PCS (47 languages, all-in-one)'**
  String get advancedPuncFamilyPcs;

  /// No description provided for @advancedPuncFamilyFirered.
  ///
  /// In en, this message translates to:
  /// **'FireRedPunc (Chinese + English)'**
  String get advancedPuncFamilyFirered;

  /// No description provided for @advancedPuncFamilyFullstop.
  ///
  /// In en, this message translates to:
  /// **'Fullstop-punc multilang (EN/DE/FR/IT)'**
  String get advancedPuncFamilyFullstop;

  /// No description provided for @transcriptionSaveAsCsv.
  ///
  /// In en, this message translates to:
  /// **'Save as CSV'**
  String get transcriptionSaveAsCsv;

  /// No description provided for @transcriptionSaveAsLrc.
  ///
  /// In en, this message translates to:
  /// **'Save as LRC (lyrics)'**
  String get transcriptionSaveAsLrc;

  /// No description provided for @transcriptionSaveAsWts.
  ///
  /// In en, this message translates to:
  /// **'Save as WTS (debug)'**
  String get transcriptionSaveAsWts;

  /// No description provided for @transcriptionSaveAsMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Save as Markdown'**
  String get transcriptionSaveAsMarkdown;

  /// No description provided for @transcriptionShareAudioAndTranscript.
  ///
  /// In en, this message translates to:
  /// **'Share audio + transcript'**
  String get transcriptionShareAudioAndTranscript;

  /// No description provided for @transcriptionShareAudioAndTranscriptHelp.
  ///
  /// In en, this message translates to:
  /// **'Sends the audio file and the SRT transcript as a single share — useful for archiving or handing off to a colleague.'**
  String get transcriptionShareAudioAndTranscriptHelp;

  /// No description provided for @transcriptionShareAudioMissing.
  ///
  /// In en, this message translates to:
  /// **'Select an audio file first to share both together.'**
  String get transcriptionShareAudioMissing;

  /// No description provided for @synthAdvancedSection.
  ///
  /// In en, this message translates to:
  /// **'Advanced synthesis'**
  String get synthAdvancedSection;

  /// No description provided for @synthRefText.
  ///
  /// In en, this message translates to:
  /// **'Reference transcript (voice cloning)'**
  String get synthRefText;

  /// No description provided for @synthRefTextHelper.
  ///
  /// In en, this message translates to:
  /// **'Required when pairing a WAV voice with qwen3-tts Base or vibevoice-1.5b for runtime cloning. Empty for baked GGUF voices.'**
  String get synthRefTextHelper;

  /// No description provided for @synthInstruct.
  ///
  /// In en, this message translates to:
  /// **'Voice description (VoiceDesign / Parler-TTS)'**
  String get synthInstruct;

  /// No description provided for @synthInstructHelper.
  ///
  /// In en, this message translates to:
  /// **'Natural-language description of the desired voice (\"warm female narrator, slight British accent\"). Used by qwen3-tts VoiceDesign and Parler-TTS; ignored on other backends.'**
  String get synthInstructHelper;

  /// No description provided for @synthTrimSilence.
  ///
  /// In en, this message translates to:
  /// **'Trim silence'**
  String get synthTrimSilence;

  /// No description provided for @synthTrimSilenceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Strip leading and trailing silence below -72 dBFS from the synthesised PCM.'**
  String get synthTrimSilenceSubtitle;

  /// No description provided for @synthSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed: {value}×'**
  String synthSpeed(String value);

  /// No description provided for @synthSpeedHelper.
  ///
  /// In en, this message translates to:
  /// **'Playback speed multiplier (0.25× – 4.00×). Nearest-neighbour resample; no pitch correction.'**
  String get synthSpeedHelper;

  /// No description provided for @translateTitle.
  ///
  /// In en, this message translates to:
  /// **'Translate text'**
  String get translateTitle;

  /// No description provided for @translateModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation model'**
  String get translateModelLabel;

  /// No description provided for @translateSourceLang.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get translateSourceLang;

  /// No description provided for @translateTargetLang.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get translateTargetLang;

  /// No description provided for @translateSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap source and target'**
  String get translateSwap;

  /// No description provided for @translateInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Source text'**
  String get translateInputLabel;

  /// No description provided for @translateInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type or paste text to translate…'**
  String get translateInputHint;

  /// No description provided for @translateOutputLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translateOutputLabel;

  /// No description provided for @translateRunButton.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translateRunButton;

  /// No description provided for @translateNoModelsDownloaded.
  ///
  /// In en, this message translates to:
  /// **'No translation models downloaded. Open Models, switch to the Translate filter, and fetch one of M2M-100, WMT21 (en→X / X→en), or MADLAD-400.'**
  String get translateNoModelsDownloaded;

  /// No description provided for @translateAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get translateAdvanced;

  /// No description provided for @translateMaxTokens.
  ///
  /// In en, this message translates to:
  /// **'Max output tokens: {n}'**
  String translateMaxTokens(int n);

  /// No description provided for @translateMaxTokensHelper.
  ///
  /// In en, this message translates to:
  /// **'Hard cap on translated-text length. CrispASR\'s default is 200; raise for long passages, lower to keep generation snappy.'**
  String get translateMaxTokensHelper;

  /// No description provided for @advancedPerfHeader.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get advancedPerfHeader;

  /// No description provided for @advancedLidUseGpu.
  ///
  /// In en, this message translates to:
  /// **'LID on GPU'**
  String get advancedLidUseGpu;

  /// No description provided for @advancedLidUseGpuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Route language detection to Metal / CUDA / Vulkan when supported. ASR backends honour their own per-session GPU setup at load time.'**
  String get advancedLidUseGpuSubtitle;

  /// No description provided for @advancedLidFlashAttn.
  ///
  /// In en, this message translates to:
  /// **'LID flash-attention'**
  String get advancedLidFlashAttn;

  /// No description provided for @advancedLidFlashAttnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Faster attention kernel during the LID encoder pass. Disable only if you suspect a flash-attn correctness bug on your build.'**
  String get advancedLidFlashAttnSubtitle;

  /// No description provided for @advancedNThreads.
  ///
  /// In en, this message translates to:
  /// **'CPU threads: {n}'**
  String advancedNThreads(int n);

  /// No description provided for @advancedNThreadsHelper.
  ///
  /// In en, this message translates to:
  /// **'Threads used for LID and other non-decoder passes. Defaults to 4.'**
  String get advancedNThreadsHelper;

  /// No description provided for @synthCustomVoice.
  ///
  /// In en, this message translates to:
  /// **'Custom voice (WAV reference)'**
  String get synthCustomVoice;

  /// No description provided for @synthCustomVoiceHelper.
  ///
  /// In en, this message translates to:
  /// **'Pick a WAV from disk for runtime cloning. Pair with the Reference transcript on qwen3-tts Base / vibevoice-1.5b. Overrides the voicepack dropdown when set.'**
  String get synthCustomVoiceHelper;

  /// No description provided for @synthCustomVoicePick.
  ///
  /// In en, this message translates to:
  /// **'Pick reference WAV…'**
  String get synthCustomVoicePick;

  /// No description provided for @synthCustomVoiceReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace reference WAV…'**
  String get synthCustomVoiceReplace;

  /// No description provided for @synthCustomVoiceClear.
  ///
  /// In en, this message translates to:
  /// **'Clear custom voice'**
  String get synthCustomVoiceClear;

  /// Card above the Synthesize button showing which reference clip the next synthesis will clone from.
  ///
  /// In en, this message translates to:
  /// **'Cloning from {file}'**
  String synthCloneReferenceActive(String file);

  /// No description provided for @synthCloneModelCannotClone.
  ///
  /// In en, this message translates to:
  /// **'{model} can\'t clone a voice from a reference clip — it only takes a downloaded voice pack. Pick a clone-capable model (chatterbox, IndexTTS, Qwen3-TTS Base, VibeVoice 1.5B, F5-TTS) or clear the reference clip.'**
  String synthCloneModelCannotClone(String model);

  /// No description provided for @synthCloneNeedsRefText.
  ///
  /// In en, this message translates to:
  /// **'{model} needs the transcript of the reference clip. Type what is said in it under Advanced → Reference transcript, then synthesize again.'**
  String synthCloneNeedsRefText(String model);

  /// No description provided for @synthCloneNeedsWav.
  ///
  /// In en, this message translates to:
  /// **'{model} can only clone from a WAV reference. Convert the clip to mono 16 or 24 kHz WAV, or record a new one in the voice clone wizard.'**
  String synthCloneNeedsWav(String model);

  /// No description provided for @synthCloneReferenceMissing.
  ///
  /// In en, this message translates to:
  /// **'The reference clip {file} is no longer on disk. Pick it again or record a new one.'**
  String synthCloneReferenceMissing(String file);

  /// Windows-only: the native C API takes a narrow char* path, so a UTF-8 path under e.g. C:\Users\Jörg\ cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'On Windows the audio engine can\'t open a file whose path contains non-English characters. Copy {file} into a plain-ASCII folder (for example C:\\voices\\) and pick it again.'**
  String synthCloneNonAsciiPath(String file);

  /// No description provided for @synthCloneNoCapableModel.
  ///
  /// In en, this message translates to:
  /// **'None of your downloaded TTS models can clone a voice. Download chatterbox, IndexTTS, Qwen3-TTS Base, VibeVoice 1.5B or F5-TTS in Model management first.'**
  String get synthCloneNoCapableModel;

  /// No description provided for @recorderStreamSession.
  ///
  /// In en, this message translates to:
  /// **'Stream (session)'**
  String get recorderStreamSession;

  /// No description provided for @recorderStreamSessionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Live mic transcribe through the active backend\'s streaming arm (kyutai-stt / moonshine-streaming / voxtral4b). Falls back to Whisper sliding-window when the backend has no native stream API.'**
  String get recorderStreamSessionTooltip;

  /// No description provided for @recorderTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio Recorder'**
  String get recorderTitle;

  /// No description provided for @recorderCompleted.
  ///
  /// In en, this message translates to:
  /// **'Recording completed'**
  String get recorderCompleted;

  /// No description provided for @recorderDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration: {duration}'**
  String recorderDurationLabel(String duration);

  /// No description provided for @recorderStopPlayback.
  ///
  /// In en, this message translates to:
  /// **'Stop playback'**
  String get recorderStopPlayback;

  /// No description provided for @recorderPlayRecording.
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get recorderPlayRecording;

  /// No description provided for @recorderStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to start recording: {error}'**
  String recorderStartFailed(String error);

  /// No description provided for @recorderStopFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to stop recording: {error}'**
  String recorderStopFailed(String error);

  /// No description provided for @recorderPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to play recording: {error}'**
  String recorderPlayFailed(String error);

  /// No description provided for @recorderDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete recording: {error}'**
  String recorderDeleteFailed(String error);

  /// No description provided for @streamingNotAvailableForBackend.
  ///
  /// In en, this message translates to:
  /// **'The active backend ({backend}) has no streaming arm. Switch to whisper, kyutai-stt, moonshine-streaming, or voxtral4b.'**
  String streamingNotAvailableForBackend(String backend);

  /// No description provided for @streamingNoModelLoaded.
  ///
  /// In en, this message translates to:
  /// **'No model loaded yet. Pick a model from the dropdown above (it\'ll auto-load if downloaded), or open Model Management to download one first.'**
  String get streamingNoModelLoaded;

  /// No description provided for @transcribeNoSource.
  ///
  /// In en, this message translates to:
  /// **'Please select an audio file, enter a URL, or make a recording.'**
  String get transcribeNoSource;

  /// No description provided for @voiceBakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Bake voice (WAV → GGUF)'**
  String get voiceBakeTitle;

  /// No description provided for @voiceBakeOpenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Bake a Chatterbox voice from a WAV reference'**
  String get voiceBakeOpenTooltip;

  /// No description provided for @voiceBakeIntro.
  ///
  /// In en, this message translates to:
  /// **'Run CrispASR\'s bake-chatterbox-voice-from-wav.py to convert a WAV reference into a baked voicepack GGUF. Requires Python 3 + chatterbox-tts + gguf installed on the system.'**
  String get voiceBakeIntro;

  /// No description provided for @voiceBakeWavLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference WAV'**
  String get voiceBakeWavLabel;

  /// No description provided for @voiceBakeWavPick.
  ///
  /// In en, this message translates to:
  /// **'Pick WAV…'**
  String get voiceBakeWavPick;

  /// No description provided for @voiceBakeOutputName.
  ///
  /// In en, this message translates to:
  /// **'Output filename'**
  String get voiceBakeOutputName;

  /// No description provided for @voiceBakeOutputNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Saved into your models directory next to other voicepacks. Use the .gguf extension.'**
  String get voiceBakeOutputNameHelper;

  /// No description provided for @voiceBakeExaggeration.
  ///
  /// In en, this message translates to:
  /// **'Exaggeration: {value}'**
  String voiceBakeExaggeration(String value);

  /// No description provided for @voiceBakeExaggerationHelper.
  ///
  /// In en, this message translates to:
  /// **'Default emotion-advance scalar (0.0 – 1.0). 0.5 is the upstream default.'**
  String get voiceBakeExaggerationHelper;

  /// No description provided for @voiceBakePythonLabel.
  ///
  /// In en, this message translates to:
  /// **'Python interpreter'**
  String get voiceBakePythonLabel;

  /// No description provided for @voiceBakePythonHelper.
  ///
  /// In en, this message translates to:
  /// **'Defaults to `python3` on PATH. Override if your chatterbox-tts / gguf install lives in a venv.'**
  String get voiceBakePythonHelper;

  /// No description provided for @voiceBakeScriptLabel.
  ///
  /// In en, this message translates to:
  /// **'Bake script path'**
  String get voiceBakeScriptLabel;

  /// No description provided for @voiceBakeScriptHelper.
  ///
  /// In en, this message translates to:
  /// **'Defaults to ../CrispASR/models/bake-chatterbox-voice-from-wav.py. Adjust if your CrispASR checkout is elsewhere.'**
  String get voiceBakeScriptHelper;

  /// No description provided for @voiceBakeRun.
  ///
  /// In en, this message translates to:
  /// **'Bake voice'**
  String get voiceBakeRun;

  /// No description provided for @voiceBakeRunning.
  ///
  /// In en, this message translates to:
  /// **'Baking…'**
  String get voiceBakeRunning;

  /// No description provided for @voiceBakeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Voice baked → {path}'**
  String voiceBakeSuccess(String path);

  /// No description provided for @voiceBakeFailure.
  ///
  /// In en, this message translates to:
  /// **'Bake failed: {error}'**
  String voiceBakeFailure(String error);

  /// No description provided for @voiceBakeMissingInputs.
  ///
  /// In en, this message translates to:
  /// **'Pick a reference WAV and an output filename first.'**
  String get voiceBakeMissingInputs;

  /// No description provided for @advancedAsrUseGpu.
  ///
  /// In en, this message translates to:
  /// **'ASR on GPU'**
  String get advancedAsrUseGpu;

  /// No description provided for @advancedAsrUseGpuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Route ASR session inits to Metal / CUDA / Vulkan when supported. Takes effect on the next model load. Backends without runtime GPU control keep their compile-time default.'**
  String get advancedAsrUseGpuSubtitle;

  /// No description provided for @advancedAsrFlashAttn.
  ///
  /// In en, this message translates to:
  /// **'ASR flash-attention'**
  String get advancedAsrFlashAttn;

  /// No description provided for @advancedAsrFlashAttnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the flash-attention kernel for the ASR compute graph. Honoured by Whisper natively; other backends accept the toggle but their compute graphs aren\'t yet branched on it. Takes effect on the next model load.'**
  String get advancedAsrFlashAttnSubtitle;

  /// No description provided for @advancedAsrNGpuLayers.
  ///
  /// In en, this message translates to:
  /// **'GPU layers (LLM): {n}'**
  String advancedAsrNGpuLayers(int n);

  /// No description provided for @advancedAsrNGpuLayersAuto.
  ///
  /// In en, this message translates to:
  /// **'GPU layers (LLM): auto (max)'**
  String get advancedAsrNGpuLayersAuto;

  /// No description provided for @advancedAsrNGpuLayersHelper.
  ///
  /// In en, this message translates to:
  /// **'Cap on GPU-offloaded transformer layers for LLM-based backends (orpheus / voxtral / qwen3 / granite / chatterbox). 0 = run LLM on CPU; 1+ = explicit bound; auto = as many as fit. Takes effect on the next model load.'**
  String get advancedAsrNGpuLayersHelper;

  /// No description provided for @settingsServerSection.
  ///
  /// In en, this message translates to:
  /// **'Local HTTP server (OpenAI-compatible)'**
  String get settingsServerSection;

  /// No description provided for @settingsServerEnable.
  ///
  /// In en, this message translates to:
  /// **'Run server'**
  String get settingsServerEnable;

  /// No description provided for @settingsServerRunningAt.
  ///
  /// In en, this message translates to:
  /// **'Listening on {url}'**
  String settingsServerRunningAt(String url);

  /// No description provided for @settingsServerStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Toggle on to expose CrisperWeaver\'s services on a local port.'**
  String get settingsServerStopped;

  /// No description provided for @settingsServerStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to start server: {error}'**
  String settingsServerStartFailed(String error);

  /// No description provided for @settingsServerEndpoints.
  ///
  /// In en, this message translates to:
  /// **'Endpoints'**
  String get settingsServerEndpoints;

  /// No description provided for @settingsServerEndpointsHelp.
  ///
  /// In en, this message translates to:
  /// **'POST /v1/audio/transcriptions (multipart upload, file=audio) · POST /v1/audio/speech (JSON: model, input, voice, speed) · POST /v1/translations (JSON: model, text, src, tgt) · GET /health. Binds to 127.0.0.1 only — no auth.'**
  String get settingsServerEndpointsHelp;

  /// No description provided for @synthTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature: {value}'**
  String synthTemperature(String value);

  /// No description provided for @synthTemperatureHelper.
  ///
  /// In en, this message translates to:
  /// **'Sampling temperature shared across orpheus / chatterbox / canary. 0.0 = greedy / reproducible. Higher = more variety.'**
  String get synthTemperatureHelper;

  /// No description provided for @synthTtsSteps.
  ///
  /// In en, this message translates to:
  /// **'Diffusion steps: {n}'**
  String synthTtsSteps(int n);

  /// No description provided for @synthTtsStepsHelper.
  ///
  /// In en, this message translates to:
  /// **'Number of CFM Euler steps in the chatterbox mel decoder (default 10). Higher = smoother audio at the cost of latency.'**
  String get synthTtsStepsHelper;

  /// No description provided for @synthCfgWeight.
  ///
  /// In en, this message translates to:
  /// **'CFG weight: {value}'**
  String synthCfgWeight(String value);

  /// No description provided for @synthCfgWeightHelper.
  ///
  /// In en, this message translates to:
  /// **'Classifier-free-guidance weight (chatterbox). 0 disables CFG; 0.5 is the upstream default; 1+ amplifies the conditional path.'**
  String get synthCfgWeightHelper;

  /// No description provided for @synthExaggeration.
  ///
  /// In en, this message translates to:
  /// **'Exaggeration: {value}'**
  String synthExaggeration(String value);

  /// No description provided for @synthExaggerationHelper.
  ///
  /// In en, this message translates to:
  /// **'Emotion-exaggeration scalar (chatterbox). 0.5 is the upstream default; raise for dramatic delivery, lower for monotone.'**
  String get synthExaggerationHelper;

  /// No description provided for @synthTopP.
  ///
  /// In en, this message translates to:
  /// **'Top-p: {value}'**
  String synthTopP(String value);

  /// No description provided for @synthTopPHelper.
  ///
  /// In en, this message translates to:
  /// **'Top-p nucleus sampling threshold (chatterbox). 1.0 disables top-p; lower values cut the long tail of unlikely tokens.'**
  String get synthTopPHelper;

  /// No description provided for @synthMinP.
  ///
  /// In en, this message translates to:
  /// **'Min-p: {value}'**
  String synthMinP(String value);

  /// No description provided for @synthMinPHelper.
  ///
  /// In en, this message translates to:
  /// **'Min-p threshold (chatterbox). 0 disables; positive values drop tokens whose probability falls below this fraction of the most-likely token.'**
  String get synthMinPHelper;

  /// No description provided for @synthRepetitionPenalty.
  ///
  /// In en, this message translates to:
  /// **'Repetition penalty: {value}'**
  String synthRepetitionPenalty(String value);

  /// No description provided for @synthRepetitionPenaltyHelper.
  ///
  /// In en, this message translates to:
  /// **'Repeat-penalty scalar (chatterbox). 1.0 disables; raise to discourage the model from loop-stuttering on repeated tokens.'**
  String get synthRepetitionPenaltyHelper;

  /// No description provided for @synthMaxSpeechTokens.
  ///
  /// In en, this message translates to:
  /// **'Max speech tokens: {n}'**
  String synthMaxSpeechTokens(int n);

  /// No description provided for @synthMaxSpeechTokensHelper.
  ///
  /// In en, this message translates to:
  /// **'Hard cap on AR speech tokens per call (chatterbox). 1000 ≈ 20 s; raise for long inputs, lower to bound runaway generation.'**
  String get synthMaxSpeechTokensHelper;

  /// No description provided for @synthSeed.
  ///
  /// In en, this message translates to:
  /// **'Seed: {n}'**
  String synthSeed(int n);

  /// No description provided for @synthSeedHelper.
  ///
  /// In en, this message translates to:
  /// **'Random seed for reproducible output (chatterbox, vibevoice, qwen3-tts, orpheus). 0 = non-deterministic.'**
  String get synthSeedHelper;

  /// No description provided for @synthFrequencyPenalty.
  ///
  /// In en, this message translates to:
  /// **'Frequency penalty: {value}'**
  String synthFrequencyPenalty(String value);

  /// No description provided for @synthFrequencyPenaltyHelper.
  ///
  /// In en, this message translates to:
  /// **'Penalises repeated tokens in autoregressive backends. 0 = off; raise to reduce loop-stuttering artefacts.'**
  String get synthFrequencyPenaltyHelper;

  /// No description provided for @synthTopK.
  ///
  /// In en, this message translates to:
  /// **'Top-K: {n}'**
  String synthTopK(int n);

  /// No description provided for @synthTopKHelper.
  ///
  /// In en, this message translates to:
  /// **'Top-K sampling width (qwen3-tts, chatterbox, orpheus, dots-tts, tada). 0 = disabled.'**
  String get synthTopKHelper;

  /// No description provided for @synthDoSample.
  ///
  /// In en, this message translates to:
  /// **'Stochastic sampling'**
  String get synthDoSample;

  /// No description provided for @synthDoSampleHelper.
  ///
  /// In en, this message translates to:
  /// **'Enable stochastic sampling instead of greedy decoding.'**
  String get synthDoSampleHelper;

  /// No description provided for @synthNumCandidates.
  ///
  /// In en, this message translates to:
  /// **'Acoustic candidates: {n}'**
  String synthNumCandidates(int n);

  /// No description provided for @synthNumCandidatesHelper.
  ///
  /// In en, this message translates to:
  /// **'Number of acoustic candidates for ranking (tada, chatterbox, kokoro). 0 = backend default.'**
  String get synthNumCandidatesHelper;

  /// No description provided for @synthNoiseTemp.
  ///
  /// In en, this message translates to:
  /// **'Noise temperature: {value}'**
  String synthNoiseTemp(String value);

  /// No description provided for @synthNoiseTempHelper.
  ///
  /// In en, this message translates to:
  /// **'Noise temperature for stochastic generation (kokoro, vibevoice). 0 = backend default.'**
  String get synthNoiseTempHelper;

  /// No description provided for @synthG2pDict.
  ///
  /// In en, this message translates to:
  /// **'G2P dictionary'**
  String get synthG2pDict;

  /// No description provided for @synthG2pDictHelper.
  ///
  /// In en, this message translates to:
  /// **'Grapheme-to-phoneme dictionary path (kokoro, vibevoice, speecht5).'**
  String get synthG2pDictHelper;

  /// No description provided for @synthClearPhonemeCache.
  ///
  /// In en, this message translates to:
  /// **'Clear phoneme cache'**
  String get synthClearPhonemeCache;

  /// No description provided for @synthClearPhonemeCacheDone.
  ///
  /// In en, this message translates to:
  /// **'Phoneme cache cleared.'**
  String get synthClearPhonemeCacheDone;

  /// No description provided for @synthClearPhonemeCacheUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This backend doesn\'t use a phoneme cache (or the open session is too old).'**
  String get synthClearPhonemeCacheUnsupported;

  /// No description provided for @modelsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load models: {error}'**
  String modelsLoadFailed(String error);

  /// No description provided for @modelsProbeFailed.
  ///
  /// In en, this message translates to:
  /// **'HuggingFace probe failed: {error}'**
  String modelsProbeFailed(String error);

  /// No description provided for @modelsSkippedRepos.
  ///
  /// In en, this message translates to:
  /// **' Skipped {count, plural, one{1 private/gated repo} other{{count} private/gated repos}}.'**
  String modelsSkippedRepos(int count);

  /// No description provided for @modelsHfRepoTitle.
  ///
  /// In en, this message translates to:
  /// **'Add from HuggingFace repo'**
  String get modelsHfRepoTitle;

  /// No description provided for @modelsHfRepoAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add from HuggingFace repo…'**
  String get modelsHfRepoAddTooltip;

  /// No description provided for @modelsHfReposManageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Manage added HuggingFace repos…'**
  String get modelsHfReposManageTooltip;

  /// No description provided for @modelsHfRepoBody.
  ///
  /// In en, this message translates to:
  /// **'Paste a HuggingFace repo id like \"cstr/voxtral-mini-3b-2507-GGUF\". CrisperWeaver lists every .gguf / .bin file in the repo, registers each as a downloadable model under the backend you pick, and adds them to the models list.'**
  String get modelsHfRepoBody;

  /// No description provided for @modelsHfRepoIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Repo id (OWNER/NAME)'**
  String get modelsHfRepoIdLabel;

  /// No description provided for @modelsHfRepoIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. cstr/voxtral-mini-3b-2507-GGUF'**
  String get modelsHfRepoIdHint;

  /// No description provided for @modelsHfRepoKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Model type'**
  String get modelsHfRepoKindLabel;

  /// No description provided for @modelsHfRepoKindHelper.
  ///
  /// In en, this message translates to:
  /// **'Where the model is listed. Choose Translate to use it on the Translate screen.'**
  String get modelsHfRepoKindHelper;

  /// No description provided for @modelsHfRepoKindAuto.
  ///
  /// In en, this message translates to:
  /// **'Detect from the model'**
  String get modelsHfRepoKindAuto;

  /// No description provided for @modelsHfRepoBackendLabel.
  ///
  /// In en, this message translates to:
  /// **'Backend'**
  String get modelsHfRepoBackendLabel;

  /// No description provided for @modelsHfRepoBackendHelper.
  ///
  /// In en, this message translates to:
  /// **'How the model should be loaded.'**
  String get modelsHfRepoBackendHelper;

  /// No description provided for @modelsHfRepoProbe.
  ///
  /// In en, this message translates to:
  /// **'Probe'**
  String get modelsHfRepoProbe;

  /// No description provided for @modelsHfRepoNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No .gguf / .bin files found in {repo}.'**
  String modelsHfRepoNoneFound(String repo);

  /// No description provided for @modelsHfRepoAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {count, plural, one{1 model} other{{count} models}} from {repo}.'**
  String modelsHfRepoAdded(int count, String repo);

  /// No description provided for @modelsHfRepoProbeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to probe {repo}:\n{error}'**
  String modelsHfRepoProbeFailed(String repo, String error);

  /// No description provided for @modelsHfReposTitle.
  ///
  /// In en, this message translates to:
  /// **'Added HuggingFace repos'**
  String get modelsHfReposTitle;

  /// No description provided for @modelsHfReposEmpty.
  ///
  /// In en, this message translates to:
  /// **'No repos added yet. Use “Add from HuggingFace repo…” to register one — it will persist across restarts.'**
  String get modelsHfReposEmpty;

  /// No description provided for @modelsHfRepoBackendValue.
  ///
  /// In en, this message translates to:
  /// **'backend: {backend}'**
  String modelsHfRepoBackendValue(String backend);

  /// No description provided for @modelsHfRepoForget.
  ///
  /// In en, this message translates to:
  /// **'Forget this repo'**
  String get modelsHfRepoForget;

  /// No description provided for @modelsAnyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Any language'**
  String get modelsAnyLanguage;

  /// No description provided for @modelsCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No models in this category yet — try the cloud-refresh button or download one from another category first.'**
  String get modelsCategoryEmpty;

  /// No description provided for @modelsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get modelsFilterAll;

  /// No description provided for @modelsFilterAsr.
  ///
  /// In en, this message translates to:
  /// **'ASR'**
  String get modelsFilterAsr;

  /// No description provided for @modelsFilterTts.
  ///
  /// In en, this message translates to:
  /// **'TTS'**
  String get modelsFilterTts;

  /// No description provided for @modelsFilterVoices.
  ///
  /// In en, this message translates to:
  /// **'Voices'**
  String get modelsFilterVoices;

  /// No description provided for @modelsFilterCodecs.
  ///
  /// In en, this message translates to:
  /// **'Codecs'**
  String get modelsFilterCodecs;

  /// No description provided for @modelsFilterPostproc.
  ///
  /// In en, this message translates to:
  /// **'Post-processors'**
  String get modelsFilterPostproc;

  /// No description provided for @modelsFilterTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get modelsFilterTranslate;

  /// No description provided for @modelsFilterAllLangs.
  ///
  /// In en, this message translates to:
  /// **'All langs'**
  String get modelsFilterAllLangs;

  /// No description provided for @modelsDownloadedOne.
  ///
  /// In en, this message translates to:
  /// **'{name} downloaded'**
  String modelsDownloadedOne(String name);

  /// No description provided for @modelsDownloadedMany.
  ///
  /// In en, this message translates to:
  /// **'{count} files downloaded: {names}'**
  String modelsDownloadedMany(int count, String names);

  /// No description provided for @modelsDeletedNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String modelsDeletedNamed(String name);

  /// No description provided for @modelsTotalSize.
  ///
  /// In en, this message translates to:
  /// **'Total size: {size}'**
  String modelsTotalSize(String size);

  /// No description provided for @modelsDownloadFailedNamed.
  ///
  /// In en, this message translates to:
  /// **'Failed to download {name}'**
  String modelsDownloadFailedNamed(String name);

  /// No description provided for @modelsDownloadFailedReason.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String modelsDownloadFailedReason(String error);

  /// No description provided for @modelsDeleteFailedNamed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete {name}'**
  String modelsDeleteFailedNamed(String name);

  /// No description provided for @modelsDeleteFailedReason.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String modelsDeleteFailedReason(String error);

  /// No description provided for @enrollFromSegment.
  ///
  /// In en, this message translates to:
  /// **'Enroll speaker from this segment…'**
  String get enrollFromSegment;

  /// No description provided for @enrollSpeakerTitle.
  ///
  /// In en, this message translates to:
  /// **'Enroll speaker'**
  String get enrollSpeakerTitle;

  /// No description provided for @enrollSpeakerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Speaker name'**
  String get enrollSpeakerNameLabel;

  /// No description provided for @enrollSpeakerNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alex'**
  String get enrollSpeakerNameHint;

  /// No description provided for @enrollAction.
  ///
  /// In en, this message translates to:
  /// **'Enroll'**
  String get enrollAction;

  /// No description provided for @enrollInProgress.
  ///
  /// In en, this message translates to:
  /// **'Enrolling…'**
  String get enrollInProgress;

  /// No description provided for @enrollNoAudio.
  ///
  /// In en, this message translates to:
  /// **'Segment has no audio to enroll.'**
  String get enrollNoAudio;

  /// No description provided for @enrollSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Enrolled \"{name}\" — future recordings will be matched.'**
  String enrollSucceeded(String name);

  /// No description provided for @enrollFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Enrollment failed.'**
  String get enrollFailedShort;

  /// No description provided for @enrollFailedReason.
  ///
  /// In en, this message translates to:
  /// **'Enrollment failed: {error}'**
  String enrollFailedReason(String error);

  /// No description provided for @modelsRecommendedBadge.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get modelsRecommendedBadge;

  /// No description provided for @transcribeNoBackendModelHint.
  ///
  /// In en, this message translates to:
  /// **'No {backend} model downloaded yet.'**
  String transcribeNoBackendModelHint(String backend);

  /// No description provided for @transcribeDownloadRecommended.
  ///
  /// In en, this message translates to:
  /// **'Download recommended: {name} ({size})'**
  String transcribeDownloadRecommended(String name, String size);

  /// No description provided for @synthDownloadingNamed.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}…'**
  String synthDownloadingNamed(String name);

  /// No description provided for @synthDownloadFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Download of {name} failed'**
  String synthDownloadFailedShort(String name);

  /// No description provided for @synthDownloadFailedNamed.
  ///
  /// In en, this message translates to:
  /// **'Download of {name} failed: {error}'**
  String synthDownloadFailedNamed(String name, String error);

  /// No description provided for @aiGeneratedAudio.
  ///
  /// In en, this message translates to:
  /// **'AI-Generated Audio'**
  String get aiGeneratedAudio;

  /// No description provided for @speakerConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric Data Consent'**
  String get speakerConsentTitle;

  /// No description provided for @speakerConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Speaker enrollment creates a voice embedding (biometric data under GDPR Art. 9). It is stored only on your device, is never transmitted, and can be deleted at any time from the speaker management screen.\n\nIf the voice is not your own, you must have the explicit consent of the person it belongs to before enrolling them. Only speakers with a consent record are matched.\n\nBy proceeding you confirm that the voice is your own, or that you have the explicit consent of the person it belongs to (GDPR Art. 9(2)(a)).'**
  String get speakerConsentBody;

  /// No description provided for @speakerConsentAgree.
  ///
  /// In en, this message translates to:
  /// **'I Confirm'**
  String get speakerConsentAgree;

  /// No description provided for @aboutSyntheticCompliance.
  ///
  /// In en, this message translates to:
  /// **'Synthetic Content Compliance'**
  String get aboutSyntheticCompliance;

  /// No description provided for @aboutSyntheticComplianceText.
  ///
  /// In en, this message translates to:
  /// **'Synthetic speech outputs are watermarked and carry machine-readable provenance metadata. Speaker enrollment requires explicit biometric consent (GDPR Art. 9). All data stays on-device; you can delete your data at any time.'**
  String get aboutSyntheticComplianceText;

  /// No description provided for @syntheticDisclosureNote.
  ///
  /// In en, this message translates to:
  /// **'This content contains AI-generated synthetic speech.'**
  String get syntheticDisclosureNote;

  /// No description provided for @aiTransparencyTitle.
  ///
  /// In en, this message translates to:
  /// **'AI-Powered Application'**
  String get aiTransparencyTitle;

  /// No description provided for @aiTransparencyBody.
  ///
  /// In en, this message translates to:
  /// **'CrisperWeaver uses artificial intelligence systems for:\n\n• Speech recognition (ASR) — converting audio to text\n• Speech synthesis (TTS) — generating spoken audio from text\n• Speaker identification — biometric voice matching\n• Document analysis (OCR) — recognizing text in images\n• Text generation — translation, summarisation, and transcript cleanup by language models\n• Audio Q&A — a language model answers your question about a recording instead of transcribing it\n• Speaker diarisation — separating who spoke when, and spoken-language detection\n• Audio enhancement — noise suppression\n• Music transcription — converting a recording into notes (MIDI)\n• Semantic search — AI-powered content retrieval\n\nBy default everything runs on your device and nothing is sent anywhere. Some features are off until you switch them on and then do use the network: model downloads, optional cloud transcription, and optional cloud summarisation or cleanup, which send the text or audio concerned to the provider you configure. Speaker profiles and voice recordings never leave your device.\n\nAI-generated audio is automatically watermarked and signed with machine-readable provenance metadata, and AI-generated text carries a disclosure when you copy or export it (EU AI Act Art. 50).\n\nFor details, see the About screen and PRIVACY.md.'**
  String get aiTransparencyBody;

  /// No description provided for @aiTransparencyWebNote.
  ///
  /// In en, this message translates to:
  /// **'This web version runs speech recognition with CrispASR WASM or ONNX Runtime Web, and speech synthesis with CrispASR WASM, locally in your browser. First use downloads and caches model weights. Text embeddings also run locally. If you explicitly select CrispASR Cloud or configure a remote language-model service, submitted audio or text is sent to that service.'**
  String get aiTransparencyWebNote;

  /// No description provided for @aiTransparencyAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get aiTransparencyAcknowledge;

  /// No description provided for @historySearchSemanticTooltip.
  ///
  /// In en, this message translates to:
  /// **'Semantic search (active)'**
  String get historySearchSemanticTooltip;

  /// No description provided for @historySearchSubstringTooltip.
  ///
  /// In en, this message translates to:
  /// **'Substring search (tap for semantic)'**
  String get historySearchSubstringTooltip;

  /// No description provided for @historyCompareButton.
  ///
  /// In en, this message translates to:
  /// **'Compare…'**
  String get historyCompareButton;

  /// No description provided for @historyCompareNoOtherEntries.
  ///
  /// In en, this message translates to:
  /// **'No other entries to compare with'**
  String get historyCompareNoOtherEntries;

  /// No description provided for @historyComparePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare with…'**
  String get historyComparePickerTitle;

  /// No description provided for @historyNoEmbeddingModel.
  ///
  /// In en, this message translates to:
  /// **'No embedding model available — download one from the Models screen.'**
  String get historyNoEmbeddingModel;

  /// No description provided for @historyReindexed.
  ///
  /// In en, this message translates to:
  /// **'Reindexed {count} entries with embeddings.'**
  String historyReindexed(int count);

  /// No description provided for @historyReindexTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reindex embeddings'**
  String get historyReindexTooltip;

  /// No description provided for @menuCompareModels.
  ///
  /// In en, this message translates to:
  /// **'Compare models'**
  String get menuCompareModels;

  /// No description provided for @menuSubtitleOverlay.
  ///
  /// In en, this message translates to:
  /// **'Subtitle overlay'**
  String get menuSubtitleOverlay;

  /// No description provided for @advancedTagSegmentLanguages.
  ///
  /// In en, this message translates to:
  /// **'Tag segment languages'**
  String get advancedTagSegmentLanguages;

  /// No description provided for @advancedTagSegmentLanguagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Detect language per segment (multilingual)'**
  String get advancedTagSegmentLanguagesSubtitle;

  /// No description provided for @exportObsidian.
  ///
  /// In en, this message translates to:
  /// **'Obsidian'**
  String get exportObsidian;

  /// No description provided for @exportNotion.
  ///
  /// In en, this message translates to:
  /// **'Notion'**
  String get exportNotion;

  /// No description provided for @exportLogseq.
  ///
  /// In en, this message translates to:
  /// **'Logseq'**
  String get exportLogseq;

  /// No description provided for @exportYouTubeChapters.
  ///
  /// In en, this message translates to:
  /// **'YouTube chapters'**
  String get exportYouTubeChapters;

  /// No description provided for @exportDetectChapters.
  ///
  /// In en, this message translates to:
  /// **'Detect chapters'**
  String get exportDetectChapters;

  /// No description provided for @exportPodcastChapters.
  ///
  /// In en, this message translates to:
  /// **'Podcast chapters (JSON)'**
  String get exportPodcastChapters;

  /// No description provided for @compareModelsNeedSecond.
  ///
  /// In en, this message translates to:
  /// **'Download a second model to compare'**
  String get compareModelsNeedSecond;

  /// No description provided for @compareModelsPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare with model…'**
  String get compareModelsPickerTitle;

  /// No description provided for @compareModelsRunning.
  ///
  /// In en, this message translates to:
  /// **'Running A/B: {modelA} vs {modelB}…'**
  String compareModelsRunning(String modelA, String modelB);

  /// No description provided for @compareModelsFailed.
  ///
  /// In en, this message translates to:
  /// **'A/B test failed: {error}'**
  String compareModelsFailed(String error);

  /// No description provided for @settingsWatchFolder.
  ///
  /// In en, this message translates to:
  /// **'Watch folder'**
  String get settingsWatchFolder;

  /// No description provided for @settingsWatchFolderAutoTranscribe.
  ///
  /// In en, this message translates to:
  /// **'Auto-transcribe new files'**
  String get settingsWatchFolderAutoTranscribe;

  /// No description provided for @settingsWatchFolderWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching: {path}'**
  String settingsWatchFolderWatching(String path);

  /// No description provided for @settingsWatchFolderMonitorHint.
  ///
  /// In en, this message translates to:
  /// **'Monitor a folder for new audio files'**
  String get settingsWatchFolderMonitorHint;

  /// No description provided for @settingsWatchFolderPath.
  ///
  /// In en, this message translates to:
  /// **'Watch folder path'**
  String get settingsWatchFolderPath;

  /// No description provided for @settingsWatchFolderNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsWatchFolderNotSet;

  /// No description provided for @settingsWatchFolderPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select folder to watch'**
  String get settingsWatchFolderPickerTitle;

  /// No description provided for @settingsWatchFolderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This folder can no longer be read. Select it again to resume watching.'**
  String get settingsWatchFolderUnavailable;

  /// No description provided for @settingsSpeakerVocab.
  ///
  /// In en, this message translates to:
  /// **'Speaker vocabulary'**
  String get settingsSpeakerVocab;

  /// No description provided for @settingsSpeakerVocabSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Per-speaker domain word lists'**
  String get settingsSpeakerVocabSubtitle;

  /// No description provided for @settingsSpeakerVocabDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaker vocabulary'**
  String get settingsSpeakerVocabDialogTitle;

  /// No description provided for @settingsSpeakerVocabAddTermTitle.
  ///
  /// In en, this message translates to:
  /// **'Add term for {name}'**
  String settingsSpeakerVocabAddTermTitle(String name);

  /// No description provided for @settingsSpeakerVocabAddTermHint.
  ///
  /// In en, this message translates to:
  /// **'Domain word or phrase'**
  String get settingsSpeakerVocabAddTermHint;

  /// No description provided for @settingsSpeakerVocabNoSpeakers.
  ///
  /// In en, this message translates to:
  /// **'No enrolled speakers. Enrol speakers first in the Speaker Management screen.'**
  String get settingsSpeakerVocabNoSpeakers;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @synthLexiconSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation lexicon'**
  String get synthLexiconSectionTitle;

  /// No description provided for @synthLexiconAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add pronunciation'**
  String get synthLexiconAddTitle;

  /// No description provided for @synthLexiconAddEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get synthLexiconAddEntryTooltip;

  /// No description provided for @synthLexiconWordLabel.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get synthLexiconWordLabel;

  /// No description provided for @synthLexiconWordHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. CrispASR'**
  String get synthLexiconWordHint;

  /// No description provided for @synthLexiconPronunciationLabel.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get synthLexiconPronunciationLabel;

  /// No description provided for @synthLexiconPronunciationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Crisp A S R'**
  String get synthLexiconPronunciationHint;

  /// No description provided for @synthLexiconIpaLabel.
  ///
  /// In en, this message translates to:
  /// **'IPA notation'**
  String get synthLexiconIpaLabel;

  /// No description provided for @synthLexiconEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries. Add word → pronunciation mappings.'**
  String get synthLexiconEmpty;

  /// No description provided for @outputSegmentEditedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get outputSegmentEditedTooltip;

  /// No description provided for @subtitleExitOverlayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Exit overlay'**
  String get subtitleExitOverlayTooltip;

  /// No description provided for @subtitleSmallerTextTooltip.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get subtitleSmallerTextTooltip;

  /// No description provided for @subtitleLargerTextTooltip.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get subtitleLargerTextTooltip;

  /// No description provided for @subtitleTogglePositionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle position'**
  String get subtitleTogglePositionTooltip;

  /// No description provided for @subtitleToggleBackgroundTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle background'**
  String get subtitleToggleBackgroundTooltip;

  /// No description provided for @subtitleWaitingForTranscription.
  ///
  /// In en, this message translates to:
  /// **'Waiting for transcription…'**
  String get subtitleWaitingForTranscription;

  /// No description provided for @compareTranscriptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare Transcripts'**
  String get compareTranscriptsTitle;

  /// No description provided for @compareLeftFallback.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get compareLeftFallback;

  /// No description provided for @compareRightFallback.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get compareRightFallback;

  /// No description provided for @compareLeftWords.
  ///
  /// In en, this message translates to:
  /// **'Left words'**
  String get compareLeftWords;

  /// No description provided for @compareRightWords.
  ///
  /// In en, this message translates to:
  /// **'Right words'**
  String get compareRightWords;

  /// No description provided for @compareSimilarity.
  ///
  /// In en, this message translates to:
  /// **'Similarity'**
  String get compareSimilarity;

  /// No description provided for @abTestNeedSecondModel.
  ///
  /// In en, this message translates to:
  /// **'Download a second model to compare'**
  String get abTestNeedSecondModel;

  /// No description provided for @abTestPickModel.
  ///
  /// In en, this message translates to:
  /// **'Compare with model…'**
  String get abTestPickModel;

  /// No description provided for @abTestRunning.
  ///
  /// In en, this message translates to:
  /// **'Running A/B: {modelA} vs {modelB}…'**
  String abTestRunning(String modelA, String modelB);

  /// No description provided for @abTestFailed.
  ///
  /// In en, this message translates to:
  /// **'A/B test failed: {error}'**
  String abTestFailed(String error);

  /// No description provided for @subtitleOverlayExitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Exit overlay'**
  String get subtitleOverlayExitTooltip;

  /// No description provided for @subtitleOverlaySmallerText.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get subtitleOverlaySmallerText;

  /// No description provided for @subtitleOverlayLargerText.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get subtitleOverlayLargerText;

  /// No description provided for @subtitleOverlayTogglePosition.
  ///
  /// In en, this message translates to:
  /// **'Toggle position'**
  String get subtitleOverlayTogglePosition;

  /// No description provided for @subtitleOverlayToggleBackground.
  ///
  /// In en, this message translates to:
  /// **'Toggle background'**
  String get subtitleOverlayToggleBackground;

  /// No description provided for @subtitleOverlayWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for transcription…'**
  String get subtitleOverlayWaiting;

  /// No description provided for @outputNoTranscriptionYet.
  ///
  /// In en, this message translates to:
  /// **'No transcription yet'**
  String get outputNoTranscriptionYet;

  /// No description provided for @outputSelectAudioFile.
  ///
  /// In en, this message translates to:
  /// **'Select an audio file and start transcription'**
  String get outputSelectAudioFile;

  /// No description provided for @outputNoResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get outputNoResultsFound;

  /// No description provided for @outputTryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get outputTryDifferentSearch;

  /// No description provided for @outputEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get outputEdited;

  /// No description provided for @outputLidModelNeeded.
  ///
  /// In en, this message translates to:
  /// **'Download a text language-ID model (CLD3, GlotLID, or FastText LID-176) to detect the language.'**
  String get outputLidModelNeeded;

  /// No description provided for @outputLidModelsButton.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get outputLidModelsButton;

  /// No description provided for @outputLidFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t detect the language.'**
  String get outputLidFailed;

  /// No description provided for @outputLidDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected language: {code} ({pct}%) [{model}]'**
  String outputLidDetected(String code, String pct, String model);

  /// No description provided for @outputTagSegment.
  ///
  /// In en, this message translates to:
  /// **'Tag segment'**
  String get outputTagSegment;

  /// No description provided for @dialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dialogCancel;

  /// No description provided for @dialogAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get dialogAdd;

  /// No description provided for @dialogApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get dialogApply;

  /// No description provided for @settingsAllFilesAccessNeeded.
  ///
  /// In en, this message translates to:
  /// **'\"All files access\" needed'**
  String get settingsAllFilesAccessNeeded;

  /// No description provided for @settingsAllFilesAccessExplanation.
  ///
  /// In en, this message translates to:
  /// **'Picking a folder outside the app sandbox needs Android\'s \"All files access\" permission. Tap \"Open Settings\", enable \"All files access\" for CrisperWeaver, then come back. After uninstalling and reinstalling the app, the grant is reset by Android and must be re-enabled.'**
  String get settingsAllFilesAccessExplanation;

  /// No description provided for @settingsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get settingsOpenSettings;

  /// No description provided for @settingsAllFilesAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'\"All files access\" denied — using sandbox dir instead.'**
  String get settingsAllFilesAccessDenied;

  /// No description provided for @fingerprintDedupTitle.
  ///
  /// In en, this message translates to:
  /// **'Already transcribed'**
  String get fingerprintDedupTitle;

  /// No description provided for @fingerprintDedupBody.
  ///
  /// In en, this message translates to:
  /// **'This file has already been transcribed. Transcribe again?'**
  String get fingerprintDedupBody;

  /// No description provided for @fingerprintDedupTranscribeAgain.
  ///
  /// In en, this message translates to:
  /// **'Transcribe again'**
  String get fingerprintDedupTranscribeAgain;

  /// No description provided for @modelsRecommendedHeader.
  ///
  /// In en, this message translates to:
  /// **'Recommended to start with'**
  String get modelsRecommendedHeader;

  /// No description provided for @modelsAllHeader.
  ///
  /// In en, this message translates to:
  /// **'All models ({count})'**
  String modelsAllHeader(int count);

  /// No description provided for @modelsTooLargeTitle.
  ///
  /// In en, this message translates to:
  /// **'Larger than this device can load'**
  String get modelsTooLargeTitle;

  /// No description provided for @modelsTooLargeBody.
  ///
  /// In en, this message translates to:
  /// **'{model} needs about {size} of memory to load, and this device can give a model about {budget}.\n\nIt will download, but it will most likely fail to load or close the app. A smaller version of the same model usually works well.'**
  String modelsTooLargeBody(String model, String size, String budget);

  /// No description provided for @modelsDownloadAnyway.
  ///
  /// In en, this message translates to:
  /// **'Download anyway'**
  String get modelsDownloadAnyway;

  /// No description provided for @modelsTooLargeInline.
  ///
  /// In en, this message translates to:
  /// **'Too large for this device'**
  String get modelsTooLargeInline;

  /// No description provided for @modelsNonCommercialTitle.
  ///
  /// In en, this message translates to:
  /// **'Non-commercial licence'**
  String get modelsNonCommercialTitle;

  /// No description provided for @modelsNonCommercialBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is licensed:\n\n{license}\n\nThis permits non-commercial / research use only. By downloading you confirm you will not use these weights commercially.'**
  String modelsNonCommercialBody(String name, String license);

  /// No description provided for @modelsNonCommercialAccept.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get modelsNonCommercialAccept;

  /// No description provided for @modelsCatalogueHeader.
  ///
  /// In en, this message translates to:
  /// **'CrispASR Models'**
  String get modelsCatalogueHeader;

  /// No description provided for @modelsDownloadedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} downloaded'**
  String modelsDownloadedOfTotal(int count, int total);

  /// No description provided for @settingsExperimentalSection.
  ///
  /// In en, this message translates to:
  /// **'More features'**
  String get settingsExperimentalSection;

  /// No description provided for @settingsExperimentalTitle.
  ///
  /// In en, this message translates to:
  /// **'Show advanced features'**
  String get settingsExperimentalTitle;

  /// No description provided for @settingsExperimentalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds transcript comparison, subtitle overlay, voice baking, audio editing, audio to MIDI, the local API server, and the log and storage inspectors.'**
  String get settingsExperimentalSubtitle;

  /// No description provided for @advancedAllOptions.
  ///
  /// In en, this message translates to:
  /// **'All options'**
  String get advancedAllOptions;

  /// No description provided for @advancedAllOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Expert settings: Whisper-only decoding flags, subtitle splitting, grammar constraints and CPU/GPU tuning. Safe to leave alone.'**
  String get advancedAllOptionsTooltip;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up CrisperWeaver'**
  String get onboardingTitle;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get onboardingSkip;

  /// No description provided for @onboardingSetUp.
  ///
  /// In en, this message translates to:
  /// **'Download and continue'**
  String get onboardingSetUp;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get onboardingTaskTitle;

  /// No description provided for @onboardingTaskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will configure a sensible starting point.'**
  String get onboardingTaskSubtitle;

  /// No description provided for @onboardingTaskTranscribe.
  ///
  /// In en, this message translates to:
  /// **'Transcribe a file'**
  String get onboardingTaskTranscribe;

  /// No description provided for @onboardingTaskTranscribeHelp.
  ///
  /// In en, this message translates to:
  /// **'Turn an audio recording into editable text.'**
  String get onboardingTaskTranscribeHelp;

  /// No description provided for @onboardingTaskMeeting.
  ///
  /// In en, this message translates to:
  /// **'Record a meeting'**
  String get onboardingTaskMeeting;

  /// No description provided for @onboardingTaskMeetingHelp.
  ///
  /// In en, this message translates to:
  /// **'Record speech and separate speakers when possible.'**
  String get onboardingTaskMeetingHelp;

  /// No description provided for @onboardingTaskTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate text'**
  String get onboardingTaskTranslate;

  /// No description provided for @onboardingTaskTranslateHelp.
  ///
  /// In en, this message translates to:
  /// **'Run offline translation between supported languages.'**
  String get onboardingTaskTranslateHelp;

  /// No description provided for @onboardingTaskSynthesize.
  ///
  /// In en, this message translates to:
  /// **'Create speech'**
  String get onboardingTaskSynthesize;

  /// No description provided for @onboardingTaskSynthesizeHelp.
  ///
  /// In en, this message translates to:
  /// **'Generate speech locally from written text.'**
  String get onboardingTaskSynthesizeHelp;

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language and preference'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'These choices determine the starter model.'**
  String get onboardingLanguageSubtitle;

  /// No description provided for @onboardingLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary language'**
  String get onboardingLanguageLabel;

  /// No description provided for @onboardingPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Optimize for'**
  String get onboardingPriorityLabel;

  /// No description provided for @onboardingPriorityBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get onboardingPriorityBalanced;

  /// No description provided for @onboardingPrioritySpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get onboardingPrioritySpeed;

  /// No description provided for @onboardingPriorityQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get onboardingPriorityQuality;

  /// No description provided for @onboardingPriorityStorage.
  ///
  /// In en, this message translates to:
  /// **'Small size'**
  String get onboardingPriorityStorage;

  /// No description provided for @onboardingRecommendationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your starting setup'**
  String get onboardingRecommendationTitle;

  /// No description provided for @onboardingRecommendationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change every choice later.'**
  String get onboardingRecommendationSubtitle;

  /// No description provided for @onboardingChooseModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a model for this language'**
  String get onboardingChooseModelTitle;

  /// No description provided for @onboardingChooseModelBody.
  ///
  /// In en, this message translates to:
  /// **'There is no small universal starter for this combination. We will open the compatible model list without downloading anything.'**
  String get onboardingChooseModelBody;

  /// No description provided for @onboardingRecommendedSemantics.
  ///
  /// In en, this message translates to:
  /// **'Recommended model: {model}, download size {size}'**
  String onboardingRecommendedSemantics(String model, String size);

  /// No description provided for @onboardingPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing model download…'**
  String get onboardingPreparing;

  /// No description provided for @onboardingFailed.
  ///
  /// In en, this message translates to:
  /// **'Setup could not finish: {error}'**
  String onboardingFailed(String error);

  /// No description provided for @modelsBestFor.
  ///
  /// In en, this message translates to:
  /// **'Best for: {useCase}'**
  String modelsBestFor(String useCase);

  /// No description provided for @modelsFitsDevice.
  ///
  /// In en, this message translates to:
  /// **'Fits this device'**
  String get modelsFitsDevice;

  /// No description provided for @modelsMemoryTight.
  ///
  /// In en, this message translates to:
  /// **'May be tight on memory'**
  String get modelsMemoryTight;

  /// No description provided for @modelsUseMultilingual.
  ///
  /// In en, this message translates to:
  /// **'multilingual transcription'**
  String get modelsUseMultilingual;

  /// No description provided for @modelsUseFastTranscription.
  ///
  /// In en, this message translates to:
  /// **'fast transcription'**
  String get modelsUseFastTranscription;

  /// No description provided for @modelsUseTranscription.
  ///
  /// In en, this message translates to:
  /// **'transcription'**
  String get modelsUseTranscription;

  /// No description provided for @modelsUseSpeech.
  ///
  /// In en, this message translates to:
  /// **'speech generation'**
  String get modelsUseSpeech;

  /// No description provided for @modelsUseTranslation.
  ///
  /// In en, this message translates to:
  /// **'offline translation'**
  String get modelsUseTranslation;

  /// No description provided for @modelsUseCleanup.
  ///
  /// In en, this message translates to:
  /// **'cleanup and summaries'**
  String get modelsUseCleanup;

  /// No description provided for @modelsUseVoice.
  ///
  /// In en, this message translates to:
  /// **'a synthesis voice'**
  String get modelsUseVoice;

  /// No description provided for @modelsUseAdvanced.
  ///
  /// In en, this message translates to:
  /// **'an advanced companion'**
  String get modelsUseAdvanced;

  /// No description provided for @storageLocation.
  ///
  /// In en, this message translates to:
  /// **'Model location'**
  String get storageLocation;

  /// No description provided for @settingsModelsDirAccessLost.
  ///
  /// In en, this message translates to:
  /// **'Access to the saved folder was lost. Choose it again to restore access.'**
  String get settingsModelsDirAccessLost;

  /// No description provided for @storageFreeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Free space could not be determined.'**
  String get storageFreeUnknown;

  /// No description provided for @storageFreeAvailable.
  ///
  /// In en, this message translates to:
  /// **'{size} free on this volume'**
  String storageFreeAvailable(String size);

  /// No description provided for @storageLowSpaceHelp.
  ///
  /// In en, this message translates to:
  /// **'This volume is running low. Choose a folder on a larger disk before downloading another model.'**
  String get storageLowSpaceHelp;

  /// No description provided for @storageChangeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change model location'**
  String get storageChangeLocation;

  /// No description provided for @storagePickDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose the new model-library folder'**
  String get storagePickDestination;

  /// No description provided for @storageMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move model library?'**
  String get storageMoveTitle;

  /// No description provided for @storageMoveExplanation.
  ///
  /// In en, this message translates to:
  /// **'Models will be copied and verified in {path}. New downloads will use that location. The old copy is kept until you choose to remove it.'**
  String storageMoveExplanation(String path);

  /// No description provided for @storageMoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Copy and switch'**
  String get storageMoveConfirm;

  /// No description provided for @storageMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving… {percent}%'**
  String storageMoving(int percent);

  /// No description provided for @storageMoveCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Model library moved'**
  String get storageMoveCompleteTitle;

  /// No description provided for @storageMoveComplete.
  ///
  /// In en, this message translates to:
  /// **'Verified {count} files ({size}) in {path}. Remove the old verified copy now?'**
  String storageMoveComplete(int count, String size, String path);

  /// No description provided for @storageKeepOldCopy.
  ///
  /// In en, this message translates to:
  /// **'Keep old copy'**
  String get storageKeepOldCopy;

  /// No description provided for @storageRemoveOldCopy.
  ///
  /// In en, this message translates to:
  /// **'Remove old copy'**
  String get storageRemoveOldCopy;

  /// No description provided for @storageOldCopyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {size} from the old location.'**
  String storageOldCopyRemoved(String size);

  /// No description provided for @storageMoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not move the model library: {error}'**
  String storageMoveFailed(String error);

  /// No description provided for @aboutBundledEngines.
  ///
  /// In en, this message translates to:
  /// **'Bundled engines'**
  String get aboutBundledEngines;

  /// No description provided for @aboutReviewDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Review diagnostics report'**
  String get aboutReviewDiagnostics;

  /// No description provided for @aboutDiagnosticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics — review before sharing'**
  String get aboutDiagnosticsTitle;

  /// No description provided for @workspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Transcript workspace'**
  String get workspaceTitle;

  /// No description provided for @workspaceOpen.
  ///
  /// In en, this message translates to:
  /// **'Open workspace'**
  String get workspaceOpen;

  /// No description provided for @workspaceMissing.
  ///
  /// In en, this message translates to:
  /// **'This transcript could not be found.'**
  String get workspaceMissing;

  /// No description provided for @workspaceExport.
  ///
  /// In en, this message translates to:
  /// **'Export transcript'**
  String get workspaceExport;

  /// No description provided for @workspaceDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get workspaceDetails;

  /// No description provided for @workspaceTranscript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get workspaceTranscript;

  /// No description provided for @workspaceCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get workspaceCreated;

  /// No description provided for @workspaceEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get workspaceEngine;

  /// No description provided for @workspaceModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get workspaceModel;

  /// No description provided for @workspaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get workspaceLanguage;

  /// No description provided for @workspaceDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get workspaceDuration;

  /// No description provided for @workspaceSegments.
  ///
  /// In en, this message translates to:
  /// **'Segments'**
  String get workspaceSegments;

  /// No description provided for @workspaceEditSegment.
  ///
  /// In en, this message translates to:
  /// **'Edit segment'**
  String get workspaceEditSegment;

  /// No description provided for @workspaceRenameSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Rename speaker'**
  String get workspaceRenameSpeaker;

  /// No description provided for @navBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get navBackToHome;

  /// No description provided for @workspaceSegmentSemantics.
  ///
  /// In en, this message translates to:
  /// **'Segment {number} at {time}: {text}'**
  String workspaceSegmentSemantics(int number, String time, String text);

  /// No description provided for @menuMusicToMidi.
  ///
  /// In en, this message translates to:
  /// **'Audio → MIDI'**
  String get menuMusicToMidi;

  /// No description provided for @musicIntro.
  ///
  /// In en, this message translates to:
  /// **'Transcribe a recording into notes and save them as a MIDI file. Runs on this device; nothing is uploaded.'**
  String get musicIntro;

  /// No description provided for @musicPickAudio.
  ///
  /// In en, this message translates to:
  /// **'Choose audio'**
  String get musicPickAudio;

  /// No description provided for @musicModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Transcription model'**
  String get musicModelLabel;

  /// No description provided for @musicNoModels.
  ///
  /// In en, this message translates to:
  /// **'No music transcription model is downloaded yet. Basic Pitch is about 110 KB.'**
  String get musicNoModels;

  /// No description provided for @musicTranscribe.
  ///
  /// In en, this message translates to:
  /// **'Transcribe to notes'**
  String get musicTranscribe;

  /// No description provided for @musicWorking.
  ///
  /// In en, this message translates to:
  /// **'Transcribing… MT3 and Piano Transcription can take several minutes on a CPU.'**
  String get musicWorking;

  /// No description provided for @musicNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes found.'**
  String get musicNoNotes;

  /// No description provided for @musicSaveMidi.
  ///
  /// In en, this message translates to:
  /// **'Save MIDI'**
  String get musicSaveMidi;

  /// No description provided for @musicSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Save MIDI file'**
  String get musicSaveAs;

  /// No description provided for @modelsFilterMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get modelsFilterMusic;

  /// No description provided for @modelsUseMusic.
  ///
  /// In en, this message translates to:
  /// **'audio to MIDI'**
  String get modelsUseMusic;

  /// No description provided for @musicResult.
  ///
  /// In en, this message translates to:
  /// **'{notes} notes up to {seconds} s, transcribed in {elapsed} s'**
  String musicResult(int notes, String seconds, String elapsed);

  /// No description provided for @musicInstruments.
  ///
  /// In en, this message translates to:
  /// **'Instruments: {names}'**
  String musicInstruments(String names);

  /// No description provided for @musicSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String musicSavedTo(String path);

  /// No description provided for @musicFailed.
  ///
  /// In en, this message translates to:
  /// **'Music transcription failed: {error}'**
  String musicFailed(String error);

  /// No description provided for @settingsLocalHttpLlm.
  ///
  /// In en, this message translates to:
  /// **'Local model server (Ollama)'**
  String get settingsLocalHttpLlm;

  /// No description provided for @settingsLocalHttpLlmOff.
  ///
  /// In en, this message translates to:
  /// **'Off — configure a model server on this device'**
  String get settingsLocalHttpLlmOff;

  /// No description provided for @settingsLocalHttpLlmHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Use a model server on this device at 127.0.0.1 or ::1. Remote hosts and redirects are blocked. For Ollama, disable cloud features with OLLAMA_NO_CLOUD=1 and restart the server before use. A separately managed local server controls its own network access.'**
  String get settingsLocalHttpLlmHelp;

  /// No description provided for @settingsLocalHttpKeyOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional for local servers'**
  String get settingsLocalHttpKeyOptional;

  /// No description provided for @settingsLocalHttpServer.
  ///
  /// In en, this message translates to:
  /// **'Local HTTP server'**
  String get settingsLocalHttpServer;

  /// No description provided for @outputCleanupLlmModeLocalServer.
  ///
  /// In en, this message translates to:
  /// **'Local server'**
  String get outputCleanupLlmModeLocalServer;

  /// No description provided for @outputCleanupLlmModeLocalServerHelp.
  ///
  /// In en, this message translates to:
  /// **'Run {model} through a model server on this device.'**
  String outputCleanupLlmModeLocalServerHelp(String model);

  /// No description provided for @settingsLocalHttpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use http://127.0.0.1 or http://[::1] and a local model. Cloud models are unavailable.'**
  String get settingsLocalHttpInvalid;

  /// No description provided for @aiTransparencyLiteBody.
  ///
  /// In en, this message translates to:
  /// **'CrisperWeaver Lite processes speech, text, documents, and embeddings using models on your device. Remote transcription, synthesis, translation, and cloud language-model services are disabled in this build. Optional local model servers must run on the same device; separately managed servers control their own network access. Model files are used for on-device processing. AI-generated audio and text carry disclosure and provenance markings. Speaker enrollment requires consent. See About for details.'**
  String get aiTransparencyLiteBody;

  /// No description provided for @outputSummarizeLiteUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Configure an on-device GGUF model or a local model server in Settings to generate summaries.'**
  String get outputSummarizeLiteUnconfigured;

  /// No description provided for @aiTransparencyLiteWebNote.
  ///
  /// In en, this message translates to:
  /// **'CrisperWeaver Lite runs speech recognition with CrispASR WASM or ONNX Runtime Web, and speech synthesis with CrispASR WASM, locally in your browser. Model weights and pronunciation resources are downloaded and cached on first use. Your audio and text are not uploaded for processing. Remote AI services are disabled. Browser models support segment timestamps; native advanced features are available in the desktop app.'**
  String get aiTransparencyLiteWebNote;

  /// No description provided for @menuLiveCaptions.
  ///
  /// In en, this message translates to:
  /// **'Live captions & translation'**
  String get menuLiveCaptions;

  /// No description provided for @liveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live captions & translation'**
  String get liveTitle;

  /// No description provided for @liveIntro.
  ///
  /// In en, this message translates to:
  /// **'Transcribe a talk or discussion as it happens and translate every sentence — fullscreen, in large type, one colour per language. Everything runs on this device.'**
  String get liveIntro;

  /// No description provided for @liveStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get liveStart;

  /// No description provided for @liveStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get liveStop;

  /// No description provided for @liveSpokenLanguage.
  ///
  /// In en, this message translates to:
  /// **'Spoken language'**
  String get liveSpokenLanguage;

  /// No description provided for @liveDetectAuto.
  ///
  /// In en, this message translates to:
  /// **'Detect automatically'**
  String get liveDetectAuto;

  /// No description provided for @liveFixedLanguage.
  ///
  /// In en, this message translates to:
  /// **'One fixed language'**
  String get liveFixedLanguage;

  /// No description provided for @liveRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation paths'**
  String get liveRoutesTitle;

  /// No description provided for @liveRoutesHelp.
  ///
  /// In en, this message translates to:
  /// **'For each spoken language, choose the languages it is translated into. A language without targets is only transcribed.'**
  String get liveRoutesHelp;

  /// No description provided for @liveAddSpokenLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add spoken language'**
  String get liveAddSpokenLanguage;

  /// No description provided for @liveOtherLanguages.
  ///
  /// In en, this message translates to:
  /// **'Any other language'**
  String get liveOtherLanguages;

  /// No description provided for @liveTranscribeOnly.
  ///
  /// In en, this message translates to:
  /// **'transcribe only'**
  String get liveTranscribeOnly;

  /// No description provided for @liveAddTarget.
  ///
  /// In en, this message translates to:
  /// **'Add target language'**
  String get liveAddTarget;

  /// No description provided for @livePresets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get livePresets;

  /// No description provided for @liveModelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get liveModelsTitle;

  /// No description provided for @liveRecognizer.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition'**
  String get liveRecognizer;

  /// No description provided for @liveTranslator.
  ///
  /// In en, this message translates to:
  /// **'Translator'**
  String get liveTranslator;

  /// No description provided for @liveNoTranslator.
  ///
  /// In en, this message translates to:
  /// **'None — transcribe only'**
  String get liveNoTranslator;

  /// No description provided for @liveAppDefaultModel.
  ///
  /// In en, this message translates to:
  /// **'App default ({model})'**
  String liveAppDefaultModel(String model);

  /// No description provided for @liveLanguageDetection.
  ///
  /// In en, this message translates to:
  /// **'Language detection'**
  String get liveLanguageDetection;

  /// No description provided for @liveLidAuto.
  ///
  /// In en, this message translates to:
  /// **'Best available'**
  String get liveLidAuto;

  /// No description provided for @liveLidAudio.
  ///
  /// In en, this message translates to:
  /// **'From the audio (LID model)'**
  String get liveLidAudio;

  /// No description provided for @liveLidText.
  ///
  /// In en, this message translates to:
  /// **'From the transcript text'**
  String get liveLidText;

  /// No description provided for @liveLidRecognizer.
  ///
  /// In en, this message translates to:
  /// **'As reported by the recogniser'**
  String get liveLidRecognizer;

  /// No description provided for @liveLidHelp.
  ///
  /// In en, this message translates to:
  /// **'Audio detection decides before transcribing and works with every recogniser. Text detection needs a multilingual recogniser such as Parakeet v3, but is nearly free.'**
  String get liveLidHelp;

  /// No description provided for @liveNoModelsHint.
  ///
  /// In en, this message translates to:
  /// **'Recommended downloads: Parakeet TDT 0.6B v3 (25 European languages) for recognition, M2M-100 418M or Hy-MT2 1.8B for translation, ECAPA-TDNN or CLD3 for language detection.'**
  String get liveNoModelsHint;

  /// No description provided for @liveOpenModels.
  ///
  /// In en, this message translates to:
  /// **'Open Models'**
  String get liveOpenModels;

  /// No description provided for @liveAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio input'**
  String get liveAudioTitle;

  /// No description provided for @liveMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get liveMicrophone;

  /// No description provided for @liveSystemAudio.
  ///
  /// In en, this message translates to:
  /// **'System audio'**
  String get liveSystemAudio;

  /// No description provided for @liveReplayFile.
  ///
  /// In en, this message translates to:
  /// **'Replay a recording'**
  String get liveReplayFile;

  /// No description provided for @liveReplayHelp.
  ///
  /// In en, this message translates to:
  /// **'Plays an audio file in real time as if it were live — for rehearsing a setup.'**
  String get liveReplayHelp;

  /// No description provided for @liveDisplayTitle.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get liveDisplayTitle;

  /// No description provided for @liveFontSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get liveFontSize;

  /// No description provided for @liveLayoutStacked.
  ///
  /// In en, this message translates to:
  /// **'Stacked'**
  String get liveLayoutStacked;

  /// No description provided for @liveLayoutColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get liveLayoutColumns;

  /// No description provided for @glossaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation glossary'**
  String get glossaryTitle;

  /// No description provided for @glossaryButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Glossary} =1{Glossary (1 term)} other{Glossary ({count} terms)}}'**
  String glossaryButton(int count);

  /// No description provided for @glossaryHelp.
  ///
  /// In en, this message translates to:
  /// **'Terms that must always be translated the same way. Translation LLMs are told the pairs; other translators get the term swapped in after translation. Leave the language codes empty to apply a pair in every direction.'**
  String get glossaryHelp;

  /// No description provided for @glossarySource.
  ///
  /// In en, this message translates to:
  /// **'Source term'**
  String get glossarySource;

  /// No description provided for @glossaryTarget.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get glossaryTarget;

  /// No description provided for @glossaryFrom.
  ///
  /// In en, this message translates to:
  /// **'from'**
  String get glossaryFrom;

  /// No description provided for @glossaryTo.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get glossaryTo;

  /// No description provided for @glossaryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add term'**
  String get glossaryAdd;

  /// No description provided for @liveLayoutFaceToFace.
  ///
  /// In en, this message translates to:
  /// **'Face to face'**
  String get liveLayoutFaceToFace;

  /// No description provided for @liveFaceToFaceHelp.
  ///
  /// In en, this message translates to:
  /// **'For two people across a table: the screen is split, the top half turned towards the person opposite. Each half shows the conversation in its language; the detected language of each sentence decides which side gets the translation.'**
  String get liveFaceToFaceHelp;

  /// No description provided for @liveFaceBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom half (language A)'**
  String get liveFaceBottom;

  /// No description provided for @liveFaceTop.
  ///
  /// In en, this message translates to:
  /// **'Top half, turned (language B)'**
  String get liveFaceTop;

  /// No description provided for @liveDubTitle.
  ///
  /// In en, this message translates to:
  /// **'Spoken translation'**
  String get liveDubTitle;

  /// No description provided for @liveDubHelp.
  ///
  /// In en, this message translates to:
  /// **'Speak each finished translation aloud with a downloaded text-to-speech model (Kokoro or Piper are fast enough). Sentences are spoken one after another, never overlapping.'**
  String get liveDubHelp;

  /// No description provided for @liveDubEnable.
  ///
  /// In en, this message translates to:
  /// **'Speak translations aloud'**
  String get liveDubEnable;

  /// No description provided for @liveDubLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language to speak'**
  String get liveDubLanguage;

  /// No description provided for @liveDubMuteCapture.
  ///
  /// In en, this message translates to:
  /// **'Mute the input while speaking'**
  String get liveDubMuteCapture;

  /// No description provided for @liveDubMuteCaptureHelp.
  ///
  /// In en, this message translates to:
  /// **'The recogniser hears silence while a translation plays, so the microphone or system audio does not pick the dub up and translate it again. Use headphones to keep listening during the dub.'**
  String get liveDubMuteCaptureHelp;

  /// No description provided for @liveDubActive.
  ///
  /// In en, this message translates to:
  /// **'Speaking translations: {model}'**
  String liveDubActive(String model);

  /// No description provided for @liveSaveAudio.
  ///
  /// In en, this message translates to:
  /// **'Keep the session audio in History'**
  String get liveSaveAudio;

  /// No description provided for @liveSaveAudioHelp.
  ///
  /// In en, this message translates to:
  /// **'Saves the captured audio (and the spoken translations) as WAV next to the History entry, about 115 MB per hour.'**
  String get liveSaveAudioHelp;

  /// No description provided for @workspaceAudioInput.
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get workspaceAudioInput;

  /// No description provided for @workspaceAudioDub.
  ///
  /// In en, this message translates to:
  /// **'Play spoken translation'**
  String get workspaceAudioDub;

  /// No description provided for @liveShowSource.
  ///
  /// In en, this message translates to:
  /// **'Show the spoken-language transcript'**
  String get liveShowSource;

  /// No description provided for @liveShowDrafts.
  ///
  /// In en, this message translates to:
  /// **'Show the sentence in progress'**
  String get liveShowDrafts;

  /// No description provided for @liveDarkBackground.
  ///
  /// In en, this message translates to:
  /// **'Dark background'**
  String get liveDarkBackground;

  /// No description provided for @liveWaiting.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get liveWaiting;

  /// No description provided for @liveLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading models…'**
  String get liveLoading;

  /// No description provided for @liveFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen (F)'**
  String get liveFullscreen;

  /// No description provided for @liveCopyTranscript.
  ///
  /// In en, this message translates to:
  /// **'Copy transcript'**
  String get liveCopyTranscript;

  /// No description provided for @liveCopied.
  ///
  /// In en, this message translates to:
  /// **'Transcript copied'**
  String get liveCopied;

  /// No description provided for @liveClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the screen'**
  String get liveClear;

  /// No description provided for @liveSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text (−)'**
  String get liveSmaller;

  /// No description provided for @liveLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger text (+)'**
  String get liveLarger;

  /// No description provided for @liveToggleLayout.
  ///
  /// In en, this message translates to:
  /// **'Switch layout (L)'**
  String get liveToggleLayout;

  /// No description provided for @liveSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get liveSetup;

  /// No description provided for @liveBehind.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s behind'**
  String liveBehind(String seconds);

  /// No description provided for @liveKeyboardHint.
  ///
  /// In en, this message translates to:
  /// **'F fullscreen · + − text size · L layout · S source · Esc stop'**
  String get liveKeyboardHint;

  /// No description provided for @liveNotOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Live translation runs in the desktop and mobile apps.'**
  String get liveNotOnWeb;

  /// No description provided for @liveVisibleLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages on screen'**
  String get liveVisibleLanguages;

  /// No description provided for @livePauseMs.
  ///
  /// In en, this message translates to:
  /// **'Pause that ends a sentence block: {ms} ms'**
  String livePauseMs(int ms);

  /// No description provided for @liveTargetsFor.
  ///
  /// In en, this message translates to:
  /// **'Translate {lang} into'**
  String liveTargetsFor(String lang);

  /// No description provided for @liveRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get liveRemove;

  /// No description provided for @liveSavedToHistory.
  ///
  /// In en, this message translates to:
  /// **'Session saved to History'**
  String get liveSavedToHistory;

  /// No description provided for @liveOpenInHistory.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get liveOpenInHistory;

  /// No description provided for @liveOpusMtTitle.
  ///
  /// In en, this message translates to:
  /// **'Fast translation (Opus-MT)'**
  String get liveOpusMtTitle;

  /// No description provided for @liveOpusMtHelp.
  ///
  /// In en, this message translates to:
  /// **'Small models for one language direction each — the fastest live translator, with better text than M2M-100. Directions without one use the translator above.'**
  String get liveOpusMtHelp;

  /// No description provided for @liveOpusMtViaEnglish.
  ///
  /// In en, this message translates to:
  /// **'via English'**
  String get liveOpusMtViaEnglish;

  /// No description provided for @liveOpusMtFallback.
  ///
  /// In en, this message translates to:
  /// **'translator above'**
  String get liveOpusMtFallback;

  /// No description provided for @liveOpusMtDownload.
  ///
  /// In en, this message translates to:
  /// **'Download {count} Opus-MT models (~{mb} MB)'**
  String liveOpusMtDownload(int count, int mb);

  /// No description provided for @liveOpusMtDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}…'**
  String liveOpusMtDownloading(String name);

  /// No description provided for @liveReviseLabel.
  ///
  /// In en, this message translates to:
  /// **'Second pass — better translation a few seconds later'**
  String get liveReviseLabel;

  /// No description provided for @liveReviseOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get liveReviseOff;

  /// No description provided for @liveReviseHelp.
  ///
  /// In en, this message translates to:
  /// **'A translation LLM (Hy-MT2, Index-Translate) re-translates each finished paragraph with its context and replaces the fast lines (marked ✓). Needs a fast computer.'**
  String get liveReviseHelp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
