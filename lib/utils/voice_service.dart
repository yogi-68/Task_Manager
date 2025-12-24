import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceService {
  static final VoiceService _instance = VoiceService._internal();
  factory VoiceService() => _instance;
  VoiceService._internal();

  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  // Initialize voice services
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize Speech-to-Text
      bool available = await _speechToText.initialize(
        onError: (error) => print('❌ Speech recognition error: $error'),
        onStatus: (status) => print('🎤 Speech status: $status'),
      );

      if (available) {
        print('✅ Speech-to-text initialized');
      } else {
        print('⚠️ Speech-to-text not available');
      }

      // Initialize Text-to-Speech
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setSpeechRate(0.5); // Normal speed
      await _flutterTts.setVolume(1.0); // Maximum volume
      await _flutterTts.setPitch(1.0); // Normal pitch
      
      print('✅ Text-to-speech initialized');
      _isInitialized = true;
    } catch (e) {
      print('❌ Error initializing voice services: $e');
    }
  }

  // Request microphone permission
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    print('🎤 Microphone permission: $status');
    return status.isGranted;
  }

  // Start listening for speech input
  Future<String?> startListening({
    required Function(String) onResult,
    required Function(String) onError,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (!await requestMicrophonePermission()) {
      onError('Microphone permission denied');
      return null;
    }

    if (!_speechToText.isAvailable) {
      onError('Speech recognition not available');
      return null;
    }

    if (_speechToText.isListening) {
      await _speechToText.stop();
    }

    String recognizedText = '';

    try {
      await _speechToText.listen(
        onResult: (result) {
          recognizedText = result.recognizedWords;
          onResult(recognizedText);
          print('🎤 Recognized: $recognizedText');
        },
        listenFor: timeout,
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      );
    } catch (e) {
      print('❌ Error starting speech recognition: $e');
      onError('Failed to start speech recognition');
    }

    return recognizedText;
  }

  // Stop listening
  Future<void> stopListening() async {
    if (_speechToText.isListening) {
      await _speechToText.stop();
      print('🛑 Stopped listening');
    }
  }

  // Check if currently listening
  bool get isListening => _speechToText.isListening;

  // Speak text using TTS
  Future<void> speak(String text, {
    double rate = 0.5,
    double pitch = 1.0,
    double volume = 1.0,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      await _flutterTts.setVolume(volume);
      await _flutterTts.setSpeechRate(rate);
      await _flutterTts.setPitch(pitch);
      
      print('🔊 Speaking: $text');
      await _flutterTts.speak(text);
    } catch (e) {
      print('❌ Error speaking: $e');
    }
  }

  // Stop speaking
  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
  }

  // Announce task with TTS
  Future<void> announceTask({
    required String title,
    required String? note,
    required String time,
  }) async {
    String announcement = 'Task reminder. $title.';
    if (note != null && note.isNotEmpty) {
      announcement += ' Note: $note.';
    }
    announcement += ' Scheduled at $time.';
    
    await speak(announcement, rate: 0.45, volume: 1.0);
  }

  // Dispose
  Future<void> dispose() async {
    await stopListening();
    await stopSpeaking();
  }
}
