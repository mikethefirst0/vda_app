part of 'main.dart';

/// Device-only preference: unlock the app UI with the system biometric prompt.
/// Like the password, it only gates the interface; the vault key is unchanged.
const biometricKey = '_biometric';
const biometricChannel = MethodChannel('opora/biometrics');

/// Biometric unlock is honoured only while the app password is set.
bool biometricEnabled() =>
    v.get(biometricKey) == true && v.get('_lock') != null;

enum BiometricOutcome { success, cancelled, error }

/// True when this device can ask for a fingerprint or face (Android 9+).
/// On platforms without the native channel this is simply false.
Future<bool> biometricAvailable() async {
  try {
    return await biometricChannel.invokeMethod<bool>('available') == true;
  } on MissingPluginException {
    return false;
  } catch (_) {
    return false;
  }
}

/// Shows the system prompt. Cancelling or any failure is a normal outcome.
Future<BiometricOutcome> biometricUnlock() async {
  try {
    final r = await biometricChannel.invokeMethod<String>('authenticate');
    return switch (r) {
      'ok' => BiometricOutcome.success,
      'cancelled' => BiometricOutcome.cancelled,
      _ => BiometricOutcome.error,
    };
  } on MissingPluginException {
    return BiometricOutcome.error;
  } catch (_) {
    return BiometricOutcome.error;
  }
}

/// «Вход по отпечатку» switch in the Privacy section. Hidden until a password
/// is set and the device reports an enrolled biometric; stays visible when
/// enabled but the sensor later disappears so it can be turned off.
class BiometricTile extends StatefulWidget {
  const BiometricTile({super.key});
  @override
  State<BiometricTile> createState() => _BiometricTileState();
}

class _BiometricTileState extends State<BiometricTile> {
  bool? available;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    // The tile is const and the settings page rebuilds through `v`; listen to
    // the vault so the switch reflects changes made here or by password removal.
    v.addListener(_onVault);
    biometricAvailable().then((ok) {
      if (mounted) {
        setState(() => available = ok);
      }
    });
  }

  @override
  void dispose() {
    v.removeListener(_onVault);
    super.dispose();
  }

  void _onVault() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> toggle(bool on) async {
    if (busy) {
      return;
    }
    if (!on) {
      pref(biometricKey, null);
      return;
    }
    setState(() => busy = true);
    final outcome = await biometricUnlock();
    if (!mounted) {
      return;
    }
    setState(() => busy = false);
    switch (outcome) {
      case BiometricOutcome.success:
        pref(biometricKey, true);
        say('Вход по отпечатку включён');
      case BiometricOutcome.cancelled:
        say('Вход по отпечатку не включён');
      case BiometricOutcome.error:
        say('Отпечаток не подтверждён. Вход по паролю работает как раньше.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final on = biometricEnabled();
    if (v.get('_lock') == null || (available != true && !on)) {
      return const SizedBox.shrink();
    }
    final ready = available == true;
    return SwitchListTile(
      key: const ValueKey('biometric-switch'),
      title: const Text('Вход по отпечатку'),
      subtitle: Text(
        ready
            ? 'Быстрый вход на этом устройстве. Пароль остаётся запасным входом.'
            : 'Отпечаток сейчас недоступен. Вход по паролю работает как раньше.',
      ),
      value: on,
      onChanged: busy ? null : toggle,
    );
  }
}
