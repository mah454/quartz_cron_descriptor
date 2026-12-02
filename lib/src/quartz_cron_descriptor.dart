import 'calendar_type.dart';

class QuartzCronDescriptor {
  final CalendarType calendarType;

  QuartzCronDescriptor({this.calendarType = CalendarType.gregorian});

  static const List<String> jalaliMonths = ['Farvardin', 'Ordibehesht', 'Khordad', 'Tir', 'Mordad', 'Shahrivar', 'Mehr', 'Aban', 'Azar', 'Dey', 'Bahman', 'Esfand'];

  static const List<String> gregorianMonths = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  static const Map<int, String> jalaliWeekdays = {1: 'Shanbe', 2: 'Yekshanbe', 3: 'Doshanbe', 4: 'Seshanbe', 5: 'Chaharshanbe', 6: 'Panjshanbe', 7: 'Jome'};

  static const Map<int, String> gregorianWeekdays = {1: 'Sunday', 2: 'Monday', 3: 'Tuesday', 4: 'Wednesday', 5: 'Thursday', 6: 'Friday', 7: 'Saturday'};

  static const Map<String, int> monthAliases = {'JAN': 1, 'FEB': 2, 'MAR': 3, 'APR': 4, 'MAY': 5, 'JUN': 6, 'JUL': 7, 'AUG': 8, 'SEP': 9, 'OCT': 10, 'NOV': 11, 'DEC': 12};

  static const Map<String, int> weekdayAliases = {'SUN': 1, 'MON': 2, 'TUE': 3, 'WED': 4, 'THU': 5, 'FRI': 6, 'SAT': 7};

  List<String> get months => calendarType == CalendarType.jalali ? jalaliMonths : gregorianMonths;

  Map<int, String> get weekdays => calendarType == CalendarType.jalali ? jalaliWeekdays : gregorianWeekdays;

