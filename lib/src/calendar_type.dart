enum CalendarType {
  gregorian,
  jalali;

  static CalendarType getValue(String str) {
    return CalendarType.values.singleWhere(
          (element) => element.name.toUpperCase() == str.toUpperCase(),
    );
  }
}