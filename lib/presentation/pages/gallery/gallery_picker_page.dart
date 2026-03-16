import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../bloc/journal/journal_bloc.dart';
import '../../bloc/journal/journal_event.dart';
import '../../../domain/entities/journal.dart';
import '../../../domain/repositories/ai_repository.dart';

class GalleryPickerPage extends StatefulWidget {
  const GalleryPickerPage({super.key});

  @override
  State<GalleryPickerPage> createState() => _GalleryPickerPageState();
}

class _GalleryPickerPageState extends State<GalleryPickerPage>
    with TickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  List<AssetEntity> _allPhotos = [];
  List<XFile> _selectedImages = [];
  bool _importing = false;
  int _importedCount = 0;
  bool _isAutoImportMode = false;
  bool _loadingGallery = false;
  int _totalPhotos = 0;

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Initialize animations
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    // Start animations
    _fadeController.forward();
    _scaleController.forward();
    _slideController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['autoImport'] == true) {
        setState(() => _isAutoImportMode = true);
        _autoImportAllFromGallery();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _autoImportAllFromGallery() async {
    // ตรวจสอบ platform ว่าเป็น mobile หรือไม่
    if (!Platform.isAndroid && !Platform.isIOS) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ฟีเจอร์นี้รองรับเฉพาะบนอุปกรณ์มือถือเท่านั้น'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      setState(() => _loadingGallery = false);
      return;
    }

    setState(() {
      _loadingGallery = true;
      _totalPhotos = 0;
    });

    try {
      final PermissionState permission =
          await PhotoManager.requestPermissionExtend();
      if (!permission.isAuth) {
        final storagePermission = await Permission.storage.request();
        final photosPermission = await Permission.photos.request();

        if (!storagePermission.isGranted && !photosPermission.isGranted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('ต้องการสิทธิ์เข้าถึงรูปภาพ')),
            );
          }
          setState(() => _loadingGallery = false);
          return;
        }
      }
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
      }
      setState(() => _loadingGallery = false);
      return;
    }

    try {
      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        hasAll: true,
      );

      List<AssetEntity> allPhotos = [];
      int totalCount = 0;

      for (final album in albums) {
        final int albumCount = await album.assetCountAsync;
        totalCount += albumCount;

        final List<AssetEntity> albumPhotos = await album.getAssetListPaged(
          page: 0,
          size: albumCount > 100 ? 100 : albumCount,
        );
        allPhotos.addAll(albumPhotos);
      }

      setState(() {
        _totalPhotos = totalCount;
        _allPhotos = allPhotos.take(200).toList();
        _loadingGallery = false;
        _importing = true;
        _importedCount = 0;
      });

      await _importAllPhotos();
    } catch (e) {
      debugPrint('Error loading gallery: $e');
      setState(() => _loadingGallery = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
      }
    }
  }

  Future<void> _importAllPhotos() async {
    if (_allPhotos.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('ไม่พบรูปภาพในแกลเลอรี่')));
      return;
    }

    final bloc = context.read<JournalBloc>();

    for (int i = 0; i < _allPhotos.length; i++) {
      final photo = _allPhotos[i];

      try {
        final file = await photo.file;
        if (file == null) continue;

        final imagePath = file.path;

        final aiRepo = context.read<AIRepository>();
        final result = await aiRepo.autoAnalyzeImage(imagePath);

        final analysisResult = result.fold(
          (failure) => {
            'title': 'รูปภาพ ${_importedCount + 1}',
            'extractedText': 'บันทึกจากรูปภาพ',
            'summary': '',
            'tags': ['imported', 'gallery', 'auto'],
          },
          (analysis) => analysis,
        );

        final journal = Journal(
          id: DateTime.now().millisecondsSinceEpoch.toString() + photo.id,
          title: analysisResult['title'] ?? 'รูปภาพ ${_importedCount + 1}',
          content: analysisResult['extractedText'] ?? 'บันทึกจากรูปภาพ',
          summary: analysisResult['summary'] ?? '',
          imagePath: imagePath,
          createdAt: photo.createDateTime ?? DateTime.now(),
          updatedAt: DateTime.now(),
          tags: analysisResult['tags'] != null
              ? (analysisResult['tags'] as List<dynamic>).cast<String>()
              : ['imported', 'gallery', 'auto'],
          isOffline: true,
        );

        bloc.add(CreateJournal(journal));

        setState(() {
          _importedCount++;
        });

        await Future.delayed(const Duration(milliseconds: 300));
      } catch (e) {
        debugPrint('Error importing photo ${photo.id}: $e');
      }
    }

    setState(() {
      _importing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('นำเข้า $_importedCount รูปภาพเรียบร้อยแล้ว'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    }
  }

  Future<void> _pickMultipleImages() async {
    final List<XFile> images = await _picker.pickMultiImage(imageQuality: 80);

    if (images.isNotEmpty) {
      setState(() {
        _selectedImages = images;
      });
    }
  }

  void _toggleImageSelection(XFile image) {
    setState(() {
      if (_selectedImages.contains(image)) {
        _selectedImages.remove(image);
      } else {
        _selectedImages.add(image);
      }
    });
  }

  Future<void> _importSelectedPhotos() async {
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาเลือกรูปภาพอย่างน้อย 1 รูป')),
      );
      return;
    }

    setState(() {
      _importing = true;
      _importedCount = 0;
    });

    final bloc = context.read<JournalBloc>();

    for (final image in _selectedImages) {
      try {
        final imagePath = image.path;

        final aiRepo = context.read<AIRepository>();
        final result = await aiRepo.autoAnalyzeImage(imagePath);

        final analysisResult = result.fold(
          (failure) => {
            'title': 'รูปภาพ ${_importedCount + 1}',
            'extractedText': 'บันทึกจากรูปภาพ',
            'summary': '',
            'tags': ['imported', 'gallery'],
          },
          (analysis) => analysis,
        );

        final journal = Journal(
          id: DateTime.now().millisecondsSinceEpoch.toString() + image.name,
          title: analysisResult['title'] ?? 'รูปภาพ ${_importedCount + 1}',
          content: analysisResult['extractedText'] ?? 'บันทึกจากรูปภาพ',
          summary: analysisResult['summary'] ?? '',
          imagePath: imagePath,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          tags: analysisResult['tags'] != null
              ? (analysisResult['tags'] as List<dynamic>).cast<String>()
              : ['imported', 'gallery', 'auto'],
          isOffline: true,
        );

        bloc.add(CreateJournal(journal));

        setState(() {
          _importedCount++;
        });

        await Future.delayed(const Duration(milliseconds: 200));
      } catch (e) {
        debugPrint('Error importing photo ${image.name}: $e');
      }
    }

    setState(() {
      _importing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('นำเข้า $_importedCount รูปภาพเรียบร้อยแล้ว'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                _isAutoImportMode
                    ? '🤖 Auto Import รูปภาพทั้งหมด'
                    : '📸 เลือกรูปภาพ',
              ),
            );
          },
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: AnimatedBuilder(
        animation: _slideAnimation,
        builder: (context, child) {
          return SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(opacity: _fadeAnimation, child: _buildBody()),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    return _loadingGallery
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: const CircularProgressIndicator(
                        color: Colors.deepPurple,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  _totalPhotos > 0
                      ? 'กำลังโหลด $_totalPhotos รูปภาพ...'
                      : 'กำลังตรวจสอบหาอัลบั้มรูปภาพ...',
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        : _importing
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: const CircularProgressIndicator(
                        color: Colors.deepPurple,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'กำลังนำเข้ารูปภาพ...\n$_importedCount/$_totalPhotos',
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'AI กำลังวิเคราะห์รูปภาพ...',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          )
        : Center(
            child: Column(
              children: [
                if (!_isAutoImportMode) ...[
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _AnimatedButton(
                            onPressed: _pickMultipleImages,
                            icon: const Icon(Icons.photo_library),
                            label: const Text('เลือกรูปภาพ'),
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _AnimatedButton(
                            onPressed: _autoImportAllFromGallery,
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text('Auto Import All'),
                            color: Colors.deepPurple,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                Expanded(
                  child: _allPhotos.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.photo_library_outlined,
                                size: 64,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'ไม่พบรูปภาพในแกลเลอรี่',
                                style: TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(8.0),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                              ),
                          itemCount: _allPhotos.length,
                          itemBuilder: (context, index) {
                            final photo = _allPhotos[index];
                            final photoTitle = photo.title ?? '';
                            return _AnimatedPhotoItem(
                              photo: photo,
                              isSelected: _selectedImages.any(
                                (img) => img.path == photoTitle,
                              ),
                              onTap: () =>
                                  _toggleImageSelection(XFile(photoTitle)),
                            );
                          },
                        ),
                ),
                if (!_isAutoImportMode && _selectedImages.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: _AnimatedButton(
                        onPressed: _importing ? null : _importSelectedPhotos,
                        icon: _importing
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              )
                            : const Icon(Icons.save),
                        label: Text(
                          _importing
                              ? 'กำลังนำเข้า...'
                              : 'นำเข้า ${_selectedImages.length} รูปภาพ',
                        ),
                        color: Colors.green,
                      ),
                    ),
                  ),
              ],
            ),
          );
  }
}

