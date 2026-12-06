enum DemoAppointmentMark { balanced, cheapest, soonest }

final class DemoAppointment {
  const DemoAppointment(
    this.name,
    this.specialty,
    this.clinic,
    this.address,
    this.distance,
    this.price,
    this.slot,
    this.experience,
  );
  final String name, specialty, clinic, address, slot, experience;
  final double distance;
  final int price;

  int? minutesUntil(DateTime moscow) {
    final parts = slot.split(RegExp(r'[, :]+'));
    final at = int.parse(parts[1]) * 60 + int.parse(parts[2]);
    final elapsed = moscow.hour * 60 + moscow.minute;
    if (parts[0] == 'сегодня') return at >= elapsed ? at - elapsed : null;
    if (parts[0] == 'завтра') return 1440 + at - elapsed;
    const weekdays = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'];
    final weekday = weekdays.indexOf(parts[0]) + 1;
    final days = (weekday - moscow.weekday) % 7;
    return (days == 0 && at < elapsed ? 7 : days) * 1440 + at - elapsed;
  }
}

typedef DemoAppointmentRow = ({
  DemoAppointment appointment,
  int? waiting,
  Set<DemoAppointmentMark> marks,
});

List<DemoAppointmentRow> demoAppointmentOrder(
  Iterable<DemoAppointment> appointments,
  DateTime moscow,
) {
  final rows = [
    for (final appointment in appointments)
      (
        appointment: appointment,
        waiting: appointment.minutesUntil(moscow),
        marks: <DemoAppointmentMark>{},
      ),
  ];
  if (rows.length < 2) return rows;
  final available = rows.where((row) => row.waiting != null).toList();
  DemoAppointmentRow minimum(
    List<DemoAppointmentRow> rows,
    num Function(DemoAppointmentRow) score,
  ) => rows.reduce((best, row) => score(row) < score(best) ? row : best);
  double Function(DemoAppointmentRow) normalize(
    List<DemoAppointmentRow> rows,
    num Function(DemoAppointmentRow) value,
  ) {
    final min = value(minimum(rows, value));
    final max = value(minimum(rows, (row) => -value(row)));
    return max == min ? (_) => 0 : (row) => (value(row) - min) / (max - min);
  }

  final cheap = minimum(rows, (row) => row.appointment.price);
  cheap.marks.add(DemoAppointmentMark.cheapest);
  DemoAppointmentRow? balanced, soonest;
  if (available.isNotEmpty) {
    final price = normalize(rows, (row) => row.appointment.price);
    final distance = normalize(rows, (row) => row.appointment.distance);
    final wait = normalize(available, (row) => row.waiting!);
    soonest = minimum(available, (row) => row.waiting!)
      ..marks.add(DemoAppointmentMark.soonest);
    balanced = minimum(
      available,
      (row) => .4 * price(row) + .3 * distance(row) + .3 * wait(row),
    )..marks.add(DemoAppointmentMark.balanced);
  }
  return [
    ...{?balanced, cheap, ?soonest},
    ...rows.where((row) => row.marks.isEmpty),
  ];
}

// Synthetic clinicians, prices and recurring slot examples from index.html.
const demoAppointments = [
  DemoAppointment(
    'Смирнова О. А.',
    'терапевт',
    'Клиника «Невская»',
    'ул. Марата, 12',
    0.8,
    2200,
    'завтра, 9:30',
    'стаж 14 лет',
  ),
  DemoAppointment(
    'Кузнецов И. В.',
    'терапевт',
    'МедЛаб Центр',
    'Лиговский пр., 45',
    1.6,
    1800,
    'сегодня, 18:00',
    'стаж 9 лет',
  ),
  DemoAppointment(
    'Петрова Е. В.',
    'эндокринолог',
    'Клиника на Литейном',
    'Литейный пр., 51',
    1.9,
    3200,
    'пт, 11:00',
    'стаж 18 лет',
  ),
  DemoAppointment(
    'Орлова Н. С.',
    'эндокринолог',
    'ДиаЛаб на Петроградской',
    'Большой пр. П.С., 30',
    4.2,
    2600,
    'завтра, 15:20',
    'стаж 11 лет',
  ),
  DemoAppointment(
    'Волков А. П.',
    'кардиолог',
    'Клиника «Невская»',
    'ул. Марата, 12',
    0.8,
    3000,
    'пн, 10:00',
    'стаж 20 лет',
  ),
  DemoAppointment(
    'Соколова М. Д.',
    'гематолог',
    'Клиника на Литейном',
    'Литейный пр., 51',
    1.9,
    3500,
    'ср, 13:40',
    'стаж 12 лет',
  ),
  DemoAppointment(
    'Лебедев Р. К.',
    'гастроэнтеролог',
    'МедЛаб Центр',
    'Лиговский пр., 45',
    1.6,
    2800,
    'чт, 16:00',
    'стаж 15 лет',
  ),
  DemoAppointment(
    'Морозова Т. И.',
    'нефролог',
    'ДиаЛаб на Петроградской',
    'Большой пр. П.С., 30',
    4.2,
    3100,
    'вт, 12:00',
    'стаж 10 лет',
  ),
  DemoAppointment(
    'Новикова А. Г.',
    'аллерголог-иммунолог',
    'Анализ-Экспресс',
    'Невский пр., 88',
    1.1,
    2700,
    'завтра, 17:30',
    'стаж 8 лет',
  ),
  DemoAppointment(
    'Фёдоров С. Л.',
    'уролог',
    'Клиника на Литейном',
    'Литейный пр., 51',
    1.9,
    2900,
    'пт, 9:00',
    'стаж 16 лет',
  ),
  DemoAppointment(
    'Михайлова Е. Р.',
    'гинеколог',
    'Клиника «Невская»',
    'ул. Марата, 12',
    0.8,
    3000,
    'сб, 10:30',
    'стаж 13 лет',
  ),
  DemoAppointment(
    'Алексеев В. Н.',
    'ревматолог',
    'БиоТест',
    'ул. Типанова, 21',
    9.4,
    2500,
    'ср, 14:00',
    'стаж 22 года',
  ),
  DemoAppointment(
    'Григорьева Л. А.',
    'онколог',
    'Клиника на Литейном',
    'Литейный пр., 51',
    1.9,
    3800,
    'пн, 15:00',
    'стаж 19 лет',
  ),
  DemoAppointment(
    'Зайцев К. О.',
    'инфекционист',
    'МедЛаб Центр',
    'Лиговский пр., 45',
    1.6,
    2600,
    'чт, 11:30',
    'стаж 7 лет',
  ),
];
