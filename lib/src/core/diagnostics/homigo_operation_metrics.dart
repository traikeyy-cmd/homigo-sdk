/// Opt-in local aggregate timings. Use fixed operation names, never account
/// identifiers or request payloads. No telemetry, timers or network traffic.
class HomiGoOperationMetrics {
  HomiGoOperationMetrics({required Set<String> operations})
    : _operations = Set.unmodifiable(operations);

  final Set<String> _operations;
  final _samples = <String, HomiGoOperationSample>{};
  int _generation = 0;

  Map<String, HomiGoOperationSample> get snapshot => Map.unmodifiable(_samples);

  Future<T> measure<T>(String operation, Future<T> Function() action) async {
    if (!_operations.contains(operation)) return action();
    final generation = _generation;
    final timer = Stopwatch()..start();
    var success = false;
    try {
      final result = await action();
      success = true;
      return result;
    } finally {
      timer.stop();
      if (_generation == generation) {
        final previous = _samples[operation] ?? const HomiGoOperationSample();
        final elapsed = timer.elapsedMicroseconds;
        _samples[operation] = HomiGoOperationSample(
          count: previous.count + 1,
          failures: previous.failures + (success ? 0 : 1),
          totalMicroseconds: previous.totalMicroseconds + elapsed,
          maxMicroseconds: elapsed > previous.maxMicroseconds
              ? elapsed
              : previous.maxMicroseconds,
        );
      }
    }
  }

  void clear() {
    _generation++;
    _samples.clear();
  }
}

class HomiGoOperationSample {
  const HomiGoOperationSample({
    this.count = 0,
    this.failures = 0,
    this.totalMicroseconds = 0,
    this.maxMicroseconds = 0,
  });
  final int count, failures, totalMicroseconds, maxMicroseconds;
  double get averageMilliseconds =>
      count == 0 ? 0 : totalMicroseconds / count / 1000;
}
