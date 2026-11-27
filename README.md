# Quartz Cron Expression Descriptor

A lightweight Dart library for converting **Quartz Cron expressions** into human-readable descriptions.

Supports standard Quartz Cron syntax with 6 required fields and an optional 7th year field. Also supports Gregorian and Jalali calendar naming.

## Features

- Supports 6-part and 7-part Quartz Cron expressions.
- Human-readable descriptions.
- Gregorian and Jalali calendar support.
- Finglish month and weekday names for Jalali calendar.
- Supports special Quartz characters:
    - `*` — Any value
    - `?` — No specific value
    - `L` — Last
    - `W` — Nearest weekday
    - `#` — Nth occurrence of a weekday
    - `-` — Range
    - `,` — List
    - `/` — Increment

## Quartz Cron Expression Format

A Quartz Cron expression consists of 6 required fields and 1 optional year field.

```text
      ┌───────────── seconds (0 - 59)
      │ ┌───────────── minutes (0 - 59)
      │ │ ┌───────────── hours (0 - 23)
      │ │ │ ┌───────────── day of month (1 - 31)
      │ │ │ │ ┌───────────── month (1 - 12)
      │ │ │ │ │ ┌───────────── day of week (1 - 7)
      │ │ │ │ │ │ ┌───────────── year (optional)
      │ │ │ │ │ │ │
      * * * * * ? *
```

| Field | Allowed values | Special characters |
|---|---|---|
| Seconds | 0–59 | `, - * /` |
| Minutes | 0–59 | `, - * /` |
| Hours | 0–23 | `, - * /` |
| Day of month | 1–31 | `, - * ? / L W` |
| Month | 1–12, JAN–DEC | `, - * /` |
| Day of week | 1–7, SUN–SAT | `, - * ? / L #` |
| Year (optional) | 1970–2199 | `, - * /` |

**Note:** Quartz uses `1 = Sunday`, `2 = Monday`, ..., `7 = Saturday` for day-of-week numbering.

The `?` character is used when no specific day-of-month or day-of-week value is specified. Usually, one of these two fields must contain `?`.

## Getting Started

Add the dependency to your `pubspec.yaml`:

```yaml
dependencies:
  quartz_cron_descriptor: 1.0.0
```

## Usage

Import the package:

```dart
import 'package:cron_expression_descriptor/cron_expression_descriptor.dart';
```

### Gregorian Calendar

```dart
void main() {
  final descriptor = QuartzCronDescriptor();

  print(descriptor.describe('0 50 22 * * ?'));
  // At second 0, At minute 50, At hour 22, Every day

  print(descriptor.describe('0 0 12 ? * MON-FRI'));
  // At second 0, At minute 0, At hour 12, Monday through Friday

  print(descriptor.describe('0 0 0 L * ?'));
  // At second 0, At minute 0, At hour 0, on the last day of the month
}
```

### Jalali Calendar

Use `CalendarType.jalali` to display month and weekday names in Finglish.

```dart
void main() {
  final descriptor = QuartzCronDescriptor(
    calendarType: CalendarType.jalali,
  );

  print(descriptor.describe('0 50 22 * 2 ?'));
  // At second 0, At minute 50, At hour 22, Every day, in Ordibehesht

  print(descriptor.describe('0 0 12 ? * MON-FRI'));
  // At second 0, At minute 0, At hour 12, Doshanbe through Jome

  print(descriptor.describe('0 0 12 ? * 6#3'));
  // At second 0, At minute 0, At hour 12, on the third Jome of the month
}
```

## Examples

| Quartz Cron Expression | Description |
|---|---|
| `* * * * * ?` | Every second |
| `0 * * * * ?` | Every minute |
| `0 */5 * * * ?` | Every 5 minutes |
| `0 0 * * * ?` | Every hour |
| `0 0 12 * * ?` | Every day at 12:00 |
| `0 50 22 * * ?` | Every day at 22:50 |
| `0 0 12 ? * MON-FRI` | Every weekday at 12:00 |
| `0 0 0 L * ?` | At midnight on the last day of the month |
| `0 0 12 ? * 6#3` | At 12:00 on the third Friday of the month |
| `0 0 12 ? * MON-FRI 2027` | Every weekday at 12:00 during 2027 |

## Jalali Month Names

When using `CalendarType.jalali`, month numbers are displayed using the following names:

| Number | Month |
|---|---|
| 1 | Farvardin |
| 2 | Ordibehesht |
| 3 | Khordad |
| 4 | Tir |
| 5 | Mordad |
| 6 | Shahrivar |
| 7 | Mehr |
| 8 | Aban |
| 9 | Azar |
| 10 | Dey |
| 11 | Bahman |
| 12 | Esfand |

## Important Notes

- This package describes Cron expressions; it does not execute scheduled jobs.
- Jalali calendar mode changes the displayed month and weekday names. It does not convert a standard Quartz Cron expression into a Jalali scheduling expression.
- Standard Quartz interprets month numbers according to the Gregorian calendar.
- For actual Jalali scheduling, a custom Jalali Trigger or scheduling implementation is required.

## License

MIT License.