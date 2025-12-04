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
  double _screenWidth = 0;
  double _screenHeight = 0;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _screenWidth = MediaQuery.of(context).size.width;
      _screenHeight = MediaQuery.of(context).size.height;
      _showInstructions();
    });
  }

  void _showInstructions() {
    String title = "";
    String info = "";
    String howTo = "";

    switch (widget.levelId) {
      case 1:
        title = "نهر الدم";
        info = "الدم ينقل الأكسجين لكل الجسم.";
        howTo = "اضغط على فقاعات الأكسجين وتجنب الغازات الضارة.";
        break;
      case 2:
        title = "لغز الأشكال";
        info = "الخلايا المنجلية تحتاج للماء لتعمل جيداً.";
        howTo = "اضغط على الخلايا الهلالية لإصلاحها.";
        break;
      case 3:
        title = "المصنع";
        info = "نخاع العظم يحتاج للحديد والفيتامينات.";
        howTo = "التقط الطعام الصحي المتساقط.";
        break;
      case 4:
        title = "الجيش الأبيض";
        info = "المناعة تحمينا من الأمراض.";
        howTo = "اضغط على الفيروسات قبل وصولها للمركز.";
        break;
      case 5:
        title = "فرقة التخثر";
        info = "الصفائح الدموية توقف النزيف.";
        howTo = "اضغط على الجروح لسدها.";
        break;
      case 6:
        title = "طباخ الحديد";
        info = "اللحوم والخضروات غنية بالحديد.";
        howTo = "التقط الطعام الصحي وتجنب الحلويات.";
        break;
      case 7:
        title = "بطل الماء";
        info = "شرب الماء يحميك من نوبات الألم.";
        howTo = "اسحب زجاجة الماء للخلايا العطشى.";
        break;
      case 8:
        title = "سباق الصفائح";
        info = "يجب أن نكون سريعين في وقف النزيف.";
        howTo = "اضغط بسرعة على الجروح التي تظهر!";
        break;
      case 9:
        title = "وقت الدواء";
        info = "الالتزام بالدواء يحميك.";
        howTo = "اضغط عندما تكون الساعة في المنطقة الخضراء.";
        break;
      case 10:
        title = "الدفاع الأخير";
        info = "أنت بطل خارق الآن!";
        howTo = "اضغط على الفيروس العملاق لهزيمته!";
        break;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline, size: 50, color: Colors.blue),
            const SizedBox(height: 10),
            Text(info, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const Divider(),
            const Text("طريقة اللعب:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(howTo, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              context.pop();
              _startGame();
            },
            child: const Text("ابدأ اللعب"),
          ),
        ],
      ),
    );
  }

  void _startGame() {
    setState(() {
      _isPlaying = true;
    });
    
    _gameTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (mounted) {
        setState(() {
          _updateEntities();
        });
      }
    });

    _spawnTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        _spawnEntity();
        if (mounted) {
          setState(() {
            _timeLeft--;
          });
        }
      } else {
        _endGame();
      }
    });
  }

  void _spawnEntity() {
    if (!mounted) return;
    
    setState(() {
      switch (widget.levelId) {
        case 1: // Oxygen
          _entities.add(GameEntity(
            id: DateTime.now().millisecondsSinceEpoch,
            x: _random.nextDouble() * (_screenWidth - 50),
            y: _screenHeight,
            type: _random.nextBool() ? EntityType.oxygen : EntityType.co2,
          ));
          break;
        case 2: // Sickle
          _entities.add(GameEntity(
            id: DateTime.now().millisecondsSinceEpoch,
            x: -50,
            y: 100 + _random.nextDouble() * (_screenHeight - 200),
            type: EntityType.sickleCell,
          ));
          break;
        case 3: // Factory
          _entities.add(GameEntity(
            id: DateTime.now().millisecondsSinceEpoch,
            x: _random.nextDouble() * (_screenWidth - 50),
            y: -50,
            type: _random.nextInt(3) == 0 ? EntityType.vitamin : EntityType.iron,
          ));
          break;
        case 4: // Immunity
          double startX, startY;
          if (_random.nextBool()) {
            startX = _random.nextDouble() * _screenWidth;
            startY = _random.nextBool() ? -50 : _screenHeight;
          } else {
            startX = _random.nextBool() ? -50 : _screenWidth;
            startY = _random.nextDouble() * _screenHeight;
          }
          _entities.add(GameEntity(
            id: DateTime.now().millisecondsSinceEpoch,
            x: startX,
            y: startY,
            type: EntityType.virus,
            targetX: _screenWidth / 2,
            targetY: _screenHeight / 2,
          ));
          break;
        case 5: // Hemophilia
        case 8: // Platelet Rush (Faster/More)
           int limit = widget.levelId == 8 ? 8 : 5;
           if (_entities.length < limit) {
             _entities.add(GameEntity(
              id: DateTime.now().millisecondsSinceEpoch,
              x: 50 + _random.nextDouble() * (_screenWidth - 100),
              y: 100 + _random.nextDouble() * (_screenHeight - 200),
              type: EntityType.crack,
            ));
           }
          break;
        case 6: // Iron Chef (Food)
          _entities.add(GameEntity(
            id: DateTime.now().millisecondsSinceEpoch,
            x: _random.nextDouble() * (_screenWidth - 50),
            y: -50,
            type: _random.nextBool() ? EntityType.healthyFood : EntityType.junkFood,
          ));
          break;
        case 7: // Hydration (Sickle + Water)
           // Spawn Sickle Cells
           if (_random.nextBool()) {
             _entities.add(GameEntity(
              id: DateTime.now().millisecondsSinceEpoch,
              x: -50,
              y: 100 + _random.nextDouble() * (_screenHeight - 200),
              type: EntityType.sickleCell,
            ));
           }
           // Spawn Water Bottle (Player drags this, but for simplicity tap for now)
           if (_entities.where((e) => e.type == EntityType.water).isEmpty) {
              _entities.add(GameEntity(
                id: DateTime.now().millisecondsSinceEpoch,
                x: _screenWidth / 2,
                y: _screenHeight - 100,
                type: EntityType.water,
              ));
           }
          break;
        case 9: // Medicine (Clock)
          // Static clock, maybe spawn "Time Markers"
          if (_entities.isEmpty) {
             _entities.add(GameEntity(
              id: DateTime.now().millisecondsSinceEpoch,
              x: _screenWidth / 2 - 50,
              y: _screenHeight / 2 - 50,
              type: EntityType.clock,
            ));
          }
          break;
        case 10: // Boss
          if (_entities.where((e) => e.type == EntityType.boss).isEmpty) {
             _entities.add(GameEntity(
              id: DateTime.now().millisecondsSinceEpoch,
              x: _screenWidth / 2 - 75,
              y: 50,
              type: EntityType.boss,
            ));
          }
          // Spawn minions
          if (_random.nextBool()) {
             _entities.add(GameEntity(
              id: DateTime.now().millisecondsSinceEpoch,
              x: _random.nextDouble() * _screenWidth,
              y: -50,
              type: EntityType.virus,
              targetX: _screenWidth / 2,
              targetY: _screenHeight / 2,
            ));
          }
          break;
      }
    });
  }

  void _updateEntities() {
    for (var entity in _entities) {
      switch (widget.levelId) {
        case 1: // Up
          entity.y -= 3;
          break;
        case 2: // Right
        case 7:
          entity.x += 2;
          break;
        case 3: // Down
        case 6:
          entity.y += 4;
          break;
        case 4: // To Center
        case 10: // Minions to center
          if (entity.type == EntityType.virus) {
            double dx = entity.targetX! - entity.x;
            double dy = entity.targetY! - entity.y;
            double angle = atan2(dy, dx);
            entity.x += cos(angle) * 2;
            entity.y += sin(angle) * 2;
          } else if (entity.type == EntityType.boss) {
            // Boss moves side to side
            entity.x += sin(DateTime.now().millisecondsSinceEpoch / 500) * 5;
          }
          break;
        case 5: // Static
        case 8:
        case 9:
          break;
      }
    }
    
    _entities.removeWhere((e) {
      if (e.type == EntityType.water || e.type == EntityType.clock || e.type == EntityType.boss) return false;
      if (widget.levelId == 5 || widget.levelId == 8) return false;
      return e.y < -100 || e.y > _screenHeight + 100 || e.x < -100 || e.x > _screenWidth + 100;
    });
  }

  void _handleTap(GameEntity entity) {
    setState(() {
      switch (entity.type) {
        case EntityType.oxygen:
        case EntityType.healthyFood:
          _score += 10;
          _entities.remove(entity);
          break;
        case EntityType.co2:
        case EntityType.junkFood:
          _score -= 5;
          _entities.remove(entity);
          break;
        case EntityType.sickleCell:
          if (widget.levelId == 7) {
             // Need water logic, for now simple tap
             entity.type = EntityType.healthyCell;
             _score += 10;
          } else {
             entity.type = EntityType.healthyCell;
             _score += 10;
          }
          break;
        case EntityType.iron:
        case EntityType.vitamin:
          _score += 15;
          _entities.remove(entity);
          break;
        case EntityType.virus:
          _score += 20;
          _entities.remove(entity);
          break;
        case EntityType.crack:
          entity.type = EntityType.platelet;
          _score += 25;
          break;
        case EntityType.clock:
          // Simulate timing check
          _score += 10;
          break;
        case EntityType.boss:
          _score += 5; // Chip damage
          if (_score >= 300) { // Boss defeated
             _entities.remove(entity);
             _endGame();
          }
          break;
        default:
          break;
      }
    });
  }

  void _endGame() {
    _gameTimer.cancel();
    _spawnTimer.cancel();
    
    int stars = 1;
    if (_score > 100) stars = 2;
    if (_score > 200) stars = 3;

    ref.read(gameProvider.notifier).completeLevel(widget.levelId, stars);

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
              context.pop();
              context.pop();
            },
            child: const Text("حسناً"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    if (_isPlaying) {
      _gameTimer.cancel();
      _spawnTimer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Image.asset(
            "assets/images/background.png",
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(color: Colors.red[100]),
          ),
          
          // Entities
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
          
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.black),
              onPressed: () => context.pop(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntityWidget(GameEntity entity) {
    final double size = 60.0;
    switch (entity.type) {
      case EntityType.oxygen:
        return Image.asset("assets/images/oxygen.png", width: size, height: size, errorBuilder: (c,e,s) => const Icon(Icons.bubble_chart, color: Colors.blue));
      case EntityType.co2:
        return const Icon(Icons.cloud, color: Colors.grey, size: 50);
      case EntityType.sickleCell:
        return Image.asset("assets/images/sickle_cell.png", width: size, height: size, errorBuilder: (c,e,s) => const Icon(Icons.nights_stay, color: Colors.purple));
      case EntityType.healthyCell:
        return Image.asset("assets/images/healthy_cell.png", width: size, height: size, errorBuilder: (c,e,s) => const Icon(Icons.circle, color: Colors.red));
      case EntityType.iron:
        return const Icon(Icons.fitness_center, color: Colors.black, size: 50);
      case EntityType.vitamin:
        return const Icon(Icons.local_pharmacy, color: Colors.green, size: 50);
      case EntityType.virus:
        return Image.asset("assets/images/virus.png", width: size, height: size, errorBuilder: (c,e,s) => const Icon(Icons.coronavirus, color: Colors.green));
      case EntityType.crack:
        return const Icon(Icons.flash_on, color: Colors.black, size: 60);
      case EntityType.platelet:
        return const Icon(Icons.healing, color: Colors.orange, size: 60);
      case EntityType.healthyFood:
        return const Icon(Icons.restaurant, color: Colors.green, size: 50);
      case EntityType.junkFood:
        return const Icon(Icons.fastfood, color: Colors.red, size: 50);
      case EntityType.water:
        return const Icon(Icons.water_drop, color: Colors.blue, size: 60);
      case EntityType.clock:
        return const Icon(Icons.access_time, color: Colors.black, size: 80);
      case EntityType.boss:
        return const Icon(Icons.bug_report, color: Colors.purple, size: 150);
      default:
        return const SizedBox();
    }
  }
}

enum EntityType { 
  oxygen, co2, // Level 1
  sickleCell, healthyCell, // Level 2
  iron, vitamin, // Level 3
  virus, // Level 4
  crack, platelet, // Level 5
  healthyFood, junkFood, // Level 6
  water, // Level 7
  clock, // Level 9
  boss // Level 10
}

class GameEntity {
  int id;
  double x;
  double y;
  EntityType type;
  double? targetX;
  double? targetY;

  GameEntity({
    required this.id, 
    required this.x, 
    required this.y, 
    required this.type,
    this.targetX,
    this.targetY,
  });
}
