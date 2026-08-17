// lib/core/localization/app_translations.dart
import 'package:get/get.dart';
import 'en_us.dart';
import 'ur_pk.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': enUs,
    'ur_PK': urPk,
  };
}