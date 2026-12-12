import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:homigo_sdk/homigo_sdk.dart';

class _Transport implements HomiGoNetworkTransport {
  _Transport(this.statuses);
  final List<int> statuses;
  int calls = 0;

  @override
  Future<HomiGoNetworkRawResponse> send(HomiGoNetworkRequest request) async {
    final status = statuses[calls++];
    return HomiGoNetworkRawResponse(statusCode: status, body: '{}');
  }
}

void main() {
  test('cache coalesces loads, expires entries and bounds retention', () async {
    var now = Duration.zero;
    final cache = HomiGoMemoryCache<String, int>(
      ttl: const Duration(seconds: 10),
      maxEntries: 2,
      elapsed: () => now,
    );
    final gate = Completer<int>();
    var reads = 0;
    Future<int> load() {
      reads++;
      return gate.future;
    }

    final first = cache.getOrLoad('a', load);
    final second = cache.getOrLoad('a', load);
    expect(identical(first, second), isTrue);
    gate.complete(1);
    expect(await first, 1);
    expect(await second, 1);
    expect(await cache.getOrLoad('a', () async => 9), 1);
    expect(reads, 1);
    expect(cache.stats.joined, 1);
    now += const Duration(seconds: 10);
    expect(await cache.getOrLoad('a', () async => 2), 2);
    await cache.getOrLoad('b', () async => 3);
    await cache.getOrLoad('c', () async => 4);
    expect(cache.stats.entries, 2);
    expect(cache.stats.evictions, 1);
    expect(await cache.getOrLoad('a', () async => 5), 5);
  });

  test('clear cannot be undone by an old in-flight read', () async {
    final cache = HomiGoMemoryCache<String, int>();
    final gate = Completer<int>();
    final old = cache.getOrLoad('profile', () => gate.future);
    cache.clear();
    expect(await cache.getOrLoad('profile', () async => 2), 2);
    gate.complete(1);
    expect(await old, 1);
    expect(await cache.getOrLoad('profile', () async => 3), 2);
  });

  test('failed reads are not cached and active work is bounded', () async {
    final cache = HomiGoMemoryCache<String, int>(maxConcurrentLoads: 1);
    final gate = Completer<int>();
    final pending = cache.getOrLoad('a', () => gate.future);
    await expectLater(cache.getOrLoad('b', () async => 2), throwsStateError);
    final failure = expectLater(pending, throwsStateError);
    gate.completeError(StateError('read failed'));
    await failure;
    expect(await cache.getOrLoad('a', () async => 3), 3);
  });

  const policy = HomiGoRetryPolicy(
    backoff: HomiGoExponentialBackoff(initialDelay: Duration.zero),
  );

  test('read can retry a transient server error', () async {
    final transport = _Transport([503, 200]);
    final client = HomiGoResilientNetworkClient(
      baseUrl: 'https://example.test',
      transport: transport,
      retryPolicy: policy,
    );
    expect((await client.get<Object>('/read')).isSuccess, isTrue);
    expect(transport.calls, 2);
  });

  for (final method in HomiGoHttpMethod.values.where(
    (m) => m != HomiGoHttpMethod.get,
  )) {
    test('write is never replayed after server failure: $method', () async {
      final transport = _Transport([503, 200]);
      final client = HomiGoResilientNetworkClient(
        baseUrl: 'https://example.test',
        transport: transport,
        retryPolicy: policy,
      );
      await expectLater(
        client.request<Object>(path: '/write', method: method),
        throwsA(isA<HomiGoApiException>()),
      );
      expect(transport.calls, 1);
    });
  }

  test('unauthorized write is not replayed after token refresh', () async {
    final transport = _Transport([401, 200]);
    var refreshes = 0;
    final client = HomiGoResilientNetworkClient(
      baseUrl: 'https://example.test',
      transport: transport,
      tokenRefreshCoordinator: HomiGoTokenRefreshCoordinator(
        refreshHandler: () async {
          refreshes++;
        },
      ),
    );
    await expectLater(
      client.post<Object>('/payment'),
      throwsA(isA<HomiGoApiException>()),
    );
    expect(transport.calls, 1);
    expect(refreshes, 0);
  });

  test('oversized file is rejected before reading bytes', () async {
    final policy = HomiGoAttachmentPolicy(
      maxBytes: 8,
      allowedExtensions: {'pdf'},
    );
    var reads = 0;
    Future<Uint8List> read() async {
      reads++;
      return Uint8List(9);
    }

    await expectLater(
      policy.readChecked(name: 'invoice.pdf', size: 9, read: read),
      throwsA(isA<HomiGoAttachmentException>()),
    );
    expect(reads, 0);
    await expectLater(
      policy.readChecked(name: 'invoice.pdf', size: 4, read: read),
      throwsA(isA<HomiGoAttachmentException>()),
    );
    expect(reads, 1);
    expect(
      policy.validate(name: '../invoice.pdf', size: 4),
      HomiGoAttachmentIssue.invalidName,
    );
    expect(policy.validate(name: 'invoice.PDF', size: 4), isNull);
  });

  test(
    'ambiguous writes return a status-check key rather than retry guidance',
    () {
      final error = TimeoutException('private payload');
      expect(HomiGoErrorMapper.userMessageKey(error), 'homigo_error_timeout');
      expect(
        HomiGoErrorMapper.userMessageKey(error, isWrite: true),
        'homigo_error_check_operation_status',
      );
      expect(
        HomiGoErrorMapper.userMessageKey(
          const HomiGoAttachmentException(HomiGoAttachmentIssue.tooLarge),
        ),
        'homigo_error_attachment_tooLarge',
      );
    },
  );

  test(
    'metrics aggregate only allowlisted operations and never change results',
    () async {
      final metrics = HomiGoOperationMetrics(operations: {'search'});
      expect(await metrics.measure('search', () async => 7), 7);
      await expectLater(
        metrics.measure<int>('search', () async => throw StateError('failed')),
        throwsStateError,
      );
      await metrics.measure('private-name', () async => 2);
      expect(metrics.snapshot.keys, ['search']);
      expect(metrics.snapshot['search']?.count, 2);
      expect(metrics.snapshot['search']?.failures, 1);
      final gate = Completer<int>();
      final pending = metrics.measure('search', () => gate.future);
      metrics.clear();
      gate.complete(9);
      expect(await pending, 9);
      expect(metrics.snapshot, isEmpty);
    },
  );
}
