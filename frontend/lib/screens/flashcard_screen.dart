import 'package:flutter/material.dart';
import 'dart:math';
import '../models/flashcard.dart';
import '../services/api_service.dart';
import '../widgets/flashcard_widget.dart';

class FlashcardScreen extends StatefulWidget {
  final String collection;

  const FlashcardScreen({super.key, required this.collection});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  List<Flashcard> _cards = [];
  int _currentIndex = 0;
  bool _loading = true;
  String? _error;
  bool _deletedAny = false;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    try {
      final data = await ApiService.getFlashcards(widget.collection);
      setState(() {
        _cards = data.map((e) => Flashcard.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _cycle() {
    if (_cards.length <= 1) return;
    int next;
    do {
      next = Random().nextInt(_cards.length);
    } while (next == _currentIndex);
    setState(() => _currentIndex = next);
  }

  Future<void> _delete() async {
    final card = _cards[_currentIndex];
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete flashcard?'),
        content: const Text('This will permanently remove the card from the database.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ApiService.deleteFlashcard(card.id);
      setState(() {
        _deletedAny = true;
        _cards.removeAt(_currentIndex);
        if (_cards.isEmpty) {
          Navigator.pop(context, true);
          return;
        }
        if (_currentIndex >= _cards.length) {
          _currentIndex = _cards.length - 1;
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.pop(context, _deletedAny);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1A1A2E),
          foregroundColor: Colors.white,
          title: Text(widget.collection,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          elevation: 0,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Text(_error!,
                        style: const TextStyle(color: Colors.red)))
                : _cards.isEmpty
                    ? const Center(
                        child: Text('No flashcards in this collection.',
                            style: TextStyle(
                                color: Colors.white54, fontSize: 18)))
                    : Center(
                        child: FlashcardWidget(
                          key: ValueKey(_cards[_currentIndex].id),
                          flashcard: _cards[_currentIndex],
                          onCycle: _cycle,
                          onDelete: _delete,
                        ),
                      ),
      ),
    );
  }
}