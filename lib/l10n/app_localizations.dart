import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ar'),
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appName': 'Hydro Reminder',
      'home': 'Home',
      'statistics': 'Statistics',
      'settings': 'Settings',
      'dailyGoal': 'Daily Goal',
      'todayProgress': "Today's Progress",
      'addWater': 'Add Water',
      'smallCup': 'Small Cup',
      'mediumCup': 'Medium Cup',
      'largeCup': 'Large Cup',
      'bottle': 'Bottle',
      'ml': 'ml',
      'cups': 'cups',
      'reminders': 'Reminders',
      'reminderInterval': 'Reminder Interval',
      'startTime': 'Start Time',
      'endTime': 'End Time',
      'enableReminders': 'Enable Reminders',
      'weeklyStats': 'Weekly Stats',
      'monthlyStats': 'Monthly Stats',
      'average': 'Average',
      'bestDay': 'Best Day',
      'language': 'Language',
      'darkMode': 'Dark Mode',
      'removeAds': 'Remove Ads',
      'restorePurchases': 'Restore Purchases',
      'rateApp': 'Rate App',
      'shareApp': 'Share App',
      'contactUs': 'Contact Us',
      'about': 'About',
      'goalReached': 'Goal Reached!',
      'keepItUp': 'Keep it up!',
      'drinkWater': 'Time to drink water!',
      'stayHydrated': 'Stay hydrated for better health',
      'goalReachedDays': 'Goal Reached Days',
      'total': 'Total',
      'version': 'Version',
      'minutes': 'minutes',
      'hour': 'hour',
      'hours': 'hours',
      'upgradeDescription': 'Unlock premium features and support development',
      'noAds': 'No Ads',
      'noAdsDescription': 'Enjoy the app without any advertisements',
      'supportDeveloper': 'Support Developer',
      'supportDeveloperDescription': 'Help us continue improving the app',
      'oneTimePurchase': 'One-Time Purchase',
      'oneTimePurchaseDescription': 'Pay once, enjoy forever. No subscriptions',
      'upgradeToPro': 'Upgrade to Pro',
    },
    'ar': {
      'appName': 'مذكر الماء',
      'home': 'الرئيسية',
      'statistics': 'الإحصائيات',
      'settings': 'الإعدادات',
      'dailyGoal': 'الهدف اليومي',
      'todayProgress': 'تقدم اليوم',
      'addWater': 'إضافة ماء',
      'smallCup': 'كوب صغير',
      'mediumCup': 'كوب متوسط',
      'largeCup': 'كوب كبير',
      'bottle': 'زجاجة',
      'ml': 'مل',
      'cups': 'أكواب',
      'reminders': 'التذكيرات',
      'reminderInterval': 'فترة التذكير',
      'startTime': 'وقت البدء',
      'endTime': 'وقت الانتهاء',
      'enableReminders': 'تفعيل التذكيرات',
      'weeklyStats': 'إحصائيات أسبوعية',
      'monthlyStats': 'إحصائيات شهرية',
      'average': 'المعدل',
      'bestDay': 'أفضل يوم',
      'language': 'اللغة',
      'darkMode': 'الوضع الداكن',
      'removeAds': 'إزالة الإعلانات',
      'restorePurchases': 'استعادة المشتريات',
      'rateApp': 'تقييم التطبيق',
      'shareApp': 'مشاركة التطبيق',
      'contactUs': 'تواصل معنا',
      'about': 'حول',
      'goalReached': 'تم تحقيق الهدف!',
      'keepItUp': 'استمر!',
      'drinkWater': 'حان وقت شرب الماء!',
      'stayHydrated': 'حافظ على ترطيب جسمك لصحة أفضل',
      'goalReachedDays': 'أيام تحقيق الهدف',
      'total': 'الإجمالي',
      'version': 'الإصدار',
      'minutes': 'دقيقة',
      'hour': 'ساعة',
      'hours': 'ساعات',
      'upgradeDescription': 'افتح المميزات المتقدمة وادعم التطوير',
      'noAds': 'بدون إعلانات',
      'noAdsDescription': 'استمتع بالتطبيق بدون أي إعلانات',
      'supportDeveloper': 'دعم المطور',
      'supportDeveloperDescription': 'ساعدنا في الاستمرار بتحسين التطبيق',
      'oneTimePurchase': 'شراء لمرة واحدة',
      'oneTimePurchaseDescription': 'ادفع مرة واحدة، استمتع للأبد. بدون اشتراكات',
      'upgradeToPro': 'الترقية إلى Pro',
    },
  };

  String _translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  String get appName => _translate('appName');
  String get home => _translate('home');
  String get statistics => _translate('statistics');
  String get settings => _translate('settings');
  String get dailyGoal => _translate('dailyGoal');
  String get todayProgress => _translate('todayProgress');
  String get addWater => _translate('addWater');
  String get smallCup => _translate('smallCup');
  String get mediumCup => _translate('mediumCup');
  String get largeCup => _translate('largeCup');
  String get bottle => _translate('bottle');
  String get ml => _translate('ml');
  String get cups => _translate('cups');
  String get reminders => _translate('reminders');
  String get reminderInterval => _translate('reminderInterval');
  String get startTime => _translate('startTime');
  String get endTime => _translate('endTime');
  String get enableReminders => _translate('enableReminders');
  String get weeklyStats => _translate('weeklyStats');
  String get monthlyStats => _translate('monthlyStats');
  String get average => _translate('average');
  String get bestDay => _translate('bestDay');
  String get language => _translate('language');
  String get darkMode => _translate('darkMode');
  String get removeAds => _translate('removeAds');
  String get restorePurchases => _translate('restorePurchases');
  String get rateApp => _translate('rateApp');
  String get shareApp => _translate('shareApp');
  String get contactUs => _translate('contactUs');
  String get about => _translate('about');
  String get goalReached => _translate('goalReached');
  String get keepItUp => _translate('keepItUp');
  String get drinkWater => _translate('drinkWater');
  String get stayHydrated => _translate('stayHydrated');
  String get goalReachedDays => _translate('goalReachedDays');
  String get total => _translate('total');
  String get version => _translate('version');
  String get minutes => _translate('minutes');
  String get hour => _translate('hour');
  String get hours => _translate('hours');
  String get upgradeDescription => _translate('upgradeDescription');
  String get noAds => _translate('noAds');
  String get noAdsDescription => _translate('noAdsDescription');
  String get supportDeveloper => _translate('supportDeveloper');
  String get supportDeveloperDescription => _translate('supportDeveloperDescription');
  String get oneTimePurchase => _translate('oneTimePurchase');
  String get oneTimePurchaseDescription => _translate('oneTimePurchaseDescription');
  String get upgradeToPro => _translate('upgradeToPro');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
