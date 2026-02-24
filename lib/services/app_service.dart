import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AppService {
  static final AppService _instance = AppService._internal();
  factory AppService() => _instance;
  AppService._internal();

  // App Store / Play Store URLs
  // TODO: Update after App Store approval
  static const String _appStoreId = '0000000000';
  static const String _playStoreId = 'com.mohammedabdullah.hydroreminder';

  // Legal URLs
  static const String privacyPolicyUrl = 'https://vip1981111.github.io/hydro-reminder/privacy-policy.html';
  static const String termsOfServiceUrl = 'https://vip1981111.github.io/hydro-reminder/terms-of-service.html';

  // Contact email
  static const String contactEmail = 'vip1981.1@gmail.com';

  /// Share the app with others
  Future<void> shareApp() async {
    const String message =
        'Stay hydrated with Hydro Reminder! 💧\n\n'
        'Track your daily water intake and get smart reminders.\n\n'
        'Download now:\n'
        'iOS: https://apps.apple.com/app/id$_appStoreId\n'
        'Android: https://play.google.com/store/apps/details?id=$_playStoreId';

    await Share.share(message, subject: 'Hydro Reminder - Water Tracker');
  }

  /// Open app store for rating
  Future<bool> rateApp() async {
    Uri storeUri;

    if (Platform.isIOS || Platform.isMacOS) {
      storeUri = Uri.parse(
        'https://apps.apple.com/app/id$_appStoreId?action=write-review',
      );
    } else if (Platform.isAndroid) {
      storeUri = Uri.parse(
        'https://play.google.com/store/apps/details?id=$_playStoreId',
      );
    } else {
      return false;
    }

    if (await canLaunchUrl(storeUri)) {
      await launchUrl(storeUri, mode: LaunchMode.externalApplication);
      return true;
    }
    return false;
  }

  /// Open email client to contact support
  Future<bool> contactUs({String? subject, String? body}) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: contactEmail,
      query: _encodeQueryParameters({
        'subject': subject ?? 'Hydro Reminder Feedback',
        if (body != null) 'body': body,
      }),
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
      return true;
    }
    return false;
  }

  /// Open a URL in the browser
  Future<bool> openUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    }
    return false;
  }

  /// Open privacy policy
  Future<bool> openPrivacyPolicy() async {
    return openUrl(privacyPolicyUrl);
  }

  /// Open terms of service
  Future<bool> openTermsOfService() async {
    return openUrl(termsOfServiceUrl);
  }

  /// Encode query parameters for email URI
  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  /// Get app version info
  String getAppVersion() {
    return '1.0.0';
  }

  /// Get build number
  String getBuildNumber() {
    return '1';
  }
}
