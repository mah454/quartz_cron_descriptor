import 'package:quartz_cron_descriptor/quartz_cron_descriptor.dart';
import 'package:quartz_cron_descriptor/src/calendar_type.dart';

void main() {
  final descriptor = QuartzCronDescriptor(calendarType: CalendarType.jalali);

  print(descriptor.describe('* * * * * ?'));
  // print(descriptor.describe('*/5 1-12 3 * 2 1'));
  print(descriptor.describe('*/2 * * 5-7 8 ?'));
  print(descriptor.describe('*/2 * * 5-7 8-10 ?'));
  print(descriptor.describe('0 50 22 ? 2 1-2'));
  print(descriptor.describe('0 50 22 * * ?'));
  print(descriptor.describe('0 0 0 L * ?'));
  print(descriptor.describe('0 */5 * * * ?'));
  print(descriptor.describe('0 0 12 ? * MON-FRI'));
  print(descriptor.describe('0 0 12 ? * 6#3'));
}
