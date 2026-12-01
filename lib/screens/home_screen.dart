import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TmdbService _tmdbService = TmdbService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'popular_movies';
  String _searchQuery = '';

  late Future<List<Movie>> _contentsFuture;
  Future<List<Movie>>? _searchFuture;

  final _categories = const [
    {'key': 'popular_movies', 'label': 'Popüler Filmler'},
    {'key': 'upcoming_movies', 'label': 'Yakında'},
    {'key': 'popular_tv', 'label': 'Diziler'},
  ];

  @override
  void initState() {
    super.initState();
    _contentsFuture = _tmdbService.fetchContents(_selectedCategory);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategoryChanged(String newCategory) {
    if (newCategory == _selectedCategory) return;
    setState(() {
      _selectedCategory = newCategory;
      _contentsFuture = _tmdbService.fetchContents(_selectedCategory);
    });
  }

  void _onSearchChanged(String value) {
    final trimmed = value.trim();
    setState(() {
      _searchQuery = trimmed;
      if (trimmed.isNotEmpty) {
        _searchFuture = _tmdbService.searchContents(trimmed);
      } else {
        _searchFuture = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isSearching = _searchQuery.isNotEmpty;
    final activeFuture = isSearching ? _searchFuture : _contentsFuture;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dizi & Film Öneri'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Film veya dizi ara...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: isSearching
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: _categories.map((cat) {
                final key = cat['key']!;
                final label = cat['label']!;
                final isSelected = _selectedCategory == key;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        _onCategoryChanged(key);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Movie>>(
              future: activeFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Hata: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      isSearching
                          ? 'Aramanızla eşleşen içerik bulunamadı.'
                          : 'İçerik bulunamadı.',
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final hasPoster = item.posterUrl.isNotEmpty;
                    final typeLabel = item.mediaType == 'tv' ? 'Dizi' : 'Film';

                    return ListTile(
                      leading: hasPoster
                          ? Image.network(
                              item.posterUrl,
                              width: 45,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const Icon(Icons.movie),
                            )
                          : const Icon(Icons.movie),
                      title: Text(item.title),
                      subtitle: Text(
                        '$typeLabel • Puan: ${item.voteAverage.toStringAsFixed(1)} • ${item.releaseDate}',
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(item: item),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}