  String describe(String expression) {
    final parts = expression.trim().split(RegExp(r'\s+'));

    if (parts.length != 6 && parts.length != 7) {
      throw FormatException('Invalid Quartz cron expression. Expected 6 or 7 fields.');
    }

    final seconds = parts[0].toUpperCase();
    final minutes = parts[1].toUpperCase();
    final hours = parts[2].toUpperCase();
    final dayOfMonth = parts[3].toUpperCase();
    final month = parts[4].toUpperCase();
    final dayOfWeek = parts[5].toUpperCase();
    final year = parts.length == 7 ? parts[6].toUpperCase() : null;

    // Exactly one of day-of-month and day-of-week
    // must use '?'.
    if ((dayOfMonth == '?') == (dayOfWeek == '?')) {
      throw FormatException(
        'Quartz requires exactly one of day-of-month '
        'or day-of-week to be "?".',
      );
    }

    // Validate fields.
    _validateNumericField(seconds, 0, 59);
    _validateNumericField(minutes, 0, 59);
    _validateNumericField(hours, 0, 23);

    _validateDayOfMonth(dayOfMonth);
    _validateNumericField(month, 1, 12, monthAliases);
    _validateDayOfWeek(dayOfWeek);

    if (year != null) {
      _validateNumericField(year, 1970, 2099);
    }

    if (seconds == '*' && minutes == '*' && hours == '*' && dayOfMonth == '*' && month == '*' && dayOfWeek == '?' && (year == null || year == '*')) {
      return 'Every second';
    }

    if (seconds == '0' && minutes == '*' && hours == '*' && dayOfMonth == '*' && month == '*' && dayOfWeek == '?' && (year == null || year == '*')) {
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

    if (year != null && year != '*') {
      result.add(_describeYear(year));
    }

    return result.where((e) => e.isNotEmpty).join(', ');
  }

  // --------------------------------------------------
  // Seconds
  // --------------------------------------------------

  String _describeSeconds(String value) {
    return _describeNumericField(value, unit: 'second', every: 'Every second', at: 'At second');
  }

  // --------------------------------------------------
  // Minutes
  // --------------------------------------------------

  String _describeMinutes(String value) {
    return _describeNumericField(value, unit: 'minute', every: 'Every minute', at: 'At minute');
  }

  // --------------------------------------------------
  // Hours
  // --------------------------------------------------

  String _describeHours(String value) {
    return _describeNumericField(value, unit: 'hour', every: 'Every hour', at: 'At hour');
  }

  // --------------------------------------------------
  // Day of month
  // --------------------------------------------------

  String _describeDayOfMonth(String value) {
    if (value == '*') {
      return 'Every day';
    }

    if (value == 'L') {
      return 'on the last day of the month';
    }

    if (value == 'LW') {
      return 'on the last weekday of the month';
    }

    if (value.startsWith('L-')) {
      return '${value.substring(2)} days before the last day of the month';
    }

    if (value.endsWith('W')) {
      return 'on the weekday nearest day '
          '${value.substring(0, value.length - 1)}';
    }

    return _describeNumericField(value, unit: 'day', every: 'Every day', at: 'On day', suffix: 'of the month');
  }

  // --------------------------------------------------
  // Month
  // --------------------------------------------------

  String _describeMonths(String value) {
    if (value.contains(',')) {
      final values = value.split(',').map((v) {
        return months[_parseValue(v, monthAliases) - 1];
      });

      return 'in ${values.join(', ')}';
    }

    if (value.contains('-')) {
      final parts = value.split('-');

      final start = months[_parseValue(parts[0], monthAliases) - 1];
      final end = months[_parseValue(parts[1], monthAliases) - 1];

      return 'from $start through $end';
    }

    if (value.startsWith('*/')) {
      return 'Every ${value.substring(2)} months';
    }

    if (value.contains('/')) {
      final parts = value.split('/');

      final start = months[_parseValue(parts[0], monthAliases) - 1];

      return 'Every ${parts[1]} months starting from $start';
    }

    final month = months[_parseValue(value, monthAliases) - 1];

    return 'in $month';
  }

  // --------------------------------------------------
  // Day of week
  // --------------------------------------------------

  String _describeWeekdays(String value) {
    if (value == '*') {
      return 'Every day of the week';
    }

    if (value == 'L') {
      final lastWeekday = calendarType == CalendarType.jalali ? 'Jome' : 'Saturday';
      return 'on the last $lastWeekday of the month';
    }

    if (value.contains('#')) {
      final parts = value.split('#');

      final day = _parseWeekday(parts[0]);
      final occurrence = int.parse(parts[1]);

      return 'on the ${_ordinal(occurrence)} '
          '${weekdays[day]} of the month';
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

    if (value.startsWith('*/')) {
      return 'Every ${value.substring(2)} days of the week';
    }

    return 'on ${weekdays[_parseWeekday(value)]}';
  }

  // --------------------------------------------------
  // Year
  // --------------------------------------------------

  String _describeYear(String value) {
    return _describeNumericField(value, unit: 'year', every: 'Every year', at: 'In year');
  }

  // --------------------------------------------------
  // Generic numeric field description
  // --------------------------------------------------

  String _describeNumericField(String value, {required String unit, required String every, required String at, String suffix = ''}) {
    if (value == '*') {
      return every;
    }

    if (value.startsWith('*/')) {
      return 'Every ${value.substring(2)} $unit${suffix.isEmpty ? 's' : ''}';
    }

    if (value.contains('/')) {
      final parts = value.split('/');

      return 'Every ${parts[1]} $unit${suffix.isEmpty ? 's' : ''} '
          'starting at ${parts[0]}';
    }

    if (value.contains(',')) {
      return '$at ${value.replaceAll(',', ', ')} $suffix'.trim();
    }

    if (value.contains('-')) {
      final parts = value.split('-');

      return 'Every $unit from ${parts[0]} through ${parts[1]} $suffix'.trim();
    }

    return '$at $value $suffix'.trim();
  }

  // --------------------------------------------------
  // Validation
  // --------------------------------------------------

  void _validateNumericField(String value, int min, int max, [Map<String, int> aliases = const {}]) {
    if (value == '*') return;

    for (final item in value.split(',')) {
      final parts = item.split('/');

      if (parts.length > 2) {
        throw FormatException('Invalid field: $item');
      }

      final step = parts.length == 2 ? int.tryParse(parts[1]) : 1;

      if (step == null || step <= 0) {
        throw FormatException('Invalid step: $item');
      }

      final base = parts[0];

      if (base == '*') continue;

      if (base.contains('-')) {
        final range = base.split('-');

        if (range.length != 2) {
          throw FormatException('Invalid range: $item');
        }

        final start = _parseValue(range[0], aliases);
        final end = _parseValue(range[1], aliases);

        if (start < min || end > max || start > end) {
          throw FormatException('Invalid range: $item');
        }
      } else {
        final number = _parseValue(base, aliases);

        if (number < min || number > max) {
          throw FormatException('Invalid value: $item');
        }
      }
    }
  }

  void _validateDayOfMonth(String value) {
    if (value == '?') return;
    if (value == '*') return;
    if (value == 'L' || value == 'LW') return;

    if (RegExp(r'^L-\d+$').hasMatch(value)) {
      final offset = int.parse(value.substring(2));

      if (offset < 1 || offset > 30) {
        throw FormatException('Invalid day-of-month: $value');
      }

      return;
    }

    if (RegExp(r'^\d+W$').hasMatch(value)) {
      final day = int.parse(value.substring(0, value.length - 1));

      if (day < 1 || day > 31) {
        throw FormatException('Invalid day-of-month: $value');
      }

      return;
    }

    _validateNumericField(value, 1, 31);
  }

  void _validateDayOfWeek(String value) {
    if (value == '?') return;
    if (value == '*') return;
    if (value == 'L') return;

    if (value.contains('#')) {
      final parts = value.split('#');

      if (parts.length != 2) {
        throw FormatException('Invalid day-of-week: $value');
      }

      _parseWeekday(parts[0]);

      final occurrence = int.tryParse(parts[1]);

      if (occurrence == null || occurrence < 1 || occurrence > 5) {
        throw FormatException('Invalid weekday occurrence: $value');
      }

      return;
    }

    if (value.endsWith('L')) {
      _parseWeekday(value.substring(0, value.length - 1));
      return;
    }

    _validateNumericField(value, 1, 7, weekdayAliases);
  }

  // --------------------------------------------------
  // Parsing helpers
  // --------------------------------------------------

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

  int _parseValue(String value, Map<String, int> aliases) {
    final normalized = value.toUpperCase();

    if (aliases.containsKey(normalized)) {
      return aliases[normalized]!;
    }

    final number = int.tryParse(normalized);

    if (number == null) {
      throw FormatException('Invalid value: $value');
    }

    return number;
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

        if (range.length != 2) {
          throw FormatException('Invalid range: $item');
        }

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

  String _ordinal(int number) {
    const values = {1: 'first', 2: 'second', 3: 'third', 4: 'fourth', 5: 'fifth'};

    return values[number] ?? '${number}th';
  }
}
