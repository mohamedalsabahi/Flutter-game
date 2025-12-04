import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  static final AudioPlayer _bgmPlayer = AudioPlayer();
  static final AudioPlayer _sfxPlayer = AudioPlayer();

  static Future<void> init() async {
    // Preload sounds if needed
    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
  }

  static Future<void> playBGM() async {
    // Ensure you have bgm.mp3 in assets/audio/
    try {
      await _bgmPlayer.play(AssetSource('audio/bgm.mp3'), volume: 0.5);
    } catch (e) {
      print("Error playing BGM: $e");
    }
  }

  static Future<void> stopBGM() async {
    await _bgmPlayer.stop();
  }

  static Future<void> playSFX(String sfxName) async {
    // Ensure you have sfxName.mp3 in assets/audio/
    try {
      await _sfxPlayer.play(AssetSource('audio/$sfxName.mp3'));
    } catch (e) {
      print("Error playing SFX: $e");
    }
  }
}
