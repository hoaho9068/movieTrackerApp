import 'package:flutter/material.dart';

import '../data/movie_store.dart';
import '../models/movie.dart';
import 'add_edit_movie_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _store = MovieStore();
  List<Movie> _movies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    final movies = await _store.load();
    movies.sort((a, b) => b.dateWatched.compareTo(a.dateWatched));
    setState(() {
      _movies = movies;
      _loading = false;
    });
  }

  Future<void> _persist() async {
    await _store.save(_movies);
  }

  Future<void> _addMovie() async {
    final result = await Navigator.of(context).push<Movie>(
      MaterialPageRoute(builder: (_) => const AddEditMovieScreen()),
    );
    if (result != null) {
      setState(() {
        _movies.insert(0, result);
        _movies.sort((a, b) => b.dateWatched.compareTo(a.dateWatched));
      });
      _persist();
    }
  }

  Future<void> _editMovie(Movie movie) async {
    final result = await Navigator.of(context).push<Movie>(
      MaterialPageRoute(builder: (_) => AddEditMovieScreen(existing: movie)),
    );
    if (result != null) {
      setState(() {
        final index = _movies.indexWhere((m) => m.id == movie.id);
        _movies[index] = result;
        _movies.sort((a, b) => b.dateWatched.compareTo(a.dateWatched));
      });
      _persist();
    }
  }

  void _deleteMovie(Movie movie) {
    final index = _movies.indexOf(movie);
    setState(() => _movies.removeAt(index));
    _persist();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "${movie.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _movies.insert(index, movie));
            _persist();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movie Tracker')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _movies.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: _movies.length,
                  itemBuilder: (context, index) {
                    final movie = _movies[index];
                    return _MovieTile(
                      movie: movie,
                      onTap: () => _editMovie(movie),
                      onDelete: () => _deleteMovie(movie),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMovie,
        icon: const Icon(Icons.add),
        label: const Text('Add Movie'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.movie_outlined,
                size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              'No movies yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Add Movie" to log the first one you\'ve watched.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _MovieTile extends StatelessWidget {
  const _MovieTile({
    required this.movie,
    required this.onTap,
    required this.onDelete,
  });

  final Movie movie;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(movie.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Text(
            movie.overallRating.toStringAsFixed(1),
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        title: Text(movie.title),
        subtitle: Text(
          '${movie.dateWatched.month}/${movie.dateWatched.day}/${movie.dateWatched.year} · '
          '${ratingCategories.map((c) => '$c ${movie.ratings[c]}').join(' · ')}',
        ),
        isThreeLine: false,
      ),
    );
  }
}
