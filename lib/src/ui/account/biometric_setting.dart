import 'package:hodour/src/imports/imports.dart';

class BiometricSetting extends StatefulWidget {
  const BiometricSetting({super.key});
  @override
  State<BiometricSetting> createState() => _BiometricSettingState();
}

class _BiometricSettingState extends State<BiometricSetting> {
  RequestState<bool> _state = const RequestLoading();
  bool _enabled = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final enabled = await AuthService.instance.biometricEnabled();
      if (mounted) {
        setState(() {
          _enabled = enabled;
          _state = RequestSuccess(enabled);
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _state = RequestFailure(Failure.fromException(error)));
      }
    }
  }

  Future<void> _change(bool enabled) async {
    setState(() => _state = const RequestLoading());
    final result = await AuthService.instance.setBiometricEnabled(enabled);
    if (!mounted) return;
    setState(() => _state = result.fold(RequestFailure.new, (_) {
          _enabled = enabled;
          return RequestSuccess(enabled);
        }));
  }

  /// A security-list row: chip, title, explanation and the toggle.
  @override
  Widget build(BuildContext context) {
    final t = context.hodorText;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        const IconChip('faceid', size: 46),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Text('auth.biometric_setting'.tr(),
                      style: t.value.copyWith(height: 1.3))),
              const SizedBox(width: 10),
              HodorToggle(
                  value: _enabled,
                  label: 'auth.biometric_setting'.tr(),
                  onChanged: _state.isLoading ? null : _change),
            ]),
            const SizedBox(height: 6),
            Text('auth.biometric_hint'.tr(),
                style: t.small.copyWith(fontSize: 12.5)),
            if (_state case RequestFailure(:final failure))
              Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                        failure is BiometricFailure
                            ? failure.message.tr()
                            : failure.message,
                        style: t.small.copyWith(color: context.hodor.danger)),
                  )),
          ]),
        ),
      ]),
    );
  }
}
