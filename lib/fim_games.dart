import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

class FimGameCardData {
  const FimGameCardData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}

const _fimNavy = Color(0xff08104a);
const _fimRed = Color(0xffcc0001);
const _fimGold = Color(0xffffcc00);
const _boardLight = Color(0xfff0d9b5);
const _boardDark = Color(0xffb58863);

class _FimGameScaffold extends StatelessWidget {
  const _FimGameScaffold({
    required this.title,
    required this.child,
    required this.onReset,
  });

  final String title;
  final Widget child;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'New game',
            onPressed: onReset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(child: child),
    );
  }
}

class _FimGameHeader extends StatelessWidget {
  const _FimGameHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, _fimNavy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: .78),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _FimStatChip extends StatelessWidget {
  const _FimStatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: .45),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: .64),
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class FimChessPage extends StatefulWidget {
  const FimChessPage({super.key, required this.bangla});

  final bool bangla;

  @override
  State<FimChessPage> createState() => _FimChessPageState();
}

class _FimChessPageState extends State<FimChessPage> {
  static final _initial = <String>[
    '♜',
    '♞',
    '♝',
    '♛',
    '♚',
    '♝',
    '♞',
    '♜',
    '♟',
    '♟',
    '♟',
    '♟',
    '♟',
    '♟',
    '♟',
    '♟',
    ...List<String>.filled(32, ''),
    '♙',
    '♙',
    '♙',
    '♙',
    '♙',
    '♙',
    '♙',
    '♙',
    '♖',
    '♘',
    '♗',
    '♕',
    '♔',
    '♗',
    '♘',
    '♖',
  ];

  late List<String> _board;
  int? _selected;
  bool _whiteTurn = true;
  String _status = 'Select a piece, then tap its destination.';

  @override
  void initState() {
    super.initState();
    _resetBoard();
  }

  bool _isWhite(String piece) => '♙♖♘♗♕♔'.contains(piece);

  bool _pathIsClear(int from, int to) {
    final fromRow = from ~/ 8;
    final fromColumn = from % 8;
    final toRow = to ~/ 8;
    final toColumn = to % 8;
    final rowStep = (toRow - fromRow).sign;
    final columnStep = (toColumn - fromColumn).sign;
    var row = fromRow + rowStep;
    var column = fromColumn + columnStep;
    while (row != toRow || column != toColumn) {
      if (_board[row * 8 + column].isNotEmpty) {
        return false;
      }
      row += rowStep;
      column += columnStep;
    }
    return true;
  }

  bool _isLegalMove(int from, int to) {
    if (from == to) {
      return false;
    }
    final piece = _board[from];
    if (piece.isEmpty || _whiteTurn != _isWhite(piece)) {
      return false;
    }
    final target = _board[to];
    if (target.isNotEmpty && _isWhite(target) == _isWhite(piece)) {
      return false;
    }

    final fromRow = from ~/ 8;
    final fromColumn = from % 8;
    final toRow = to ~/ 8;
    final toColumn = to % 8;
    final rowDelta = toRow - fromRow;
    final columnDelta = toColumn - fromColumn;

    if (piece == '♙' || piece == '♟') {
      final direction = _isWhite(piece) ? -1 : 1;
      final startingRow = _isWhite(piece) ? 6 : 1;
      final oneStep =
          columnDelta == 0 && rowDelta == direction && target.isEmpty;
      final twoStep =
          columnDelta == 0 &&
          fromRow == startingRow &&
          rowDelta == direction * 2 &&
          target.isEmpty &&
          _board[(fromRow + direction) * 8 + fromColumn].isEmpty;
      final capture =
          columnDelta.abs() == 1 && rowDelta == direction && target.isNotEmpty;
      return oneStep || twoStep || capture;
    }
    if (piece == '♘' || piece == '♞') {
      return (rowDelta.abs() == 2 && columnDelta.abs() == 1) ||
          (rowDelta.abs() == 1 && columnDelta.abs() == 2);
    }
    if (piece == '♔' || piece == '♚') {
      return rowDelta.abs() <= 1 && columnDelta.abs() <= 1;
    }

    final isRook = piece == '♖' || piece == '♜';
    final isBishop = piece == '♗' || piece == '♝';
    final followsShape = isRook
        ? rowDelta == 0 || columnDelta == 0
        : isBishop
        ? rowDelta.abs() == columnDelta.abs()
        : rowDelta == 0 ||
              columnDelta == 0 ||
              rowDelta.abs() == columnDelta.abs();
    return followsShape && _pathIsClear(from, to);
  }

