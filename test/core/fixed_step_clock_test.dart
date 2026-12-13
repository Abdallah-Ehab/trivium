import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/core/fixed_step_clock.dart';

/// Feeds [clock] the frames of a screen running at [hz] for [seconds], and
/// returns the game time of every step it took.
List<Duration> runScreen(FixedStepClock clock,
    {required int hz, double seconds = 1, double startAt = 0}) {
  final steps = <Duration>[];
  final first = (startAt * hz).round() + 1;
  final last = ((startAt + seconds) * hz).round();
  for (var frame = first; frame <= last; frame++) {
    clock.advance(
        Duration(microseconds: (frame * 1000000 / hz).round()), steps.add);
  }
  return steps;
}

void main() {
  for (final hz in [30, 60, 90, 120, 144]) {
    test('a $hz Hz screen gets 60 steps a second', () {
      expect(runScreen(FixedStepClock(), hz: hz, seconds: 2), hasLength(120));
    });
  }

  test('each step gets the game time after it', () {
    final steps = runScreen(FixedStepClock(), hz: 120);

    expect(steps.first, const Duration(microseconds: 16666));
    expect(steps.last, const Duration(seconds: 1));
  });

  test('a 120 Hz screen takes a step every other frame', () {
    final clock = FixedStepClock();
    final stepsPerFrame = <int>[];
    for (var frame = 1; frame <= 6; frame++) {
      var steps = 0;
      clock.advance(Duration(microseconds: (frame * 1000000 / 120).round()),
          (_) => steps++);
      stepsPerFrame.add(steps);
    }
    expect(stepsPerFrame, [0, 1, 0, 1, 0, 1]);
  });

  test('frames arriving a little early or late still take one step each', () {
    // Real screens don't tick exactly on time.
    final clock = FixedStepClock();
    final stepsPerFrame = <int>[];
    for (var frame = 1; frame <= 8; frame++) {
      final jitter = frame.isEven ? -2000 : 2000; // ±2 ms
      var steps = 0;
      clock.advance(
          Duration(microseconds: frame * 16667 + jitter), (_) => steps++);
      stepsPerFrame.add(steps);
    }
    expect(stepsPerFrame, everyElement(1));
  });

  test('after a long pause the game skips ahead instead of racing', () {
    // Example: the phone locked for 10 seconds in the middle of a game.
    final clock = FixedStepClock(maxStepsPerFrame: 5);
    runScreen(clock, hz: 60);
    final before = clock.gameTime;

    final stepsInFirstFrameBack = <Duration>[];
    clock.advance(const Duration(seconds: 11), stepsInFirstFrameBack.add);

    expect(stepsInFirstFrameBack, hasLength(5));
    // The 10 lost seconds don't count as game time (a Wait node would
    // otherwise finish during the pause).
    expect(clock.gameTime - before, const Duration(microseconds: 83333));
    // And it carries on at normal speed, without catching up later.
    expect(runScreen(clock, hz: 60, startAt: 11), hasLength(60));
  });
}
