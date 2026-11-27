import 'package:quartz_cron_descriptor/src/calendar_type.dart';

class QuartzCronDescriptor {
  final CalendarType calendarType;

  QuartzCronDescriptor({this.calendarType = CalendarType.gregorian});

  static const List<String> jalaliMonths = ['Farvardin', 'Ordibehesht', 'Khordad', 'Tir', 'Mordad', 'Shahrivar', 'Mehr', 'Aban', 'Azar', 'Dey', 'Bahman', 'Esfand'];

  static const List<String> gregorianMonths = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  static const Map<int, String> jalaliWeekdays = {1: 'Yekshanbe', 2: 'Doshanbe', 3: 'Seshanbe', 4: 'Chaharshanbe', 5: 'Panjshanbe', 6: 'Jome', 7: 'Shanbe'};

  static const Map<int, String> gregorianWeekdays = {1: 'Sunday', 2: 'Monday', 3: 'Tuesday', 4: 'Wednesday', 5: 'Thursday', 6: 'Friday', 7: 'Saturday'};

  List<String> get months => calendarType == CalendarType.jalali ? jalaliMonths : gregorianMonths;

  Map<int, String> get weekdays => calendarType == CalendarType.jalali ? jalaliWeekdays : gregorianWeekdays;

  static const Map<String, int> monthAliases = {'JAN': 1, 'FEB': 2, 'MAR': 3, 'APR': 4, 'MAY': 5, 'JUN': 6, 'JUL': 7, 'AUG': 8, 'SEP': 9, 'OCT': 10, 'NOV': 11, 'DEC': 12};

  static const Map<String, int> weekdayAliases = {'SUN': 1, 'MON': 2, 'TUE': 3, 'WED': 4, 'THU': 5, 'FRI': 6, 'SAT': 7};

  String describe(String expression) {
    final parts = expression.trim().split(RegExp(r'\s+'));

    if (parts.length != 6 && parts.length != 7) {
      throw FormatException('Invalid Quartz cron expression');
    }

    final seconds = parts[0];
    final minutes = parts[1];
    final hours = parts[2];
    final dayOfMonth = parts[3];
    final month = parts[4];
    final dayOfWeek = parts[5];

    if (seconds == '*' && minutes == '*' && hours == '*' && dayOfMonth == '*' && month == '*' && dayOfWeek == '?') {
      return 'Every second';
    }

    if (seconds == '0' && minutes == '*' && hours == '*' && dayOfMonth == '*' && month == '*' && dayOfWeek == '?') {
      return 'Every minute';
    }

    final result = <String>[];

    result.add(_describeSeconds(seconds));
    result.add(_describeMinutes(minutes));
    result.add(_describeHours(hours));

    if (dayOfMonth != '?') {
      result.add(_describeDayOfMonth(dayOfMonth));
    }

    if (month != '*') {
      result.add(_describeMonths(month));
    }

    if (dayOfWeek != '?') {
      result.add(_describeWeekdays(dayOfWeek));
    }

    return result.where((e) => e.isNotEmpty).join(', ');
  }

  String _describeSeconds(String value) {
    if (value == '*') return 'Every second';

    if (value.startsWith('*/')) {
      return 'Every ${value.substring(2)} seconds';
    }

    if (value.contains('-')) {
      final range = value.split('-');
      return 'At every second from ${range[0]} through ${range[1]}';
    }

    return 'At second $value';
  }

  String _describeMinutes(String value) {
    if (value == '*') return 'Every minute';

    if (value.startsWith('*/')) {
      return 'Every ${value.substring(2)} minutes';
    }

    if (value.contains('-')) {
      final range = value.split('-');
      return 'At every minute from ${range[0]} through ${range[1]}';
    }

    return 'At minute $value';
  }

  String _describeHours(String value) {
    if (value == '*') return 'Every hour';

    if (value.startsWith('*/')) {
      return 'Every ${value.substring(2)} hours';
    }

    if (value.contains('-')) {
      final range = value.split('-');
      return 'At every hour from ${range[0]} through ${range[1]}';
    }

    return 'At hour $value';
  }

  String _describeDayOfMonth(String value) {
    if (value == '*') return 'Every day';

    if (value == 'L') {
      return 'on the last day of the month';
    }

    if (value == 'LW') {
      return 'on the last weekday of the month';
    }

    if (value.endsWith('W')) {
      return 'on the weekday nearest day ${value.replaceAll('W', '')}';
    }

    return 'on day $value of the month';
  }

  String _describeMonths(String value) {
    if (value == '*') return '';

    final values = _expand(value, min: 1, max: 12, aliases: monthAliases);

    return 'in ${values.map((v) => months[v - 1]).join(', ')}';
  }

  String _describeWeekdays(String value) {
    if (value == '*') return 'Every day of the week';

    if (value.contains('#')) {
      final parts = value.split('#');
      final day = _parseWeekday(parts[0]);
      return 'on the ${_ordinal(int.parse(parts[1]))} ${weekdays[day]} of the month';
    }

    if (value.endsWith('L')) {
      final day = _parseWeekday(value.substring(0, value.length - 1));
      return 'on the last ${weekdays[day]} of the month';
    }

    if (value.contains('-')) {
      final parts = value.split('-');
      final first = _parseWeekday(parts[0]);
      final last = _parseWeekday(parts[1]);

      return 'from ${weekdays[first]} through ${weekdays[last]}';
    }

    if (value.contains(',')) {
      final days = value.split(',').map((v) {
        return weekdays[_parseWeekday(v)]!;
      });

      return 'on ${days.join(', ')}';
    }

    return 'on ${weekdays[_parseWeekday(value)]}';
  }

  int _parseWeekday(String value) {
    final normalized = value.toUpperCase();

    if (weekdayAliases.containsKey(normalized)) {
      return weekdayAliases[normalized]!;
    }

    final number = int.tryParse(normalized);

    if (number == null || number < 1 || number > 7) {
      throw FormatException('Invalid weekday: $value');
    }

    return number;
  }

  String _ordinal(int number) {
    const values = {1: 'first', 2: 'second', 3: 'third', 4: 'fourth', 5: 'fifth'};

    return values[number] ?? '${number}th';
  }

  List<int> _expand(String expression, {required int min, required int max, Map<String, int> aliases = const {}}) {
    final result = <int>{};

    for (final item in expression.toUpperCase().split(',')) {
      final parts = item.split('/');
      final base = parts[0];
      final step = parts.length > 1 ? int.parse(parts[1]) : 1;

      int start;
      int end;

      if (base == '*') {
        start = min;
        end = max;
      } else if (base.contains('-')) {
        final range = base.split('-');
        start = _parseValue(range[0], aliases);
        end = _parseValue(range[1], aliases);
      } else {
        start = _parseValue(base, aliases);
        end = parts.length > 1 ? max : start;
      }

      if (start < min || end > max || start > end || step <= 0) {
        throw FormatException('Invalid field: $item');
      }

      for (var i = start; i <= end; i += step) {
        result.add(i);
      }
    }

    return result.toList()..sort();
  }

  int _parseValue(String value, Map<String, int> aliases) {
    return aliases[value] ?? int.parse(value);
  }
}