  void _resetBoard() {
    _board = [..._initial];
    _selected = null;
    _whiteTurn = true;
    _status = 'Select a piece, then tap its destination.';
  }

  void _tapSquare(int index) {
    setState(() {
      if (_selected == null) {
        if (_board[index].isNotEmpty && _whiteTurn == _isWhite(_board[index])) {
          _selected = index;
          _status = 'Now tap a highlighted destination.';
        } else {
          _status = _whiteTurn
              ? 'White: choose one of your pieces.'
              : 'Black: choose one of your pieces.';
        }
        return;
      }

      if (_board[index].isNotEmpty && _whiteTurn == _isWhite(_board[index])) {
        _selected = index;
        _status = 'Piece changed. Tap its destination.';
        return;
      }

      final from = _selected!;
      if (_isLegalMove(from, index)) {
        final captured = _board[index].isNotEmpty;
        _board[index] = _board[from];
        _board[from] = '';
        _whiteTurn = !_whiteTurn;
        _selected = null;
        _status = captured
            ? 'Capture made. ${_whiteTurn ? 'White' : 'Black'} to move.'
            : '${_whiteTurn ? 'White' : 'Black'} to move.';
      } else {
        _status = 'That piece cannot move there.';
        _selected = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final turn = _whiteTurn
        ? (widget.bangla ? 'সাদা' : 'White')
        : (widget.bangla ? 'কালো' : 'Black');
    return _FimGameScaffold(
      title: 'FIM Chess',
      onReset: () => setState(_resetBoard),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _FimGameHeader(
            title: widget.bangla ? 'FIM দাবা' : 'Local chess match',
            subtitle: widget.bangla
                ? 'ঘুঁটি বেছে গন্তব্য ঘরে ট্যাপ করুন। offline-এ দুইজন খেলতে পারবেন।'
                : 'Tap a piece, then its destination. A simple offline pass-and-play board.',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _FimStatChip(label: widget.bangla ? 'চাল' : 'Turn', value: turn),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _status,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: .72),
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AspectRatio(
            aspectRatio: 1,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 64,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
              ),
              itemBuilder: (_, index) {
                final light = ((index ~/ 8) + index) % 2 == 0;
                final piece = _board[index];
                return Semantics(
                  button: true,
                  label: 'Chess square ${index + 1}',
                  child: InkWell(
                    key: ValueKey('chess-square-$index'),
                    onTap: () => _tapSquare(index),
                    child: Container(
                      color: _selected == index
                          ? _fimGold
                          : (light ? _boardLight : _boardDark),
                      alignment: Alignment.center,
                      child: Text(
                        piece,
                        style: TextStyle(
                          fontSize: 28,
                          color: piece.isNotEmpty && _isWhite(piece)
                              ? Colors.white
                              : Colors.black87,
                          shadows: const [
                            Shadow(color: Colors.black54, blurRadius: 2),
                          ],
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
    );
  }
}

class FimLudoPage extends StatefulWidget {
  const FimLudoPage({super.key, required this.bangla});

  final bool bangla;

  @override
  State<FimLudoPage> createState() => _FimLudoPageState();
}

class _FimLudoPageState extends State<FimLudoPage> {
  final _random = Random();
  final _tokens = [0, 0, 0, 0];
  int _dice = 1;
  bool _rolled = false;
  String _status = 'Roll the dice, then tap a token.';

  void _reset() {
    for (var i = 0; i < _tokens.length; i++) {
      _tokens[i] = 0;
    }
    _dice = 1;
    _rolled = false;
    _status = 'Roll the dice, then tap a token.';
  }

  void _roll() {
    setState(() {
      _dice = _random.nextInt(6) + 1;
      _rolled = true;
      _status = 'Dice: $_dice — tap any token to move it.';
    });
  }

  void _moveToken(int index) {
    if (!_rolled) {
      setState(() => _status = 'Roll the dice first.');
      return;
    }
    setState(() {
      final before = _tokens[index];
      _tokens[index] = min(20, before + _dice);
      _rolled = false;
      _status = _tokens[index] == 20
          ? 'Token ${index + 1} reached home.'
          : 'Token ${index + 1} moved $_dice spaces.';
    });
  }

  @override
  Widget build(BuildContext context) {
    const colors = [Colors.red, Colors.blue, Colors.green, Colors.orange];
    return _FimGameScaffold(
      title: 'FIM Ludo Board',
      onReset: () => setState(_reset),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _FimGameHeader(
            title: widget.bangla ? 'FIM লুডু বোর্ড' : 'Local ludo board',
            subtitle: widget.bangla
                ? 'Dice roll করে নিজের token-এ ট্যাপ করুন। pass-and-play, internet লাগবে না।'
                : 'Roll, choose a token and race it home. A simple local pass-and-play board.',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _FimStatChip(label: 'Dice', value: '$_dice'),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _status,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: .72),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 330,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade50, Colors.teal.shade100],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.green.shade300),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _LudoTrackPainter()),
                ),
                const Align(
                  alignment: Alignment.center,
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white,
                    child: Text(
                      'HOME',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                for (var i = 0; i < 4; i++)
                  Align(
                    alignment: [
                      Alignment.topLeft,
                      Alignment.topRight,
                      Alignment.bottomLeft,
                      Alignment.bottomRight,
                    ][i],
                    child: Padding(
                      padding: const EdgeInsets.all(26),
                      child: InkWell(
                        key: ValueKey('ludo-token-$i'),
                        borderRadius: BorderRadius.circular(40),
                        onTap: () => _moveToken(i),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: colors[i],
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${_tokens[i]}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const Text(
                                'tap',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            key: const ValueKey('ludo-roll'),
            onPressed: _roll,
            icon: const Icon(Icons.casino_rounded),
            label: Text(widget.bangla ? 'Dice Roll' : 'Roll Dice'),
          ),
        ],
      ),
    );
  }
}

class _LudoTrackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .82)
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width * .18, size.height * .18)
      ..lineTo(size.width * .82, size.height * .18)
      ..lineTo(size.width * .82, size.height * .82)
      ..lineTo(size.width * .18, size.height * .82)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FimMatch3Page extends StatefulWidget {
  const FimMatch3Page({super.key, required this.bangla});

  final bool bangla;

  @override
  State<FimMatch3Page> createState() => _FimMatch3PageState();
}

class _FimMatch3PageState extends State<FimMatch3Page> {
  static const _side = 6;
  final _random = Random();
  final _symbols = ['🥭', '🌴', '⭐', '🦋', '🍍', '🌺'];
  late List<String> _grid;
  int? _selected;
  int _score = 0;
  int _moves = 20;
  String _status = 'Tap two neighbouring tiles to swap.';

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    do {
      _grid = List.generate(_side * _side, (_) => _randomSymbol());
    } while (_findMatches().isNotEmpty || !_hasPossibleMove());
    _selected = null;
    _score = 0;
    _moves = 20;
    _status = 'Tap two neighbouring tiles to swap.';
  }

  String _randomSymbol() => _symbols[_random.nextInt(_symbols.length)];

  bool _adjacent(int first, int second) {
    return ((first ~/ _side) - (second ~/ _side)).abs() +
            ((first % _side) - (second % _side)).abs() ==
        1;
  }

  Set<int> _findMatches() {
    final found = <int>{};
    for (var row = 0; row < _side; row++) {
      for (var column = 0; column <= _side - 3; column++) {
        final index = row * _side + column;
        if (_grid[index] == _grid[index + 1] &&
            _grid[index] == _grid[index + 2]) {
          found.addAll([index, index + 1, index + 2]);
        }
      }
    }
    for (var column = 0; column < _side; column++) {
      for (var row = 0; row <= _side - 3; row++) {
        final index = row * _side + column;
        if (_grid[index] == _grid[index + _side] &&
            _grid[index] == _grid[index + _side * 2]) {
          found.addAll([index, index + _side, index + _side * 2]);
        }
      }
    }
    return found;
  }

  bool _hasPossibleMove() {
    for (var first = 0; first < _grid.length; first++) {
      for (var second = first + 1; second < _grid.length; second++) {
        if (!_adjacent(first, second)) {
          continue;
        }
        final temp = _grid[first];
        _grid[first] = _grid[second];
        _grid[second] = temp;
        final works = _findMatches().isNotEmpty;
        _grid[second] = _grid[first];
        _grid[first] = temp;
        if (works) {
          return true;
        }
      }
    }
    return false;
  }

  void _collapseAndRefill() {
    for (var column = 0; column < _side; column++) {
      var writeRow = _side - 1;
      for (var row = _side - 1; row >= 0; row--) {
        final value = _grid[row * _side + column];
        if (value.isNotEmpty) {
          _grid[writeRow * _side + column] = value;
          writeRow--;
        }
      }
      while (writeRow >= 0) {
        _grid[writeRow * _side + column] = _randomSymbol();
        writeRow--;
      }
    }
  }

  void _tap(int index) {
    if (_moves == 0) {
      return;
    }
    if (_selected == null) {
      setState(() {
        _selected = index;
        _status = 'Now tap a neighbouring tile.';
      });
      return;
    }
    if (!_adjacent(_selected!, index)) {
      setState(() {
        _selected = index;
        _status = 'Choose a tile beside the selected tile.';
      });
      return;
    }

    setState(() {
      final first = _selected!;
      final temp = _grid[first];
      _grid[first] = _grid[index];
      _grid[index] = temp;
      final matches = _findMatches();
      if (matches.isEmpty) {
        _grid[index] = _grid[first];
        _grid[first] = temp;
        _status = 'No match — try a different swap.';
      } else {
        _moves--;
        var chain = matches;
        var cleared = 0;
        while (chain.isNotEmpty) {
          cleared += chain.length;
          for (final cell in chain) {
            _grid[cell] = '';
          }
          _collapseAndRefill();
          chain = _findMatches();
        }
        _score += cleared * 10;
        _status = 'Great match! $cleared tiles cleared.';
      }
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scoreLabel = widget.bangla ? 'স্কোর' : 'Score';
    final movesLabel = widget.bangla ? 'চাল' : 'Moves';
    return _FimGameScaffold(
      title: 'FIM Match-3',
      onReset: () => setState(_newGame),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _FimGameHeader(
            title: widget.bangla ? 'FIM Match-3' : 'Malaysian Aura Match-3',
            subtitle: widget.bangla
                ? 'নিজস্ব ফল, পাম, প্রজাপতি ও ফুলের symbol মিলিয়ে score করুন।'
                : 'An original Malaysia-inspired tile game with fruit, palm, butterflies and flowers.',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _FimStatChip(label: scoreLabel, value: '$_score'),
              const SizedBox(width: 8),
              _FimStatChip(label: movesLabel, value: '$_moves'),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _status,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AspectRatio(
            aspectRatio: 1,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _grid.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _side,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
              ),
              itemBuilder: (_, index) => Semantics(
                button: true,
                label: 'Match tile ${index + 1}',
                child: InkWell(
                  key: ValueKey('match3-tile-$index'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _tap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 130),
                    decoration: BoxDecoration(
                      color: _selected == index
                          ? _fimGold
                          : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _selected == index
                            ? _fimRed
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _grid[index],
                      style: const TextStyle(fontSize: 25),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_moves == 0) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => setState(_newGame),
              icon: const Icon(Icons.replay_rounded),
              label: Text(widget.bangla ? 'আবার খেলুন' : 'Play again'),
            ),
          ],
        ],
      ),
    );
  }
}

class _FimCard {
  const _FimCard({required this.rank, required this.suit});

  final int rank;
  final int suit;

  String get symbol => const ['♠', '♥', '♦', '♣'][suit];
  bool get isRed => suit == 1 || suit == 2;
}

class FimSolitairePage extends StatefulWidget {
  const FimSolitairePage({super.key, required this.bangla});

  final bool bangla;

  @override
  State<FimSolitairePage> createState() => _FimSolitairePageState();
}

class _FimSolitairePageState extends State<FimSolitairePage> {
  final _random = Random();
  late List<List<_FimCard>> _tableau;
  late List<_FimCard> _stock;
  late List<_FimCard> _waste;
  late List<int> _foundations;
  String _status =
      'Tap Stock to draw. Tap an exposed card to send it to foundation.';

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    final deck = [
      for (var suit = 0; suit < 4; suit++)
        for (var rank = 1; rank <= 13; rank++) _FimCard(rank: rank, suit: suit),
    ]..shuffle(_random);
    _tableau = List.generate(7, (_) => <_FimCard>[]);
    var cursor = 0;
    for (var column = 0; column < 7; column++) {
      for (var row = 0; row <= column; row++) {
        _tableau[column].add(deck[cursor++]);
      }
    }
    _stock = deck.sublist(cursor);
    _waste = [];
    _foundations = [0, 0, 0, 0];
    _status =
        'Tap Stock to draw. Tap an exposed card to send it to foundation.';
  }

  String _cardName(_FimCard card) {
    final rank = switch (card.rank) {
      1 => 'A',
      11 => 'J',
      12 => 'Q',
      13 => 'K',
      _ => '${card.rank}',
    };
    return '$rank${card.symbol}';
  }

  bool _moveToFoundation(_FimCard card, {required VoidCallback removeSource}) {
    if (_foundations[card.suit] + 1 != card.rank) {
      _status =
          'Foundation ${card.symbol} needs ${_foundations[card.suit] + 1} next.';
      return false;
    }
    _foundations[card.suit] = card.rank;
    removeSource();
    _status = '${_cardName(card)} moved to foundation.';
    return true;
  }

  void _drawStock() {
    setState(() {
      if (_stock.isEmpty) {
        if (_waste.isEmpty) {
          _status = 'No cards left. Start a new game.';
        } else {
          _stock = _waste.reversed.toList();
          _waste = [];
          _status = 'Waste recycled into Stock.';
        }
        return;
      }
      _waste.add(_stock.removeLast());
      _status = 'Waste card: ${_cardName(_waste.last)}. Tap it to play.';
    });
  }

  void _tapWaste() {
    if (_waste.isEmpty) {
      setState(() => _status = 'Draw a card from Stock first.');
      return;
    }
    setState(() {
      final card = _waste.last;
      _moveToFoundation(card, removeSource: _waste.removeLast);
    });
  }

  void _tapTableau(int column) {
    if (_tableau[column].isEmpty) {
      setState(() => _status = 'That tableau is empty.');
      return;
    }
    setState(() {
      final card = _tableau[column].last;
      _moveToFoundation(card, removeSource: _tableau[column].removeLast);
    });
  }

  Widget _cardFace(
    _FimCard? card, {
    required String keyName,
    VoidCallback? onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: onTap != null,
      label: card == null ? keyName : 'Card ${_cardName(card)}',
      child: InkWell(
        key: ValueKey(keyName),
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 48,
          height: 68,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: card == null ? scheme.surfaceContainerHighest : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: scheme.outline.withValues(alpha: .7)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 3,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: card == null
              ? Text(
                  keyName == 'solitaire-stock' ? 'STOCK' : 'WASTE',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                )
              : Text(
                  _cardName(card),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: card.isRed ? _fimRed : Colors.black87,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final foundationTotal = _foundations.fold<int>(
      0,
      (sum, value) => sum + value,
    );
    return _FimGameScaffold(
      title: 'FIM Solitaire',
      onReset: () => setState(_newGame),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
        children: [
          _FimGameHeader(
            title: widget.bangla ? 'FIM Solitaire' : 'Solitaire Sprint',
            subtitle: widget.bangla
                ? 'Stock থেকে card তুলুন এবং প্রতিটি suit-এর foundation ১ থেকে ১৩ সাজান।'
                : 'Draw from Stock and build each suit foundation from Ace to King.',
          ),
          const SizedBox(height: 12),
          Text(
            _status,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: .72),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _cardFace(null, keyName: 'solitaire-stock', onTap: _drawStock),
              _cardFace(
                _waste.isEmpty ? null : _waste.last,
                keyName: 'solitaire-waste',
                onTap: _tapWaste,
              ),
              for (var suit = 0; suit < 4; suit++)
                _FimStatChip(
                  label: const ['♠', '♥', '♦', '♣'][suit],
                  value: '${_foundations[suit]}',
                ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Foundation progress: $foundationTotal / 52',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(5, 12, 5, 14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var column = 0; column < _tableau.length; column++)
                  Expanded(
                    child: Column(
                      children: [
                        for (var row = 0; row < _tableau[column].length; row++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: _cardFace(
                              _tableau[column][row],
                              keyName: 'solitaire-card-$column-$row',
                              onTap: row == _tableau[column].length - 1
                                  ? () => _tapTableau(column)
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FimRunnerPage extends StatefulWidget {
  const FimRunnerPage({super.key, required this.bangla});

  final bool bangla;

  @override
  State<FimRunnerPage> createState() => _FimRunnerPageState();
}

class _FimRunnerPageState extends State<FimRunnerPage> {
  Timer? _timer;
  final _random = Random();
  int _lane = 1;
  int _obstacleLane = 0;
  double _obstacleProgress = 0;
  int _score = 0;
  bool _running = false;
  String _status = 'Tap a lane to move. Press Start when you are ready.';

  void _start() {
    _timer?.cancel();
    setState(() {
      _running = true;
      _score = 0;
      _lane = 1;
      _obstacleProgress = 0;
      _obstacleLane = _random.nextInt(3);
      _status = 'Dodge the warning signs by changing lanes.';
    });
    _timer = Timer.periodic(const Duration(milliseconds: 110), (_) {
      if (!mounted || !_running) {
        return;
      }
      setState(() {
        _obstacleProgress += .045;
        _score++;
        if (_obstacleProgress >= .82 && _obstacleLane == _lane) {
          _running = false;
          _timer?.cancel();
          _status = 'Crash! Tap Restart and try another lane.';
        } else if (_obstacleProgress >= 1) {
          _obstacleProgress = 0;
          _obstacleLane = _random.nextInt(3);
        }
      });
    });
  }

  void _moveToLane(double position, double width) {
    if (width <= 0) {
      return;
    }
    final nextLane = (position / (width / 3)).floor().clamp(0, 2).toInt();
    if (_lane != nextLane) {
      setState(() => _lane = nextLane);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _FimGameScaffold(
      title: 'FIM Runner',
      onReset: () {
        _timer?.cancel();
        setState(() {
          _running = false;
          _score = 0;
          _obstacleProgress = 0;
          _status = 'Tap a lane to move. Press Start when you are ready.';
        });
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              children: [
                _FimGameHeader(
                  title: widget.bangla ? 'FIM Runner' : 'LRT Lane Runner',
                  subtitle: widget.bangla
                      ? 'তিনটি lane-এর মধ্যে tap বা swipe করে warning এড়িয়ে চলুন।'
                      : 'Tap or swipe between three lanes to dodge incoming warning signs.',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _FimStatChip(
                      label: widget.bangla ? 'স্কোর' : 'Score',
                      value: '$_score',
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _status,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LayoutBuilder(
                builder: (context, constraints) => GestureDetector(
                  key: const ValueKey('runner-arena'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) => _moveToLane(
                    details.localPosition.dx,
                    constraints.maxWidth,
                  ),
                  onHorizontalDragUpdate: (details) => _moveToLane(
                    details.localPosition.dx,
                    constraints.maxWidth,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: const LinearGradient(
                        colors: [Color(0xff020633), Color(0xff13256a)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Row(
                          children: List.generate(
                            3,
                            (index) => Expanded(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border(
                                    right: index == 2
                                        ? BorderSide.none
                                        : BorderSide(
                                            color: Colors.white.withValues(
                                              alpha: .16,
                                            ),
                                          ),
                                  ),
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: constraints.maxHeight * _obstacleProgress,
                          left:
                              constraints.maxWidth * (_obstacleLane + .5) / 3 -
                              18,
                          child: const Icon(
                            Icons.warning_amber_rounded,
                            color: _fimGold,
                            size: 36,
                          ),
                        ),
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 100),
                          bottom: 22,
                          left: constraints.maxWidth * (_lane + .5) / 3 - 21,
                          child: const Icon(
                            Icons.directions_run_rounded,
                            color: Colors.white,
                            size: 44,
                          ),
                        ),
                        Positioned(
                          top: 14,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              _running ? 'RUNNING' : 'READY',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .64),
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 18),
            child: FilledButton.icon(
              key: const ValueKey('runner-start'),
              onPressed: _start,
              icon: Icon(
                _running ? Icons.restart_alt_rounded : Icons.play_arrow_rounded,
              ),
              label: Text(_running ? 'Restart' : 'Start run'),
            ),
          ),
        ],
      ),
    );
  }
}
