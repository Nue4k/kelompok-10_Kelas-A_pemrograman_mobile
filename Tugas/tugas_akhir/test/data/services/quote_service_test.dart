import 'package:creaflow/core/utils/app_result.dart';
import 'package:creaflow/data/services/quote_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('QuoteService', () {
    test('mengembalikan AppSuccess dengan quote dan author valid', () async {
      final client = MockClient(
        (_) async => http.Response(
          '{"id":1,"quote":"Stay hungry, stay foolish.","author":"Steve Jobs"}',
          200,
        ),
      );
      final service = QuoteService(client: client);

      final result = await service.fetchRandomQuote();
      expect(result, isA<AppSuccess<DailyQuote>>());
      final quote = (result as AppSuccess<DailyQuote>).data;
      expect(quote.quote, 'Stay hungry, stay foolish.');
      expect(quote.author, 'Steve Jobs');
      expect(quote.formatted, '"Stay hungry, stay foolish." — Steve Jobs');
    });

    test('formatted menampilkan quote saja saat author kosong', () async {
      final client = MockClient(
        (_) async => http.Response('{"quote":"Keep shipping."}', 200),
      );
      final service = QuoteService(client: client);

      final result = await service.fetchRandomQuote();
      expect(result, isA<AppSuccess<DailyQuote>>());
      final quote = (result as AppSuccess<DailyQuote>).data;
      expect(quote.formatted, 'Keep shipping.');
    });

    test('mengembalikan AppFailure saat status code bukan 200', () async {
      final client = MockClient((_) async => http.Response('Server Error', 500));
      final service = QuoteService(client: client);

      final result = await service.fetchRandomQuote();
      expect(result, isA<AppFailure<DailyQuote>>());
    });

    test('mengembalikan AppFailure saat quote kosong atau JSON rusak', () async {
      final emptyClient = MockClient(
        (_) async => http.Response('{"quote":"   ","author":"Anon"}', 200),
      );
      final badJsonClient = MockClient(
        (_) async => http.Response('bukan json', 200),
      );

      expect(
        await QuoteService(client: emptyClient).fetchRandomQuote(),
        isA<AppFailure<DailyQuote>>(),
      );
      expect(
        await QuoteService(client: badJsonClient).fetchRandomQuote(),
        isA<AppFailure<DailyQuote>>(),
      );
    });

    test('mengembalikan AppFailure saat terjadi exception jaringan', () async {
      final client = MockClient((_) async => throw Exception('offline'));
      final service = QuoteService(client: client);

      final result = await service.fetchRandomQuote();
      expect(result, isA<AppFailure<DailyQuote>>());
    });

    test('QuoteService.noop mengembalikan AppFailure', () async {
      final result = await QuoteService.noop().fetchRandomQuote();
      expect(result, isA<AppFailure<DailyQuote>>());
    });
  });
}
