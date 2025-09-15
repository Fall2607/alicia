import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'app_colors.dart';

class CameraPage extends StatefulWidget {
  final String attendanceType;
  final String userLocation; // Tambahkan properti untuk lokasi

  const CameraPage({
    super.key,
    required this.attendanceType,
    required this.userLocation, // Jadikan wajib diisi
  });

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late List<CameraDescription> _cameras;
  CameraController? _controller;
  bool _isCameraInitialized = false;
  Future<void>? _initializationFuture;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializationFuture = _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      final frontCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras.first,
      );

      _controller = CameraController(
        frontCamera,
        ResolutionPreset.max,
        enableAudio: false,
      );

      await _controller!.initialize();
      await _controller!.setFocusMode(FocusMode.auto);
      await _controller!.setExposureMode(ExposureMode.auto);

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error initializing camera: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (!_controller!.value.isInitialized) return;

    try {
      await _controller!.setFlashMode(FlashMode.off);
      final XFile image = await _controller!.takePicture();
      final String notes = _notesController.text;

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Absen ${widget.attendanceType} berhasil!\n'
              'Lokasi: ${widget.userLocation}\n' // Tampilkan lokasi
              'Catatan: ${notes.isNotEmpty ? notes : '-'}\n'
              'Foto tersimpan di: ${image.path}',
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error mengambil gambar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SizedBox(
            height: MediaQuery.of(context).size.height,
            child: FutureBuilder<void>(
              future: _initializationFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  if (_isCameraInitialized && _controller != null) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: CameraPreview(_controller!),
                        ),
                        Center(
                          child: Container(
                            width: 250,
                            height: 350,
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(150),
                              border: Border.all(
                                color: AppColors.secondary,
                                width: 4,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: MediaQuery.of(context).size.height * 0.15,
                          child: const Text(
                            'Posisikan Wajah Anda',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(blurRadius: 10.0, color: Colors.black)
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 50,
                          left: 20,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back,
                                color: Colors.white, size: 30),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        Positioned(
                          bottom: 120,
                          left: 20,
                          right: 20,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _notesController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: 'Ketik catatan (opsional)...',
                                hintStyle: TextStyle(color: Colors.white70),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 40,
                          child: FloatingActionButton(
                            onPressed: _takePicture,
                            backgroundColor: AppColors.white,
                            child: const Icon(Icons.camera_alt,
                                color: AppColors.primary),
                          ),
                        )
                      ],
                    );
                  } else {
                    return const Center(
                        child: Text('Gagal memuat kamera.',
                            style: TextStyle(color: Colors.white)));
                  }
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
