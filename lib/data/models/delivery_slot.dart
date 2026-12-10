// lib/data/models/delivery_slot.dart
//
// DELIVERY SLOT + ORDER TRACKING (muse branch, Dec 2026).
//
// Checkout par user delivery slot chune — aaj/kal ke time
// windows. Slot order doc mein `deliverySlot` string field mein
// save hota hai, is format mein:
//
//   "ASAP"                        — jald az jald (default)
//   "2026-12-12|09:00-11:00"     — date | 24h start-end
//
// Admin panel ko yehi format samajh aata hai (dono taraf EXACT
// yehi format — admin worker ko bhi yehi bataya gaya hai).
// Koi Appwrite schema change nahi — sirf orders collection mein
// `deliverySlot` (string) attribute chahiye; attribute na ho to
// OrderRepository slot bheje baghair order karta hai (retry).

/// Aik delivery window (aaj ya kal).
class DeliverySlot {
  /// Stored value: 'ASAP' ya 'YYYY-MM-DD|HH:MM-HH:MM'.
  final String value;

  /// Window ka din (ASAP ke liye aaj).
  final DateTime date;

  /// 24h ghante — 9 = subah 9, 18 = shaam 6.
  final int startHour;
  final int endHour;

  final bool isAsap;

  const DeliverySlot({
    required this.value,
    required this.date,
    required this.startHour,
    required this.endHour,
    this.isAsap = false,
  });

  /// Default slot — user kuch na chune to yehi order jata hai.
  /// Order kabhi slot ki wajah se nahi rukta.
  factory DeliverySlot.asap([DateTime? now]) {
    final today = now ?? DateTime.now();
    return DeliverySlot(
      value: 'ASAP',
      date: DateTime(today.year, today.month, today.day),
      startHour: 0,
      endHour: 0,
      isAsap: true,
    );
  }

  /// Aaj + kal ke windows — guzre hue slots nahi dikhte.
  ///
  /// Windows: 9–11, 11–1, 2–4, 4–6, 6–8. Aaj ka slot sirf tab
  /// dikhta hai jab us ka END abhi aana baqi ho (start se 30
  /// minute pehle tak book ho sakta hai — rider ko tayyari ka
  /// waqt mile).
  static List<DeliverySlot> generate([DateTime? now]) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    const windows = [
      (9, 11),
      (11, 13),
      (14, 16),
      (16, 18),
      (18, 20),
    ];

    final slots = <DeliverySlot>[DeliverySlot.asap(current)];

    for (var dayOffset = 0; dayOffset <= 1; dayOffset++) {
      final day = today.add(Duration(days: dayOffset));
      for (final (start, end) in windows) {
        // Aaj: end time guzar gaya ho to slot nahi.
        if (dayOffset == 0) {
          final endTime = DateTime(
            day.year, day.month, day.day, end,
          );
          if (!endTime.isAfter(
            current.add(const Duration(minutes: 30)),
          )) {
            continue;
          }
        }
        final datePart =
            '${day.year}-${day.month.toString().padLeft(2, '0')}-'
            '${day.day.toString().padLeft(2, '0')}';
        final startPart =
            '${start.toString().padLeft(2, '0')}:00';
        final endPart = '${end.toString().padLeft(2, '0')}:00';
        slots.add(
          DeliverySlot(
            value: '$datePart|$startPart-$endPart',
            date: day,
            startHour: start,
            endHour: end,
          ),
        );
      }
    }
    return slots;
  }

  /// Aaj hai ya kal — label ke liye.
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day;
  }

  static const _months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String get _dateLabel => '${date.day} ${_months[date.month]}';

  String _hourLabel(int hour) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final suffix = hour < 12 ? 'AM' : 'PM';
    return '$h12:00 $suffix';
  }

  /// Waqt ki range — "9:00 AM – 11:00 AM".
  String get timeLabel =>
      '${_hourLabel(startHour)} – ${_hourLabel(endHour)}';

  /// Din ka hisa — Urdu label ke liye (subah / dopehar / shaam).
  String get _periodUr {
    if (startHour < 12) return 'صبح';
    if (startHour < 16) return 'دوپہر';
    return 'شام';
  }

  /// Display label — EN: "Today, 12 Dec · 9:00 AM – 11:00 AM".
  /// UR: "آج، 12 Dec · 9:00 AM – 11:00 AM شام".
  String label(bool isUrdu) {
    if (isAsap) {
      return isUrdu ? 'جلد از جلد' : 'As soon as possible';
    }
    final day = isToday
        ? (isUrdu ? 'آج' : 'Today')
        : isTomorrow
            ? (isUrdu ? 'کل' : 'Tomorrow')
            : _dateLabel;
    final period = isUrdu ? ' $_periodUr' : '';
    return '$day, $_dateLabel · $timeLabel$period';
  }

  /// Stored value se wapas slot banao — order history mein
  /// dikhane ke liye. Format na mile to raw value hi rakho.
  static DeliverySlot parse(String raw, [DateTime? now]) {
    if (raw.trim().isEmpty || raw.trim() == 'ASAP') {
      return DeliverySlot.asap(now);
    }
    try {
      final parts = raw.split('|');
      final date = DateTime.parse(parts[0]);
      final times = parts[1].split('-');
      final start = int.parse(times[0].split(':')[0]);
      final end = int.parse(times[1].split(':')[0]);
      return DeliverySlot(
        value: raw,
        date: date,
        startHour: start,
        endHour: end,
      );
    } catch (_) {
      // Na-pehchana format — ASAP jaisa treat karo, lekin
      // value mehfooz rakho taaki admin ko asal text dikhe.
      return DeliverySlot(
        value: raw,
        date: now ?? DateTime.now(),
        startHour: 0,
        endHour: 0,
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is DeliverySlot && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
