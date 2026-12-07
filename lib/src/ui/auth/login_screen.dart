import 'package:hodour/src/imports/imports.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/privacy_policy_button.dart';
import 'providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _workspace = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  @override
  void dispose() {
    _workspace.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    ref.read(authControllerProvider.notifier).login(
        workspace: _workspace.text,
        email: _email.text,
        password: _password.text);
  }

  String? _validateCompanyCode(String? value) =>
      RegExp(r'^[a-z0-9][a-z0-9-]{1,62}$')
              .hasMatch(value?.trim().toLowerCase() ?? '')
          ? null
          : 'auth.company_code_invalid'.tr();

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'auth.email_required'.tr();
    if (email.length > 254 || !AppUtils.isValidEmail(email)) {
      return 'auth.email_invalid'.tr();
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'auth.password_required'.tr();
    return value.length > 128 ? 'auth.password_too_long'.tr() : null;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final p = context.hodor;
    final t = context.hodorText;
    return AppScaffold(
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: AutofillGroup(
          child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      label: 'Hodour',
                      image: true,
                      child: const AppLogo(size: 54),
                    ),
                  ).riseIn(0),
                  const SizedBox(height: 26),
                  GlassCard(
                    radius: 34,
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GradientText('design.portal'.tr(),
                            style: t.label.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2)),
                        const SizedBox(height: 8),
                        Semantics(
                          header: true,
                          child: Text('auth.log_in'.tr(),
                              style: t.h1.copyWith(fontSize: 36)),
                        ),
                        const SizedBox(height: 8),
                        Text('auth.log_in_subtitle'.tr(),
                            style:
                                t.body.copyWith(fontSize: 15, color: p.muted)),
                        const SizedBox(height: 22),
                        HodorField(
                            label: 'auth.company_code'.tr(),
                            icon: 'building',
                            controller: _workspace,
                            enabled: !state.isLoading,
                            textInputAction: TextInputAction.next,
                            validator: _validateCompanyCode),
                        const SizedBox(height: 14),
                        HodorField(
                            label: 'auth.email'.tr(),
                            icon: 'mail',
                            controller: _email,
                            enabled: !state.isLoading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.username],
                            validator: _validateEmail),
                        const SizedBox(height: 14),
                        HodorField(
                            label: 'auth.password'.tr(),
                            icon: 'lock',
                            password: true,
                            controller: _password,
                            enabled: !state.isLoading,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            validator: _validatePassword,
                            onFieldSubmitted: (_) => _submit()),
                        const SizedBox(height: 22),
                        if (state case RequestFailure(:final failure)) ...[
                          Semantics(
                              liveRegion: true,
                              child: Text(failure.message,
                                  style: t.small.copyWith(
                                      color: p.danger,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700))),
                          const SizedBox(height: 14),
                        ],
                        AppButton(
                          label: 'auth.sign_in'.tr(),
                          isFullWidth: true,
                          height: ButtonSize.large,
                          isLoading: state.isLoading,
                          suffixIcon: GradientButton.arrowCircle(),
                          onPressed: state.isLoading ? null : _submit,
                        ),
                      ],
                    ),
                  ).riseIn(1),
                  const SizedBox(height: 24),
                  Text('auth.contact_hr'.tr(),
                          textAlign: TextAlign.center,
                          style: t.body.copyWith(fontSize: 14))
                      .riseIn(2),
                  const SizedBox(height: 6),
                  const PrivacyPolicyButton().riseIn(3),
                ],
              ))),
    ))));
  }
}
