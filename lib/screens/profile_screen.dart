import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../data/friends_store.dart';
import '../data/movie_store.dart';
import '../data/profile_store.dart';
import '../models/movie.dart';

const _monthAbbrev = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

class _MonthBucket {
  _MonthBucket(this.year, this.month, this.count);
  final int year;
  final int month;
  final int count;
  String get label => _monthAbbrev[month - 1];
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileStore = ProfileStore();
  final _movieStore = MovieStore();
  final _friendsStore = FriendsStore();

  String _name = '';
  int _movieCount = 0;
  int _friendCount = 0;
  double _averageRating = 0;
  List<_MonthBucket> _monthlyBuckets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final name = await _profileStore.loadName();
    final movies = await _movieStore.load();
    final friends = await _friendsStore.load();
    final average = movies.isEmpty
        ? 0.0
        : movies.map((m) => m.overallRating).reduce((a, b) => a + b) /
            movies.length;
    setState(() {
      _name = name;
      _movieCount = movies.length;
      _friendCount = friends.length;
      _averageRating = average;
      _monthlyBuckets = _bucketByMonth(movies);
      _loading = false;
    });
  }

  /// Buckets movies into the trailing 12 calendar months (oldest first),
  /// filling months with no movies watched as zero so the chart reads as
  /// a continuous timeline rather than skipping gaps.
  List<_MonthBucket> _bucketByMonth(List<Movie> movies) {
    final now = DateTime.now();
    final counts = <String, int>{};
    for (final movie in movies) {
      final key = '${movie.dateWatched.year}-${movie.dateWatched.month}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return List.generate(12, (i) {
      final monthsAgo = 11 - i;
      final date = DateTime(now.year, now.month - monthsAgo);
      final key = '${date.year}-${date.month}';
      return _MonthBucket(date.year, date.month, counts[key] ?? 0);
    });
  }

  Future<void> _editName() async {
    final controller = TextEditingController(text: _name);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Display name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await _profileStore.saveName(result);
      setState(() => _name = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 44,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      _name.isNotEmpty ? _name[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(_name, style: Theme.of(context).textTheme.headlineSmall),
                ),
                const SizedBox(height: 4),
                Center(
                  child: TextButton.icon(
                    onPressed: _editName,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit name'),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.movie_outlined,
                        label: 'Movies',
                        value: '$_movieCount',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.star_outline,
                        label: 'Avg Rating',
                        value: _averageRating.toStringAsFixed(1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.people_outline,
                        label: 'Friends',
                        value: '$_friendCount',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  'Movies watched per month',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _MonthlyChart(buckets: _monthlyBuckets),
              ],
            ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart({required this.buckets});

  final List<_MonthBucket> buckets;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxCount = buckets.fold<int>(0, (m, b) => b.count > m ? b.count : m);

    if (maxCount == 0) {
      return SizedBox(
        height: 160,
        child: Center(
          child: Text(
            'No movies logged in the last 12 months yet.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // Round the axis ceiling up a bit above the tallest bar so its label
    // isn't flush with the top edge.
    final axisMax = (maxCount + 1).toDouble();

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: axisMax,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: axisMax > 4 ? (axisMax / 4).ceilToDouble() : 1,
            getDrawingHorizontalLine: (_) => FlLine(
              color: scheme.outlineVariant.withValues(alpha: 0.4),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: axisMax > 4 ? (axisMax / 4).ceilToDouble() : 1,
                getTitlesWidget: (value, meta) {
                  if (value == 0 || value != value.roundToDouble()) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    value.toInt().toString(),
                    style: Theme.of(context).textTheme.bodySmall,
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= buckets.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      buckets[index].label,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => scheme.inverseSurface,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final bucket = buckets[group.x.toInt()];
                final count = bucket.count;
                return BarTooltipItem(
                  '${bucket.label} ${bucket.year}\n',
                  TextStyle(
                    color: scheme.onInverseSurface,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: count == 1 ? '1 movie' : '$count movies',
                      style: TextStyle(
                        color: scheme.onInverseSurface,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          barGroups: [
            for (var i = 0; i < buckets.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: buckets[i].count.toDouble(),
                    color: scheme.primary,
                    width: 14,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
