import 'package:hodour/src/imports/imports.dart';

const _privacyPolicyUrl = 'https://wallstreetwsc.com/hodour-hr/privacy-policy';

/// Opens the privacy policy in the browser, with a toast on failure.
Future<void> openPrivacyPolicy() async {
  final result = await UrlLauncherService.instance.launch(_privacyPolicyUrl);
  result.fold(
      (failure) => showGlobalToast(message: failure.message, status: 'warning'),
      (_) {});
}

/// "Privacy policy" link, or a security-list row when [row] is set.
class PrivacyPolicyButton extends StatelessWidget {
  const PrivacyPolicyButton({super.key, this.row = false});
  final bool row;

  @override
  Widget build(BuildContext context) => row
      ? HodorListRow(
          icon: 'shield',
          title: 'auth.privacy_policy'.tr(),
          titleColor: context.hodor.link,
          onTap: openPrivacyPolicy)
      : Center(
          child: TextButton(
            onPressed: openPrivacyPolicy,
            child: Text('auth.privacy_policy'.tr(),
                style: context.hodorText.link.copyWith(fontSize: 17)),
          ),
        );
}
