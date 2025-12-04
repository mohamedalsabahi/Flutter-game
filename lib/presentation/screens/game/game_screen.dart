import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../logic/game_provider.dart';

class GameScreen extends ConsumerStatefulWidget {
  final int levelId;

  const GameScreen({super.key, required this.levelId});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late Timer _gameTimer;
  late Timer _spawnTimer;
  int _score = 0;
  int _timeLeft = 30; // 30 seconds per level
  final List<GameEntity> _entities = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    // Game Loop
    _gameTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        _updateEntities();
      });
    });

    // Spawn Timer
    _spawnTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        _spawnEntity();
        setState(() {
          _timeLeft--;
        });
      } else {
        _endGame();
      }
    });
  }

  void _spawnEntity() {
    // Only spawn for Level 2 (Sickle Cell) for this demo
    if (widget.levelId == 2) {
      setState(() {
        _entities.add(GameEntity(
          id: DateTime.now().millisecondsSinceEpoch,
          x: -50, // Start off-screen left
          y: 100 + _random.nextDouble() * 300, // Random height
          type: EntityType.sickleCell,
        ));
      });
    }
  }

  void _updateEntities() {
    for (var entity in _entities) {
      entity.x += 2; // Move right
    }
    // Remove off-screen entities
    _entities.removeWhere((e) => e.x > MediaQuery.of(context).size.width);
  }

  void _handleTap(GameEntity entity) {
    if (entity.type == EntityType.sickleCell) {
      setState(() {
        // Transform to healthy cell
        entity.type = EntityType.healthyCell;
        _score += 10;
      });
      // Play sound here
    }
  }

  void _endGame() {
    _gameTimer.cancel();
    _spawnTimer.cancel();
    
    // Calculate stars
    int stars = 1;
    if (_score > 100) stars = 2;
    if (_score > 200) stars = 3;

    // Save progress
    ref.read(gameProvider.notifier).completeLevel(widget.levelId, stars);

    // Show Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("انتهت المرحلة!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("النقاط: $_score"),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return Icon(
                  index < stars ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 40,
                );
              }),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.pop(); // Close dialog
              context.pop(); // Back to map
            },
            child: const Text("حسناً"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _gameTimer.cancel();
    _spawnTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background (Blood Vessel)
          Container(
            color: Colors.red[100],
            width: double.infinity,
            height: double.infinity,
          ),
          
          // Game Entities
          ..._entities.map((e) => Positioned(
            left: e.x,
            top: e.y,
            child: GestureDetector(
              onTap: () => _handleTap(e),
              child: _buildEntityWidget(e),
            ),
          )),

          // HUD
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text("النقاط: $_score", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text("الوقت: $_timeLeft", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                ),
              ],
            ),
          ),
          
          // Back Button
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => context.pop(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntityWidget(GameEntity entity) {
    if (entity.type == EntityType.sickleCell) {
      return const Icon(Icons.nights_stay, color: Colors.purple, size: 50); // Crescent shape
    } else {
      return const Icon(Icons.circle, color: Colors.red, size: 50); // Round shape
    }
  }
}

enum EntityType { healthyCell, sickleCell }

class GameEntity {
  int id;
  double x;
  double y;
  EntityType type;

  GameEntity({required this.id, required this.x, required this.y, required this.type});
}
