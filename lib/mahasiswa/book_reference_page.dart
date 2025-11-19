import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/services/api_service.dart';

class BookReferencePage extends StatefulWidget {
  const BookReferencePage({super.key});

  @override
  State<BookReferencePage> createState() => _BookReferencePageState();
}

class _BookReferencePageState extends State<BookReferencePage> {
  final _searchController = TextEditingController();
  final _apiService = ApiService();

  List<Map<String, dynamic>> _books = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Fungsi untuk mencari buku
  void _searchBooks() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _books = [];
    });

    try {
      // Default query ke 'computer science' atau 'flutter' jika user mengetik sesuatu
      final results = await _apiService.searchBooks(query);
      setState(() {
        _books = results;
        if (results.isEmpty) {
          _errorMessage = 'Tidak ada buku ditemukan untuk "$query".';
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // Opsional: Cari buku default saat halaman dibuka
    _searchController.text = 'Flutter Programming';
    _searchBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Referensi Buku')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- Kolom Pencarian ---
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Cari Buku (Judul, Topik, atau Penulis)',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchBooks,
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (_) => _searchBooks(), // Cari saat tekan Enter
            ),
            const SizedBox(height: 20),

            // --- Hasil Pencarian ---
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                  ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)))
                  : _books.isEmpty
                  ? const Center(child: Text('Mulai cari referensi bukumu!'))
                  : ListView.builder(
                itemCount: _books.length,
                itemBuilder: (context, index) {
                  final book = _books[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Thumbnail Buku
                          book['thumbnail'].isNotEmpty
                              ? Image.network(
                            book['thumbnail'],
                            width: 60,
                            height: 90,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.book, size: 60, color: Colors.grey),
                          )
                              : const Icon(Icons.book, size: 60, color: Colors.grey),
                          const SizedBox(width: 16),

                          // Detail Buku
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book['title'],
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Penulis: ${book['authors']}',
                                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  book['description'],
                                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}