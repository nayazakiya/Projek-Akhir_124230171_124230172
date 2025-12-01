import 'package:flutter/material.dart';

import '../services/session_manager.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  bool _isPlaying = false; // false = halaman intro, true = sedang main
  int _currentIndex = 0;
  int _sessionScore = 0; // skor sesi 
  int _totalPoints = 0; // poin total dari SharedPreferences

  // State untuk satu puzzle
  Set<String> _guessedLetters = {};
  int _wrongGuesses = 0;
  final int _maxWrong = 6;
  bool _puzzleFinished = false;

  // Banner notifikasi di atas
  String? _topMessage;
  Color _topMessageColor = Colors.green;

  // Daftar puzzle anime 
  final List<_AnimeWordPuzzle> _puzzles = const [
    _AnimeWordPuzzle(
      word: 'NARUTO',
      hint: 'Hokage ke-7 dari Konoha, rambut pirang.',
    ),
    _AnimeWordPuzzle(
      word: 'ONEPIECE',
      hint: 'Bajak laut topi jerami yang mencari Apa? Sempol?.',
    ),
    _AnimeWordPuzzle(
      word: 'DEMONSLAYER',
      hint: 'Pemburu iblis dengan karakter utama Tanjiro.',
    ),
    _AnimeWordPuzzle(
      word: 'JUJUTSUKAISEN',
      hint: 'Penyihir dengan karakter Satoru Gojo apa??.',
    ),
    _AnimeWordPuzzle(
      word: 'HAIKYUU',
      hint: 'Anime tentang Volly naon?.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadTotalPoints();
  }

  Future<void> _loadTotalPoints() async {
    final pts = await SessionManager.getGamePoints();
    if (!mounted) return;
    setState(() {
      _totalPoints = pts;
    });
  }

  void _startGame() {
    setState(() {
      _isPlaying = true;
      _currentIndex = 0;
      _sessionScore = 0;
      _resetPuzzleState();
    });
  }

  void _resetPuzzleState() {
    _guessedLetters = {};
    _wrongGuesses = 0;
    _puzzleFinished = false;
    _topMessage = null;
  }

  void _showTopBanner(String message, Color color) {
    setState(() {
      _topMessage = message;
      _topMessageColor = color;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _topMessage = null;
      });
    });
  }

  Future<void> _handleLetterTap(String letter) async {
    if (_puzzleFinished) return; // puzzle sudah selesai
    if (_guessedLetters.contains(letter)) return; // sudah dipilih

    final puzzle = _puzzles[_currentIndex];
    final word = puzzle.word;

    setState(() {
      _guessedLetters.add(letter);
    });

    if (word.contains(letter)) {
      // cek apakah semua huruf sudah ketebak
      final allGuessed =
          word.split('').every((ch) => _guessedLetters.contains(ch));

      if (allGuessed) {
        // Menang
        setState(() {
          _puzzleFinished = true;
          _sessionScore += 10;
          _totalPoints += 10;
        });

        await SessionManager.addGamePoints(10);

        _showTopBanner(
          'Selamat! Kamu berhasil menebak "$word" 🎉',
          Colors.green.shade700,
        );
      }
    } else {
      // Salah tebak
      setState(() {
        _wrongGuesses++;
      });

      if (_wrongGuesses >= _maxWrong) {
        setState(() {
          _puzzleFinished = true;
        });

        _showTopBanner(
          'Sayang sekali! Jawabannya: $word',
          Colors.red.shade700,
        );
      }
    }
  }

  void _goNextPuzzle() {
    if (_currentIndex < _puzzles.length - 1) {
      setState(() {
        _currentIndex++;
        _resetPuzzleState();
      });
    } else {
      _showFinishDialog();
    }
  }

  void _showFinishDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Game selesai!'),
        content: Text(
          'Skor sesi ini: $_sessionScore poin.\n'
          'Total poinmu sekarang: $_totalPoints.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isPlaying = false; // kembali ke intro game
              });
            },
            child: const Text('Kembali'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startGame(); // main lagi dari awal
            },
            child: const Text('Main lagi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accentRed = Theme.of(context).primaryColor;

    // ===== HALAMAN INTRO GAME =====
    if (!_isPlaying) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Anime Game'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Anime Word Puzzle',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tebak judul anime dari huruf-huruf yang hilang.\n'
                'Pilih huruf yang menurutmu benar. Kamu punya '
                'maksimal $_maxWrong kesalahan per puzzle.\n'
                'Setiap puzzle yang berhasil kamu selesaikan akan '
                'memberimu +10 poin!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade300,
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12141C),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Total Points: $_totalPoints',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _startGame,
                  child: const Text('Mulai Game'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    }

    // ===== HALAMAN PUZZLE =====
    final puzzle = _puzzles[_currentIndex];
    final word = puzzle.word;
    final wordChars = word.split('');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anime Word Puzzle'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Banner notifikasi di atas
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _topMessage == null
                  ? const SizedBox.shrink()
                  : Container(
                      key: ValueKey(_topMessage),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _topMessageColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _topMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Info poin
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Points: $_totalPoints',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Session Score: $_sessionScore',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade300,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Indikator puzzle
                    Text(
                      'Puzzle ${_currentIndex + 1} dari ${_puzzles.length}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Hint
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF12141C),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pertanyaan:',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            puzzle.hint,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade300,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Tampilan kata
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: wordChars.map((ch) {
                          final guessed = _guessedLetters.contains(ch);
                          return Container(
                            width: 32,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: Colors.grey.shade600),
                            ),
                            child: Text(
                              guessed ? ch : '_',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Info salah / nyawa
                    Center(
                      child: Text(
                        'Salah: $_wrongGuesses dari $_maxWrong',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Judul keypad
                    const Text(
                      'Pilih huruf:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Keypad huruf
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
                          .split('')
                          .map((letter) {
                        final used = _guessedLetters.contains(letter);
                        final disabled = used || _puzzleFinished;

                        Color bgColor = const Color(0xFF12141C);
                        Color borderColor = Colors.grey.shade700;
                        Color textColor = Colors.white;

                        if (used) {
                          bgColor = Colors.grey.shade800;
                          borderColor = Colors.grey.shade600;
                          textColor = Colors.grey.shade400;
                        }

                        return GestureDetector(
                          onTap: disabled
                              ? null
                              : () => _handleLetterTap(letter),
                          child: Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: borderColor,
                              ),
                            ),
                            child: Text(
                              letter,
                              style: TextStyle(
                                fontSize: 14,
                                color: textColor,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    // Tombol puzzle berikutnya / selesai
                    SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _puzzleFinished ? _goNextPuzzle : null,
                        child: Text(
                          _currentIndex == _puzzles.length - 1
                              ? 'Selesai'
                              : 'Puzzle berikutnya',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== MODEL DATA PUZZLE =====
class _AnimeWordPuzzle {
  final String word; // gunakan huruf besar tanpa spasi
  final String hint;

  const _AnimeWordPuzzle({
    required this.word,
    required this.hint,
  });
}
