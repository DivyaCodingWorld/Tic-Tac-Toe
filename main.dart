import 'dart:math';
import 'package:flutter/material.dart';
void main() {
  runApp(TicTacToeApp());
}
class TicTacToeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      home: TicTacToePage(),
    );
  }
}
class TicTacToePage extends StatefulWidget {
  @override
  _TicTacToePageState createState() => _TicTacToePageState();
}
class _TicTacToePageState extends State<TicTacToePage> {
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  bool gameOver = false;
  String resultMessage = '';
  int scoreX = 0;
  int scoreO = 0;
  bool singlePlayer = false;
  Random random = Random();
  final List<List<int>> winPatterns = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];
  void resetBoard({bool keepScore = true}) {
    setState(() {
      board = List.filled(9, '');
      currentPlayer = 'X';
      gameOver = false;
      resultMessage = '';
      if (!keepScore) {
        scoreX = 0;
        scoreO = 0;
      }
    });
  }
  void makeMove(int index) {
    if (board[index] != '' || gameOver) return;

    setState(() {
      board[index] = currentPlayer;
    });

    _checkGameState();

    if (!gameOver) {
      _switchPlayer();
      if (singlePlayer && currentPlayer == 'O') {
        Future.delayed(Duration(milliseconds: 300), () {
          _aiMove();
        });
      }
    }
  }
  void _switchPlayer() {
    setState(() {
      currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
    });
  }
  void _aiMove() {
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'O';
        if (_isWinner('O')) {
          setState(() {});
          _checkGameState();
          if (!gameOver) _switchPlayer();
          return;
        }
        board[i] = '';
      }
    }

    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'X';
        if (_isWinner('X')) {
          board[i] = 'O';
          setState(() {});
          _checkGameState();
          if (!gameOver) _switchPlayer();
          return;
        }
        board[i] = '';
      }
    }

    if (board[4] == '') {
      board[4] = 'O';
      setState(() {});
      _checkGameState();
      if (!gameOver) _switchPlayer();
      return;
    }

    List<int> corners = [0, 2, 6, 8].where((i) => board[i] == '').toList();
    if (corners.isNotEmpty) {
      board[corners[random.nextInt(corners.length)]] = 'O';
      setState(() {});
      _checkGameState();
      if (!gameOver) _switchPlayer();
      return;
    }

    List<int> avail =
        List.generate(9, (i) => i).where((i) => board[i] == '').toList();
    if (avail.isNotEmpty) {
      board[avail[random.nextInt(avail.length)]] = 'O';
      setState(() {});
      _checkGameState();
      if (!gameOver) _switchPlayer();
    }
  }

  bool _isWinner(String player) {
    for (var p in winPatterns) {
      if (board[p[0]] == player &&
          board[p[1]] == player &&
          board[p[2]] == player) {
        return true;
      }
    }
    return false;
  }

  void _checkGameState() {
    if (_isWinner(currentPlayer)) {
      gameOver = true;
      resultMessage = '$currentPlayer wins!';
      if (currentPlayer == 'X') {
        scoreX++;
      } else {
        scoreO++;
      }
      _showResultDialog(resultMessage);
      return;
    }

    if (!board.contains('')) {
      gameOver = true;
      resultMessage = "It's a draw!";
      _showResultDialog(resultMessage);
    }
  }

  void _showResultDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(message),
        content: Text('Score — X: $scoreX    O: $scoreO'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              resetBoard(keepScore: true);
            },
            child: Text('Play Again'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              resetBoard(keepScore: false);
            },
            child: Text('Reset Score'),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(int i) {
    return GestureDetector(
      onTap: () {
        makeMove(i);
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Center(
          child: Text(
            board[i],
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: board[i] == 'X'
                  ? Colors.indigo.shade700
                  : Colors.red.shade700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBoard() {
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        itemCount: 9,
        gridDelegate:
            SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
        itemBuilder: (context, index) {
          return _buildCell(index);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tic Tac Toe'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Player: $currentPlayer", style: TextStyle(fontSize: 18)),
                Row(
                  children: [
                    Text("Single Player"),
                    Switch(
                      value: singlePlayer,
                      onChanged: (val) {
                        setState(() {
                          singlePlayer = val;
                        });
                        resetBoard(keepScore: true);
                      },
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 12),
            Expanded(child: Center(child: _buildBoard())),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => resetBoard(keepScore: true),
              child: Text("New Round"),
            ),
            ElevatedButton(
              onPressed: () => resetBoard(keepScore: false),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: Text("Reset All"),
            ),
          ],
        ),
      ),
    );
  }
}