import 'package:kosher_dart/kosher_dart.dart';

/// Returns every month in a Jewish year in calendar order, Tishrei through Elul.
List<int> jewishMonthsForYear(int year) {
  final date = JewishDate()..setJewishDate(year, JewishDate.TISHREI, 1);
  final adar = date.isJewishLeapYear() ? JewishDate.ADAR_II : JewishDate.ADAR;

  return <int>[
    for (var month = JewishDate.TISHREI; month <= adar; month++) month,
    for (var month = JewishDate.NISSAN; month <= JewishDate.ELUL; month++)
      month,
  ];
}
