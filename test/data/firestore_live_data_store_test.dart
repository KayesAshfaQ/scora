import 'package:flutter_test/flutter_test.dart';
import 'package:scora/app/core/data/firestore_live_data_store.dart';
import 'package:scora/app/core/data/mock_live_data_store.dart';
import 'package:scora/app/features/competitions/data/competitions_repository.dart';
import 'package:scora/app/features/competitions/providers/competitions_provider.dart';

void main() {
  group('FirestoreLiveDataStore helpers', () {
    test('localDayUtcRange returns exact 24h UTC interval for a local day', () {
      final localDate = DateTime(2026, 12, 6, 15, 30);
      final range = FirestoreLiveDataStore.localDayUtcRange(localDate);

      expect(range.startUtc.isUtc, isTrue);
      expect(range.endUtc.isUtc, isTrue);
      expect(
        range.startUtc,
        equals(DateTime(2026, 12, 6, 0, 0, 0).toUtc()),
      );
      expect(
        range.endUtc,
        equals(DateTime(2026, 12, 7, 0, 0, 0).toUtc()),
      );
      expect(range.endUtc.isAfter(range.startUtc), isTrue);
    });

    test('localDayUtcRange handles month and year boundaries', () {
      final dec31 = DateTime(2026, 12, 31, 22, 0);
      final range = FirestoreLiveDataStore.localDayUtcRange(dec31);

      expect(range.startUtc, equals(DateTime(2026, 12, 31).toUtc()));
      expect(range.endUtc, equals(DateTime(2027, 1, 1).toUtc()));
    });
  });

  group('CompetitionsProvider with LiveDataStore', () {
    late MockLiveDataStore store;
    late CompetitionsRepository repository;
    late CompetitionsProvider provider;

    setUp(() {
      store = MockLiveDataStore(
        enableLiveSimulation: false,
        simulatedLatency: Duration.zero,
      );
      repository = CompetitionsRepository(store: store);
      provider = CompetitionsProvider(repository: repository);
    });

    tearDown(() {
      provider.dispose();
      store.dispose();
    });

    test('streams ordered competitions metadata on startup', () async {
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(provider.competitions, hasLength(12));
      expect(provider.competitions.first.code, equals('PL'));
      expect(provider.competitions.last.code, equals('WC'));
    });

    test('switches competition matches cleanly when changing code', () async {
      provider.subscribeToCompetitionMatches('PL');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(provider.matches, isNotEmpty);
      expect(
        provider.matches.every((m) => m.competition.code == 'PL'),
        isTrue,
      );

      provider.subscribeToCompetitionMatches('PD');
      expect(provider.matches, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(provider.matches, isNotEmpty);
      expect(
        provider.matches.every((m) => m.competition.code == 'PD'),
        isTrue,
      );
    });
  });
}
