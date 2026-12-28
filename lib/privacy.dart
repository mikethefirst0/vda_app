part of 'main.dart';

const _privacyChannel = MethodChannel('opora/privacy');
bool? _previewApplied;

/// Whether the system app switcher must not show the app content.
///
/// Follows the password until the user makes an explicit choice.
bool get hidePreview =>
    v.get('_hide_preview') as bool? ?? v.get('_lock') != null;

bool get previewSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Sends the current choice to the platform when it has changed.
void syncPreview() {
  if (!previewSupported || _previewApplied == hidePreview) {
    return;
  }
  final hidden = hidePreview;
  _previewApplied = hidden;
  unawaited(_applyPreview(hidden));
}

Future<void> _applyPreview(bool hidden) async {
  try {
    await _privacyChannel.invokeMethod<void>('hidePreview', hidden);
  } catch (_) {
    // Forget the value so that the next vault change tries again.
    if (_previewApplied == hidden) {
      _previewApplied = null;
    }
  }
}

void listenPreview() {
  _previewApplied = null;
  v.addListener(syncPreview);
  syncPreview();
}

void stopPreview() => v.removeListener(syncPreview);
