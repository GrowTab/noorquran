/// How long Reflection Mode lingers on an Ayah before advancing, or `manual`
/// to wait for the user to continue themselves.
enum ReflectionDuration {
  none,
  s5,
  s10,
  s15,
  s30,
  s60,
  manual;

  /// Seconds to wait before auto-advancing. `null` for [none] (no reflection
  /// step at all) and [manual] (waits for [manual] continue instead).
  int? get seconds => switch (this) {
        ReflectionDuration.none => null,
        ReflectionDuration.s5 => 5,
        ReflectionDuration.s10 => 10,
        ReflectionDuration.s15 => 15,
        ReflectionDuration.s30 => 30,
        ReflectionDuration.s60 => 60,
        ReflectionDuration.manual => null,
      };

  String get label => switch (this) {
        ReflectionDuration.none => 'No Reflection',
        ReflectionDuration.s5 => '5 seconds',
        ReflectionDuration.s10 => '10 seconds',
        ReflectionDuration.s15 => '15 seconds',
        ReflectionDuration.s30 => '30 seconds',
        ReflectionDuration.s60 => '60 seconds',
        ReflectionDuration.manual => 'Manual Continue',
      };
}
