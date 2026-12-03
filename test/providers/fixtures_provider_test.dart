import 'package:flutter_test/flutter_test.dart';
import 'package:scora/app/core/data/mock_live_data_store.dart';
import 'package:scora/app/features/fixtures/data/fixtures_repository.dart';
import 'package:scora/app/features/fixtures/providers/fixtures_provider.dart';

void main() {
  group('FixturesProvider Tests', () {
    late MockLiveDataStore store;
    late FixturesRepository repository;
    late FixturesProvider provider;

    setUp(() {
      store = MockLiveDataStore(
        enableLiveSimulation: false,
        simulatedLatency: Duration.zero,
      );
      repository = FixturesRepository(store: store);
      provider = FixturesProvider(repository: repository);
    });

    tearDown(() {
      provider.dispose();
      store.dispose();
    });

    test('loads today matches and groups by competition', () async {
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.allMatches, isNotEmpty);
      expect(provider.groupedMatches, isNotEmpty);
      expect(provider.hasLiveMatches, isTrue);
    });

    test('selectCompetition filters grouped matches and toggles back to all', () async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final totalGroups = provider.groupedMatches.length;
      expect(totalGroups, greaterThan(1));

      provider.selectCompetition('PL');
      expect(provider.selectedCompetitionCode, equals('PL'));
      expect(provider.groupedMatches.length, equals(1));
      expect(provider.groupedMatches.keys.first.code, equals('PL'));

      // Selecting same competition again toggles off to All
      provider.selectCompetition('PL');
      expect(provider.selectedCompetitionCode, isNull);
      expect(provider.groupedMatches.length, equals(totalGroups));
    });

    test('selectDate loads matches for another day', () async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final yesterday = DateTime.now().subtract(const Duration(days: 1));

      provider.selectDate(yesterday);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(provider.allMatches, isNotEmpty);
      expect(
        provider.allMatches.every((m) => m.status.isFinished),
        isTrue,
      );
    });

    test('live simulation tick updates live match minute in provider', () async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final initialLive = provider.allMatches.firstWhere((m) => m.id == 1002);
      final initialMinute = initialLive.minute;

      store.tickOnce();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final updatedLive = provider.allMatches.firstWhere((m) => m.id == 1002);
      expect(updatedLive.minute, equals((initialMinute ?? 0) + 1));
    });
  });
}
