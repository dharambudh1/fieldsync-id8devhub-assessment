import 'package:get/get.dart';

import 'en_us.dart';
import 'gu_in.dart';
import 'hi_in.dart';

/// GetX translation bundle supporting English, Hindi, and Gujarati.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': enUS,
    'hi_IN': hiIN,
    'gu_IN': guIN,
  };
}
