import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/movie.dart';

class AddEditMovieScreen extends StatefulWidget {
  const AddEditMovieScreen({super.key, this.existing});

  /// Pass an existing movie to edit it; leave null to add a new one.
  final Movie? existing;

  @override
  State<AddEditMovieScreen> createState() => _AddEditMovieScreenState();
}

class _AddEditMovieScreenState extends State<AddEditMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late DateTime _dateWatched;
  late Map<String, int> _ratings;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _dateWatched = existing?.dateWatched ?? DateTime.now();
    _ratings = {
      for (final category in ratingCategories)
        category: existing?.ratings[category] ?? 5,
    };
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateWatched,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _dateWatched = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final movie = Movie(
      id: widget.existing?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      dateWatched: _dateWatched,
      ratings: _ratings,
      notes: _notesController.text.trim(),
    );
    Navigator.of(context).pop(movie);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Movie' : 'Add Movie'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: 'Save',
            onPressed: _save,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter a title'
                  : null,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date watched'),
              subtitle: Text(
                '${_dateWatched.month}/${_dateWatched.day}/${_dateWatched.year}',
              ),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: _pickDate,
            ),
            const Divider(height: 32),
            Text('Ratings', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final category in ratingCategories) _buildRatingSlider(category),
            const Divider(height: 32),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(isEditing ? 'Save Changes' : 'Add Movie'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSlider(String category) {
    final value = _ratings[category]!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(category, style: Theme.of(context).textTheme.bodyLarge),
          ),
          Expanded(
            child: Slider(
              value: value.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: '$value',
              onChanged: (newValue) {
                setState(() => _ratings[category] = newValue.round());
              },
            ),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
