import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/utils/app_result.dart';

/// Kutipan motivasi harian yang diambil dari layanan API eksternal.
class DailyQuote {
  const DailyQuote({required this.quote, required this.author});

  final String quote;
  final String author;

  String get formatted => author.isEmpty ? quote : '"$quote" — $author';
}

/// Mengambil kutipan motivasi acak dari Open Source REST API (`dummyjson.com`).
class QuoteService {
  QuoteService({
    http.Client? client,
    Uri? endpoint,
    Duration timeout = const Duration(seconds: 5),
    this.enabled = true,
  }) : _client = client,
       _endpoint = endpoint ?? defaultEndpoint,
       _timeout = timeout;

  /// Konstruktor non-aktif untuk environment test agar tidak memanggil jaringan.
  factory QuoteService.noop() => QuoteService(enabled: false);

  static final defaultEndpoint = Uri.parse(
    'https://dummyjson.com/quotes/random',
  );

  final http.Client? _client;
  final Uri _endpoint;
  final Duration _timeout;
  final bool enabled;

  /// Mengambil satu kutipan acak dan mengembalikan [AppResult] yang aman.
  Future<AppResult<DailyQuote>> fetchRandomQuote() async {
    if (!enabled) {
      return const AppFailure('Layanan kutipan nonaktif.');
    }

    final ownsClient = _client == null;
    final client = _client ?? http.Client();
    try {
      final response = await client.get(_endpoint).timeout(_timeout);
      if (response.statusCode != 200) {
        return AppFailure('Gagal memuat kutipan (${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const AppFailure('Format respons kutipan tidak valid.');
      }

      final quote = (decoded['quote'] as String?)?.trim() ?? '';
      if (quote.isEmpty) {
        return const AppFailure('Kutipan kosong.');
      }

      final author = (decoded['author'] as String?)?.trim() ?? '';
      return AppSuccess(DailyQuote(quote: quote, author: author));
    } catch (_) {
      return const AppFailure('Tidak dapat terhubung ke layanan kutipan.');
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }
}
