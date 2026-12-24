import 'dart:collection';

import 'package:time/time.dart';

import '../recurrence_rule.dart';
import '../utils.dart';
import 'date_set.dart';

Iterable<DateTime> buildSetPositionsList(
  RecurrenceRule rrule,
  DateSet dateSet,
  Iterable<Duration> timeSet,
) sync* {
  assert(timeSet.every((it) => it.isValidRruleTimeOfDay));

  final dateIndices = dateSet.start
      .until(dateSet.end)
      .where((it) => dateSet.isIncluded[it])
      .toList();
  final timeList = timeSet.toList(growable: false);
  // There are no times if the current hour or minute is filtered out.
  if (dateIndices.isEmpty || timeList.isEmpty) return;
  // Positions may be given in any order, and two may select the same instance.
  final results = SplayTreeSet<DateTime>();
  for (final setPosition in rrule.bySetPositions) {
    final correctedSetPosition =
        setPosition < 0 ? setPosition : setPosition - 1;
    final timePosition = correctedSetPosition % timeList.length;
    // Rounds down, also for negative positions: `~/` rounds towards zero.
    final datePosition =
        (correctedSetPosition - timePosition) ~/ timeList.length;

    if (datePosition >= dateIndices.length ||
        -datePosition > dateIndices.length) {
      continue;
    }

    final dateIndex = dateIndices[datePosition % dateIndices.length];
    final date = dateSet.firstDayOfYear.add(dateIndex.days);
    results.add(date + timeList[timePosition]);
  }
  yield* results;
}
