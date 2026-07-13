import 'package:flutter_test/flutter_test.dart';
import 'package:kosher_dart/kosher_dart.dart';
import 'package:maaser_tracker/utils/hebrew_calendar.dart';

void main() {
  group('jewishMonthsForYear', () {
    test('returns all 12 months in calendar order for a regular year', () {
      final months = jewishMonthsForYear(5785);

      expect(months, hasLength(12));
      expect(months.first, JewishDate.TISHREI);
      expect(months[5], JewishDate.ADAR);
      expect(months[6], JewishDate.NISSAN);
      expect(months.last, JewishDate.ELUL);
    });

    test('includes both Adars in a leap year', () {
      final months = jewishMonthsForYear(5784);

      expect(months, hasLength(13));
      expect(
          months,
          containsAllInOrder([
            JewishDate.ADAR,
            JewishDate.ADAR_II,
            JewishDate.NISSAN,
          ]));
    });
  });
}
