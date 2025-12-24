import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class VideoScreen extends ConsumerStatefulWidget {
  static VideoScreen builder(
    BuildContext context,
    GoRouterState state,
  ) =>
      const VideoScreen();
  
  const VideoScreen({super.key});

  @override
  ConsumerState<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends ConsumerState<VideoScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isVideoOn = false;
  bool _isObstacleDetectionOn = false;
  bool _isInitializing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeCameras();
  }

  Future<void> _initializeCameras() async {
    try {
      _cameras = await availableCameras();
      print('📷 Found ${_cameras?.length ?? 0} cameras');
    } catch (e) {
      print('❌ Error getting cameras: $e');
      setState(() {
        _errorMessage = 'Failed to get cameras: $e';
      });
    }
  }

  Future<void> _startCamera() async {
    if (_cameras == null || _cameras!.isEmpty) {
      setState(() {
        _errorMessage = 'No cameras available';
      });
      return;
    }

    // Request camera permission
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() {
        _errorMessage = 'Camera permission denied';
      });
      return;
    }

    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      _cameraController = CameraController(
        _cameras![0],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      
      if (mounted) {
        setState(() {
          _isVideoOn = true;
          _isInitializing = false;
        });
      }
    } catch (e) {
      print('❌ Error initializing camera: $e');
      setState(() {
        _isInitializing = false;
        _errorMessage = 'Failed to start camera: $e';
      });
    }
  }

  Future<void> _stopCamera() async {
    if (_cameraController != null) {
      await _cameraController!.dispose();
      _cameraController = null;
    }
    setState(() {
      _isVideoOn = false;
      _isObstacleDetectionOn = false;
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video & Obstacle Detection'),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: Colors.black,
        child: Column(
          children: [
            // Video preview area
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                color: Colors.grey.shade900,
                child: _isInitializing
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Colors.green.shade400),
                            const SizedBox(height: 20),
                            Text(
                              'Initializing camera...',
                              style: TextStyle(color: Colors.grey.shade400),
                            ),
                          ],
                        ),
                      )
                    : _errorMessage != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    size: 60,
                                    color: Colors.red.shade400,
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    _errorMessage!,
                                    style: TextStyle(
                                      color: Colors.red.shade400,
                                      fontSize: 16,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : _isVideoOn && _cameraController != null && _cameraController!.value.isInitialized
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  CameraPreview(_cameraController!),
                                  if (_isObstacleDetectionOn)
                                    Positioned(
                                      top: 20,
                                      left: 0,
                                      right: 0,
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.shade900.withOpacity(0.8),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: Colors.orange.shade400,
                                              width: 2,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.warning_amber_rounded,
                                                color: Colors.orange.shade400,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                'Obstacle Detection Active',
                                                style: TextStyle(
                                                  color: Colors.orange.shade400,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              )
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.videocam_off,
                                      size: 100,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      'Video Off',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
              ),
            ),
            
            // Controls area
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Video toggle button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isVideoOn
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                        ),
                        icon: Icon(
                          _isVideoOn ? Icons.videocam_off : Icons.videocam,
                          size: 32,
                        ),
                        label: Text(
                          _isVideoOn ? 'Stop Video' : 'Start Video',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            if (_isVideoOn) {
                              _stopCamera();
                            } else {
                              _startCamera();
                            }
                          });
                        },
                      ),
                    ),
                    
                    // Obstacle detection button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isObstacleDetectionOn
                              ? Colors.orange.shade700
                              : Colors.grey.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                        ),
                        icon: Icon(
                          _isObstacleDetectionOn
                              ? Icons.sensors
                              : Icons.sensors_off,
                          size: 32,
                        ),
                        label: Text(
                          _isObstacleDetectionOn
                              ? 'Obstacle Detection: ON'
                              : 'Obstacle Detection: OFF',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: _isVideoOn
                            ? () {
                                setState(() {
                                  _isObstacleDetectionOn = !_isObstacleDetectionOn;
                                });
                                
                                // Show feedback
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      _isObstacleDetectionOn
                                          ? '⚠️ Obstacle detection enabled'
                                          : 'Obstacle detection disabled',
                                    ),
                                    duration: const Duration(seconds: 2),
                                    backgroundColor: _isObstacleDetectionOn
                                        ? Colors.orange.shade700
                                        : Colors.grey.shade700,
                                  ),
                                );
                              }
                            : null, // Disabled when video is off
                      ),
                    ),
                    
                    // Info text
                    if (!_isVideoOn)
                      Text(
                        'Start video to enable obstacle detection',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
