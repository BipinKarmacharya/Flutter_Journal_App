import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:journal_app/models/journal_entry.dart';
import 'package:journal_app/screens/edit_screen.dart';
import 'package:journal_app/services/journal_service.dart';

class DetailScreen extends StatefulWidget {
  final JournalEntry entry;

  const DetailScreen({super.key, required this.entry});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late JournalEntry _currentEntry;
  final JournalService _journalService = JournalService();
  bool _isDeleting = false;
  bool _hasChanged = false;

  @override
  void initState() {
    super.initState();
    _currentEntry = widget.entry;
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

  void _deleteEntry() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: const Text(
          'This action cannot be undone. Are you sure you want to delete this entry?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              navigator.pop();
              setState(() => _isDeleting = true);

              try {
                await _journalService.deleteEntry(_currentEntry.id);
                if (!mounted) return;
                _showSnackBar('Entry deleted successfully');
                navigator.pop(true);
              } catch (e) {
                if (!mounted) return;
                setState(() => _isDeleting = false);
                _showSnackBar('Error deleting entry: $e', isError: true);
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _editEntry() async {
    final result = await Navigator.push<JournalEntry>(
      context,
      MaterialPageRoute(
        builder: (context) => EditScreen(entry: _currentEntry),
      ),
    );
    if (result != null) {
      setState(() {
        _currentEntry = result;
        _hasChanged = true;
      });
      _showSnackBar('Entry updated successfully');
    }
  }

  Future<bool> _onWillPop() async {
    if (_hasChanged) {
      Navigator.pop(context, true);
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('EEEE, MMMM d, y • h:mm a');

    return WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Journal Entry'),
            elevation: 0,
          ),
          body: _isDeleting
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentEntry.title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dateFormatter.format(_currentEntry.createdAt),
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _currentEntry.content,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.6,
                            ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _editEntry,
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit'),
                          ),
                          ElevatedButton.icon(
                            onPressed: _deleteEntry,
                            icon: const Icon(Icons.delete),
                            label: const Text('Delete'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ));
  }
}