class _AnimatedButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final Widget label;
  final Color color;

  const _AnimatedButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) => _controller.forward(),
            onTapUp: (_) => _controller.reverse(),
            onTapCancel: () => _controller.reverse(),
            child: ElevatedButton.icon(
              onPressed: widget.onPressed,
              icon: widget.icon,
              label: widget.label,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedPhotoItem extends StatefulWidget {
  final AssetEntity photo;
  final bool isSelected;
  final VoidCallback onTap;

  const _AnimatedPhotoItem({
    required this.photo,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_AnimatedPhotoItem> createState() => _AnimatedPhotoItemState();
}

class _AnimatedPhotoItemState extends State<_AnimatedPhotoItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File?>(
      future: widget.photo.file,
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: GestureDetector(
                onTapDown: (_) => _controller.forward(),
                onTapUp: (_) {
                  _controller.reverse();
                  widget.onTap();
                },
                onTapCancel: () => _controller.reverse(),
                child: Hero(
                  tag: file.path,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: widget.isSelected
                            ? Colors.deepPurple
                            : Colors.transparent,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(4),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.file(file, fit: BoxFit.cover),
                        ),
                        if (widget.isSelected)
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 200),
                            top: 8,
                            right: 8,
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.deepPurple,
                              size: 24,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
