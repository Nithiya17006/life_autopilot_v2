class BreakSlot {
  final DateTime start;
  final DateTime end;

  BreakSlot({
    required this.start,
    required this.end,
  });

  Duration get duration => end.difference(start);
}