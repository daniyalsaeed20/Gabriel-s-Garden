import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {
  static const String _musicEnabledKey = 'musicEnabled';
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isMusicEnabled = true;
  bool _isPlaying = false;
  bool _isLoading = false;

  bool get isMusicEnabled => _isMusicEnabled;

  @override
  void onInit() {
    super.onInit();
    _loadMusicPreference();
  }

  Future<void> _loadMusicPreference() async {
    final prefs = await SharedPreferences.getInstance();
    _isMusicEnabled = prefs.getBool(_musicEnabledKey) ?? true; // Default: true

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
      await _audioPlayer.play(AssetSource('sounds/background_music.wav'));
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

  @override
  void onClose() {
    _audioPlayer.dispose();
    super.onClose();
  }
}
