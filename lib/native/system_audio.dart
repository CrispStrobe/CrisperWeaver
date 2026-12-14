// The operating system's own audio decoder, mainly for AAC (.m4a / .aac /
// .mp4): the app bundles no AAC codec. AudioToolbox on macOS and iOS, Media
// Foundation on Windows. Android decodes through MediaCodec (MainActivity.kt)
// and Linux through ffmpeg or GStreamer if installed; see AudioService.
export 'system_audio_native.dart'
    if (dart.library.js_interop) 'system_audio_stub.dart';
