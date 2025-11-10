import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {
  static const String _musicEnabledKey = 'musicEnabled';
  static const String _soundEffectsEnabledKey = 'soundEffectsEnabled';
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _soundEffectsPlayer = AudioPlayer();
  bool _isMusicEnabled = true;
  bool _isSoundEffectsEnabled = true;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _wasPlayingBeforePause = false;

  bool get isMusicEnabled => _isMusicEnabled;
  bool get isSoundEffectsEnabled => _isSoundEffectsEnabled;

  @override
  void onInit() {
    super.onInit();
    // Configure players for simultaneous playback
    // Background music uses mediaPlayer mode (default)
    _audioPlayer.setPlayerMode(PlayerMode.mediaPlayer);
    // Sound effects use lowLatency mode for immediate playback without interrupting music
    _soundEffectsPlayer.setPlayerMode(PlayerMode.lowLatency);
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isMusicEnabled = prefs.getBool(_musicEnabledKey) ?? true; // Default: true
    _isSoundEffectsEnabled =
        prefs.getBool(_soundEffectsEnabledKey) ?? true; // Default: true

    if (_isMusicEnabled) {
      await _startMusic();
    }
    update();
  }

  Future<void> toggleMusic(bool value) async {
    _isMusicEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicEnabledKey, value);

    if (_isMusicEnabled) {
      await _startMusic();
    } else {
      await _stopMusic();
    }
    update();
  }

  Future<void> toggleSoundEffects(bool value) async {
    _isSoundEffectsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEffectsEnabledKey, value);
    update();
  }

  Future<void> playButtonPressSound() async {
    if (!_isSoundEffectsEnabled) return;

    try {
      // Ensure sound effects don't interfere with background music
      // Set release mode to release so it doesn't hold the audio session
      await _soundEffectsPlayer.setReleaseMode(ReleaseMode.release);
      // Use separate player for sound effects to avoid interfering with background music
      await _soundEffectsPlayer.play(AssetSource('sounds/button_press.mp3'));
      // await _audioPlayer.play(AssetSource('sounds/background_music.wav'));
    } catch (e) {
      debugPrint('Error playing button press sound: $e');
    }
  }

  Future<void> _startMusic() async {
    // Prevent concurrent operations
    if (_isLoading) return;

    // Check current player state
    final currentState = _audioPlayer.state;

    // If already playing, don't restart (this prevents mid-track interruptions)
    if (_isPlaying && currentState == PlayerState.playing) {
      // Ensure loop mode is still set
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      return;
    }

    _isLoading = true;
    try {
      // Only stop if there's something playing or paused
      if (currentState == PlayerState.playing ||
          currentState == PlayerState.paused) {
        await _audioPlayer.stop();
      }

      // Set loop mode before playing
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      // Start playing
      await _audioPlayer.play(AssetSource('sounds/garden_music.mp3'));
      _isPlaying = true;
    } catch (e) {
      debugPrint('Error playing music: $e');
      _isPlaying = false;
    } finally {
      _isLoading = false;
    }
  }

  Future<void> _stopMusic() async {
    // Prevent concurrent operations
    if (_isLoading) return;

    if (!_isPlaying) return;

    _isLoading = true;
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
    } catch (e) {
      debugPrint('Error stopping music: $e');
    } finally {
      _isLoading = false;
    }
  }

  /// Pause music when app goes to background
  Future<void> pauseMusic() async {
    if (!_isMusicEnabled) return;

    try {
      final currentState = _audioPlayer.state;
      if (currentState == PlayerState.playing) {
        _wasPlayingBeforePause = true;
        await _audioPlayer.pause();
      }
    } catch (e) {
      debugPrint('Error pausing music: $e');
    }
  }

  /// Resume music when app comes to foreground
  Future<void> resumeMusic() async {
    if (!_isMusicEnabled || !_wasPlayingBeforePause) return;

    try {
      final currentState = _audioPlayer.state;
      if (currentState == PlayerState.paused) {
        await _audioPlayer.resume();
        _wasPlayingBeforePause = false;
      } else if (currentState == PlayerState.stopped) {
        // If stopped, restart the music
        await _startMusic();
        _wasPlayingBeforePause = false;
      }
    } catch (e) {
      debugPrint('Error resuming music: $e');
      _wasPlayingBeforePause = false;
    }
  }

  @override
  void onClose() {
    _audioPlayer.dispose();
    _soundEffectsPlayer.dispose();
    super.onClose();
  }
}
