/// Turns the screen's frames into game steps at a fixed rate.
///
/// The screen draws 60, 90, 120... pictures a second, depending on the
/// device. Physics and node scripts change things "per step" (gravity adds
/// to the speed each step, a Move node moves each step), so the game must
/// take the same number of steps per second on every device. This clock
/// decides how many steps are due at each frame: on a 120 Hz screen about
/// one every other frame, on a 30 Hz screen two per frame.
class FixedStepClock {
  /// Game steps per second of real time.
  final int stepsPerSecond;

  /// Most steps taken in one frame. After a long pause (the app was in the
  /// background, a slow frame) the game skips the missed time instead of
  /// running hundreds of steps at once, which would freeze the app and make
  /// everything jump.
  final int maxStepsPerFrame;

  int _stepsTaken = 0;
  int _stepsSkipped = 0;

  FixedStepClock({this.stepsPerSecond = 60, this.maxStepsPerFrame = 5});

  /// Game time so far: the steps taken, in seconds. Skipped time is not in
  /// it, so a Wait node doesn't finish early after a pause.
  Duration get gameTime =>
      Duration(microseconds: _stepsTaken * 1000000 ~/ stepsPerSecond);

  /// Call once per frame with the real time since the game started. Calls
  /// [step] once for each step that is due, with the game time after it.
  void advance(Duration sinceStart, void Function(Duration gameTime) step) {
    // Whole steps that fit in the real time, minus the ones skipped before.
    // On 60 and 120 Hz screens frames arrive exactly when a step is due, so
    // a frame a microsecond early would take no step and the next one two
    // (a visible stutter). Counting a quarter step ahead moves the step
    // boundaries away from where frames land.
    final due =
        (sinceStart.inMicroseconds * stepsPerSecond + 250000) ~/ 1000000 -
            _stepsSkipped;

    var behind = due - _stepsTaken;
    if (behind > maxStepsPerFrame) {
      _stepsSkipped += behind - maxStepsPerFrame;
      behind = maxStepsPerFrame;
    }

    for (var i = 0; i < behind; i++) {
      _stepsTaken++;
      step(gameTime);
    }
  }
}
