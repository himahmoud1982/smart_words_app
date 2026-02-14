import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/constants.dart';
import '../../../widgets/modern_widgets.dart';
import '../../../models/puzzle_model.dart';
import '../../../services/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../gameplay/word_builder_screen.dart';

class WordBuilderAddScreen extends StatefulWidget {
  const WordBuilderAddScreen({super.key});

  @override
  State<WordBuilderAddScreen> createState() => _WordBuilderAddScreenState();
}

class _WordBuilderAddScreenState extends State<WordBuilderAddScreen> {
  final int gridSize = 4; // 4x4 interactive grid
  late List<List<String>> grid;
  List<String> targetWords = [];
  final TextEditingController _wordController = TextEditingController();
  final TextEditingController _hintController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    grid = List.generate(gridSize, (_) => List.generate(gridSize, (_) => ''));
  }

  void _addWord() {
    final word = _wordController.text.trim().toUpperCase();
    if (word.isNotEmpty && !targetWords.contains(word)) {
      setState(() {
        targetWords.add(word);
        _wordController.clear();
      });
    }
  }

  void _smartFill() {
    setState(() {
      final alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
      final random = DateTime.now().microsecondsSinceEpoch;
      
      // Weights: Arabic/English characters can be used. 
      // For this implementation, we use English alphabet for simplicity or adapt based on language
      for (int i = 0; i < gridSize; i++) {
        for (int j = 0; j < gridSize; j++) {
          if (grid[i][j].isEmpty) {
            grid[i][j] = alphabet[(random + i * 13 + j * 17) % alphabet.length];
          }
        }
      }
    });
  }

  void _testPlay() {
    final puzzle = WordBuilderPuzzle(
      id: 'preview',
      category: 'preview',
      difficulty: 'medium',
      language: 'en',
      grid: grid, // Pass the 2D list directly
      targetWords: targetWords,
      minWords: 2, // Default for preview
      totalPossible: targetWords.length,
      points: 50,
      hash: 'preview_hash',
      hint: _hintController.text.isEmpty ? 'Preview Play' : _hintController.text,
      createdAt: DateTime.now(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WordBuilderScreen(
          language: 'en',
          difficulty: 'medium',
          previewPuzzle: puzzle,
        ),
      ),
    );
  }

  Future<void> _savePuzzle() async {
    if (targetWords.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one target word')));
      return;
    }

    // Auto-Validation: Check if target words can be found in grid
    bool allWordsFound = true;
    final gridString = grid.expand((r) => r).join('').toUpperCase();
    for (var word in targetWords) {
      bool wordPossible = true;
      for (var char in word.split('')) {
        if (!gridString.contains(char.toUpperCase())) {
          wordPossible = false;
          break;
        }
      }
      if (!wordPossible) {
        allWordsFound = false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Word "$word" cannot be formed with current grid letters')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);
    try {
      final now = Timestamp.now();
      final id = 'wb_${now.millisecondsSinceEpoch}';
      
      final puzzleData = {
        'id': id,
        'type': GameConstants.puzzleTypeWordBuilder,
        'category': 'general',
        'difficulty': 'medium',
        'language': 'en', // Should be dynamic
        'grid': grid.map((r) => r.join('')).toList(),
        'target_words': targetWords,
        'min_words': 3, // Required for success
        'total_possible': targetWords.length,
        'points': 100,
        'hash': 'wb_${id}_${targetWords.length}',
        'hint': _hintController.text.trim(),
        'is_active': true,
        'status': 'approved',
        'created_at': now,
        'creation_method': 'manual',
        'usage_count': 0,
      };

      await FirebaseFirestore.instance.collection('puzzles').doc(id).set(puzzleData);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Puzzle saved successfully')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('New Word Builder', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: VibrantBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            children: [
              // Grid Preview Card
              GlassCard(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  children: [
                    Text(
                      'Interactive 4x4 Grid',
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                        itemCount: 16,
                        itemBuilder: (context, index) {
                          int r = index ~/ 4;
                          int c = index % 4;
                          return GestureDetector(
                            onTap: () => _editCell(r, c),
                            child: Container(
                              decoration: BoxDecoration(
                                color: grid[r][c].isEmpty ? Colors.grey.shade50 : AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: grid[r][c].isEmpty ? Colors.grey.shade300 : AppColors.primary,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  grid[r][c],
                                  style: GoogleFonts.cairo(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),

              // Inputs Card
              GlassCard(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _hintController,
                      decoration: const InputDecoration(
                        labelText: 'Puzzle Hint',
                        prefixIcon: Icon(Icons.lightbulb_outline),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _wordController,
                      decoration: InputDecoration(
                        labelText: 'Add Target Word',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.add_circle, color: AppColors.primary),
                          onPressed: _addWord,
                        ),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      onSubmitted: (_) => _addWord(),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: targetWords.map((word) => Chip(
                        label: Text(word, style: const TextStyle(fontWeight: FontWeight.bold)),
                        onDeleted: () => setState(() => targetWords.remove(word)),
                      )).toList().cast<Widget>(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: JuicyButton(
                      label: 'Smart Fill',
                      onPressed: _smartFill,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: JuicyButton(
                      label: 'Test Play',
                      onPressed: targetWords.isEmpty ? null : _testPlay,
                      color: AppColors.info,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              JuicyButton(
                label: 'Save Puzzle',
                onPressed: _isLoading ? null : _savePuzzle,
                color: AppColors.success,
                icon: Icons.save_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editCell(int r, int c) {
    showDialog(
      context: context,
      builder: (context) {
        final ctrl = TextEditingController(text: grid[r][c]);
        return AlertDialog(
          title: Text('Edit Cell ($r, $c)'),
          content: TextField(
            controller: ctrl,
            maxLength: 1,
            autofocus: true,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textCapitalization: TextCapitalization.characters,
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() => grid[r][c] = ctrl.text.toUpperCase());
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
