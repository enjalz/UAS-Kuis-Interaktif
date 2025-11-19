import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  // =============================
  // 1. API RANDOM QUOTES
  // =============================
  Future<String> getQuoteOfTheDay() async {
    try {
      final response = await http
          .get(Uri.parse('https://zenquotes.io/api/random'))
          .timeout(const Duration(seconds: 10));

      print('Status Response: ${response.statusCode}');

      if (response.statusCode == 200) {

        final List<dynamic> data = json.decode(response.body);

        if (data.isNotEmpty) {
          final quoteData = data[0];
          final quote = quoteData['q'];
          final author = quoteData['a'];
          return '"$quote" - $author';
        } else {
          return 'Data kutipan kosong.';
        }
      } else {
        return 'Gagal memuat kutipan.';
      }
    } catch (e) {
      return 'Gagal koneksi: Periksa internet Anda.';
    }
  }

  // =============================
  // 2. API PENCARIAN BUKU (Google Books)
  // =============================
  Future<List<Map<String, dynamic>>> searchBooks(String query) async {
    try {
      // Endpoint Google Books API
      final url = Uri.parse('https://www.googleapis.com/books/v1/volumes?q=$query');
      print('Searching books: $url');

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['totalItems'] == 0 || !data.containsKey('items')) {
          return []; // Tidak ada buku ditemukan
        }

        final List<dynamic> items = data['items'];

        // Ambil data yang dibutuhkan
        return items.map((item) {
          final volumeInfo = item['volumeInfo'];
          return {
            'title': volumeInfo['title'] ?? 'Tanpa Judul',
            'authors': (volumeInfo['authors'] as List<dynamic>?)?.join(', ') ??
                'Penulis Tidak Diketahui',
            'description': volumeInfo['description'] ?? 'Tidak ada deskripsi.',
            'thumbnail': volumeInfo['imageLinks']?['thumbnail'] ?? '',
            'previewLink': volumeInfo['previewLink'] ?? '',
          };
        }).toList();
      } else {
        throw Exception('Gagal memuat buku (Status: ${response.statusCode})');
      }
    } catch (e) {
      print('Book API Error: $e');
      throw Exception('Gagal terhubung ke layanan buku.');
    }
  }
}
