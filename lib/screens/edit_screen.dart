import 'package:flutter/material.dart';
import 'package:journal_app/models/journal_entry.dart';
import 'package:journal_app/services/journal_service.dart';

class EditScreen extends StatefulWidget {
  final JournalEntry? entry;

  const EditScreen({super.key, this.entry});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  final JournalService _journalService = JournalService();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.entry?.title ?? '');
    _contentController =
        TextEditingController(text: widget.entry?.content ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _saveEntry() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) {
      _showSnackBar('Please fill in all fields', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      JournalEntry result;

      if (widget.entry == null) {
        // Create new entry (send title & content only)
        result = await _journalService.createEntry(
          _titleController.text,
          _contentController.text,
        );
        _showSnackBar('Entry created successfully');
      } else {
        // Update existing entry
        result = await _journalService.updateEntry(
          widget.entry!.id,
          _titleController.text,
          _contentController.text,
        );
        _showSnackBar('Entry updated successfully');
      }

      if (mounted) {
        Navigator.pop(context, result);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showSnackBar('Error saving entry: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCreateMode = widget.entry == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isCreateMode ? 'New Entry' : 'Edit Entry'),
        elevation: 0,
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _titleController,
                    enabled: !_isSaving,
                    decoration: InputDecoration(
                      hintText: 'Entry Title',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _contentController,
                    enabled: !_isSaving,
                    decoration: InputDecoration(
                      hintText: 'Write your journal entry here...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: 15,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveEntry,
                    icon: const Icon(Icons.save),
                    label: Text(isCreateMode ? 'Create Entry' : 'Update Entry'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
