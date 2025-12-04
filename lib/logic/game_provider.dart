import 'package:flutter_riverpod/flutter_riverpod.dart';

// State class for the game
class GameState {
  final int totalScore;
  final int unlockedLevels;
  final Map<int, int> levelStars; // Level ID -> Stars earned (0-3)

  GameState({
    this.totalScore = 0,
    this.unlockedLevels = 1,
    this.levelStars = const {},
  });

  GameState copyWith({
    int? totalScore,
    int? unlockedLevels,
    Map<int, int>? levelStars,
  }) {
    return GameState(
      totalScore: totalScore ?? this.totalScore,
      unlockedLevels: unlockedLevels ?? this.unlockedLevels,
      levelStars: levelStars ?? this.levelStars,
    );
  }
}

// Notifier to manage the state
class GameNotifier extends StateNotifier<GameState> {
  GameNotifier() : super(GameState());

  void addScore(int points) {
    state = state.copyWith(totalScore: state.totalScore + points);
  }

  void completeLevel(int levelId, int stars) {
    // Update stars if better than previous
    final currentStars = state.levelStars[levelId] ?? 0;
    final newStars = stars > currentStars ? stars : currentStars;
    
    final newLevelStars = Map<int, int>.from(state.levelStars);
    newLevelStars[levelId] = newStars;

    // Unlock next level if this is the highest unlocked level
    int newUnlockedLevels = state.unlockedLevels;
    if (levelId == state.unlockedLevels && levelId < 3) { // Max 3 levels for now
      newUnlockedLevels++;
    }

    state = state.copyWith(
      levelStars: newLevelStars,
      unlockedLevels: newUnlockedLevels,
    );
  }
}

// The global provider
final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier();
});
