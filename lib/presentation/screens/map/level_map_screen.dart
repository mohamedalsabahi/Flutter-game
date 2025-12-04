import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/strings.dart';
import '../../../logic/game_provider.dart';

class LevelMapScreen extends ConsumerWidget {
  const LevelMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.levels)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildLevelCard(
            context,
            1,
            AppStrings.level1Title,
            "تعلم وظيفة الدم",
            gameState.unlockedLevels >= 1,
            gameState.levelStars[1] ?? 0,
          ),
          _buildLevelCard(
            context,
            2,
            AppStrings.level2Title,
            "ساعد الخلايا المنجلية",
            gameState.unlockedLevels >= 2,
            gameState.levelStars[2] ?? 0,
          ),
          _buildLevelCard(
            context,
            3,
            AppStrings.level3Title,
            "مصنع الدم",
            gameState.unlockedLevels >= 3,
            gameState.levelStars[3] ?? 0,
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(
    BuildContext context,
    int id,
    String title,
    String subtitle,
    bool isUnlocked,
    int stars,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isUnlocked ? Colors.red : Colors.grey,
          child: Text(
            "$id",
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            return Icon(
              index < stars ? Icons.star : Icons.star_border,
              color: Colors.amber,
            );
          }),
        ),
        enabled: isUnlocked,
        onTap: isUnlocked ? () => context.push('/game/$id') : null,
      ),
    );
  }
}
