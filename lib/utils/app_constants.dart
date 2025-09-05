import 'package:myapp/models/plot.dart';

class AppConstants {
  static const List<String> amenities = [
    'Road',
    'Wall',
    'Water',
    'Electricity',
    'Security',
    'Drainage',
    'Street Lights',
    'Garden',
    'Play Area',
    'Gated Community',
  ];

  static const List<ZoneType> zoneTypes = [
    ZoneType.residential,
    ZoneType.commercial,
    ZoneType.industrial,
    ZoneType.agricultural,
    ZoneType.greenZone,
    ZoneType.psp,
    ZoneType.recreational,
    ZoneType.tAndC,
  ];

  static const List<String> jvRatioOptions = [
    '50-50',
    '60-40',
    '70-30',
    'Manual',
  ];

  static const List<String> contactPreferences = [
    'Builder',
    'Investor',
    'Both',
  ];

  static const List<String> contactMethods = ['Call', 'Email', 'WhatsApp'];
}

extension StringCasingExtension on String {
  String toCapitalized() =>
      length > 0 ? '${this[0].toUpperCase()}${substring(1).toLowerCase()}' : '';
  String toTitleCase() => replaceAll(
    RegExp(r'[_]'),
    ' ',
  ).split(' ').map((str) => str.toCapitalized()).join(' ');
}
