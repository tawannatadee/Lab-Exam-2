import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../bloc/journal/journal_bloc.dart';
import '../../bloc/journal/journal_event.dart';
import '../../bloc/journal/journal_state.dart';
import '../../l10n/app_localizations.dart';
import '../../../domain/entities/journal.dart';
import '../../../core/constants/app_constants.dart';

class AddJournalPage extends StatefulWidget {
  const AddJournalPage({super.key});

  @override
  State<AddJournalPage> createState() => _AddJournalPageState();
}

class _AddJournalPageState extends State<AddJournalPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _summaryController = TextEditingController();
  final _tagsController = TextEditingController();

  String _imagePath = '';
  String _category = 'other';
  bool _isExtractingText = false;
  bool _isSummarizing = false;
  bool _isGeneratingTags = false;
  bool _isAutoAnalyzing = false;
  bool _isSaving = false;
  List<String> _generatedTags = [];

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: AppConstants.mediumAnimation,
      vsync: this,
    );
    _slideController = AnimationController(
      duration: AppConstants.shortAnimation,
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _summaryController.dispose();
    _tagsController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _imagePath = image.path;
      });
      _slideController.forward();
    }
  }

  Future<void> _extractTextFromImage() async {
    if (_imagePath.isEmpty) return;

    setState(() {
      _isExtractingText = true;
    });

    context.read<JournalBloc>().add(ExtractTextFromImage(_imagePath));
  }

  Future<void> _summarizeText() async {
    if (_contentController.text.isEmpty) return;

    setState(() {
      _isSummarizing = true;
    });

    context.read<JournalBloc>().add(SummarizeText(_contentController.text));
  }

  Future<void> _generateTags() async {
    if (_contentController.text.isEmpty) return;

    setState(() {
      _isGeneratingTags = true;
    });

    context.read<JournalBloc>().add(GenerateTags(_contentController.text));
  }

  void _saveJournal() {
    if (_formKey.currentState!.validate()) {
      // Check if there's at least some content
      if (_titleController.text.trim().isEmpty &&
          _contentController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('กรุณากรอกหัวข้อหรือเนื้อหาอย่างน้อย 1 ช่อง'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Set saving state before sending event
      setState(() {
        _isSaving = true;
      });

      final journal = Journal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim().isEmpty
            ? 'บันทึกใหม่'
            : _titleController.text.trim(),
        content: _contentController.text.trim(),
        summary: _summaryController.text.trim(),
        imagePath: _imagePath,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        tags: _generatedTags.isNotEmpty ? _generatedTags : ['general'],
        isOffline: true,
      );

      // Add journal and let BlocListener handle navigation
      context.read<JournalBloc>().add(CreateJournal(journal));
    }
  }

  Future<void> _autoAnalyzeImage() async {
    if (_imagePath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาเลือกรูปภาพก่อน'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isAutoAnalyzing = true;
    });

    context.read<JournalBloc>().add(AutoAnalyzeImage(_imagePath));
  }

  Future<void> _autoAnalyzeContent() async {
    if (_contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณากรอกเนื้อหาก่อน'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isAutoAnalyzing = true;
    });

    context.read<JournalBloc>().add(
      AutoAnalyzeContent(_contentController.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JournalBloc, JournalState>(
      listener: (context, state) {
        if (state is TextExtracted) {
          setState(() {
            _contentController.text = state.extractedText;
            _isExtractingText = false;
          });
        } else if (state is TextSummarized) {
          setState(() {
            _summaryController.text = state.summary;
            _isSummarizing = false;
          });
        } else if (state is TagsGenerated) {
          setState(() {
            _generatedTags = state.tags;
            _tagsController.text = state.tags.join(', ');
            _isGeneratingTags = false;
          });
          debugPrint('Tags generated: ${state.tags}'); // Debug logging
        } else if (state is ImageAutoAnalyzed) {
          setState(() {
            _contentController.text = state.extractedText;
            _summaryController.text = state.summary;
            _generatedTags = state.tags;
            _tagsController.text = state.tags.join(', ');
            _category = state.category;
            if (_titleController.text.isEmpty) {
              _titleController.text = state.suggestedTitle;
            }
            _isAutoAnalyzing = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✨ AI วิเคราะห์รูปภาพเสร็จแล้ว! หมวดหมู่: ${state.category}',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        } else if (state is ContentAutoAnalyzed) {
          setState(() {
            _summaryController.text = state.summary;
            _generatedTags = state.tags;
            _tagsController.text = state.tags.join(', ');
            _category = state.category;
            if (_titleController.text.isEmpty) {
              _titleController.text = state.suggestedTitle;
            }
            _isAutoAnalyzing = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✨ AI วิเคราะห์เนื้อหาเสร็จแล้ว! หมวดหมู่: ${state.category}',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        } else if (state is JournalCreated) {
          // Success - show message and navigate back
          setState(() {
            _isSaving = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).journalCreated),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else if (state is JournalError) {
          setState(() {
            _isExtractingText = false;
            _isSummarizing = false;
            _isGeneratingTags = false;
            _isAutoAnalyzing = false;
            _isSaving = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        } else if (state is JournalLoading) {
          // Reset all loading states when loading starts
          setState(() {
            _isExtractingText = false;
            _isSummarizing = false;
            _isGeneratingTags = false;
            _isAutoAnalyzing = false;
            _isSaving = false;
          });
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            AppLocalizations.of(context).addJournal,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          actions: [
            TextButton(
              onPressed: _isSaving ? null : _saveJournal,
              child: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      AppLocalizations.of(context).save,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
            ),
          ],
        ),
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildImageSection(),
                  const SizedBox(height: 24),
                  _buildTitleField(),
                  const SizedBox(height: 20),
                  _buildContentField(),
                  const SizedBox(height: 24),
                  _buildAIActions(),
                  const SizedBox(height: 24),
                  _buildSummaryField(),
                  const SizedBox(height: 20),
                  _buildTagsField(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    final l10n = AppLocalizations.of(context);
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 220,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                color: Colors.grey[100],
              ),
              child: _imagePath.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      child: Image.file(File(_imagePath), fit: BoxFit.cover),
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).primaryColor.withAlpha(10),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 32,
                              color: Theme.of(
                                context,
                              ).primaryColor.withAlpha(10),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Tap to add image',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library, size: 18),
                      label: Text(l10n.chooseImage),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  if (_imagePath.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isExtractingText
                            ? null
                            : _extractTextFromImage,
                        icon: _isExtractingText
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.text_fields, size: 18),
                        label: Text(
                          _isExtractingText
                              ? l10n.processing
                              : l10n.extractText,
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      key: const Key('title_field'),
      controller: _titleController,
      decoration: InputDecoration(
        labelText: l10n.title,
        hintText: l10n.enterTitle,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Theme.of(context).primaryColor.withAlpha(10),
            width: 2,
          ),
        ),
        prefixIcon: const Icon(Icons.title_outlined),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return l10n.enterTitle;
        }
        return null;
      },
    );
  }

  Widget _buildContentField() {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      key: const Key('content_field'),
      controller: _contentController,
      decoration: InputDecoration(
        labelText: l10n.content,
        hintText: l10n.enterContent,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Theme.of(context).primaryColor.withAlpha(10),
            width: 2,
          ),
        ),
        prefixIcon: const Icon(Icons.description_outlined),
        alignLabelWithHint: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      style: const TextStyle(fontSize: 15, height: 1.5),
      maxLines: 8,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return l10n.enterContent;
        }
        return null;
      },
    );
  }

  Widget _buildAIActions() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AI Features',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              if (_category != 'other')
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(_category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getCategoryLabel(_category),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getCategoryColor(_category),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Auto AI Button (Full Width)
          _buildAIButton(
            icon: Icons.auto_awesome,
            label: _isAutoAnalyzing
                ? 'AI กำลังวิเคราะห์...'
                : '✨ Auto AI วิเคราะห์อัตโนมัติ',
            isLoading: _isAutoAnalyzing,
            color: Colors.purple,
            onTap: _imagePath.isNotEmpty
                ? _autoAnalyzeImage
                : _autoAnalyzeContent,
            isFullWidth: true,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildAIButton(
                  icon: Icons.summarize,
                  label: l10n.summarize,
                  isLoading: _isSummarizing,
                  color: Colors.blue,
                  onTap: _summarizeText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAIButton(
                  icon: Icons.tag,
                  label: l10n.generateTags,
                  isLoading: _isGeneratingTags,
                  color: Colors.green,
                  onTap: _generateTags,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    final colors = {
      'work': Colors.blue,
      'personal': Colors.pink,
      'travel': Colors.orange,
      'food': Colors.red,
      'shopping': Colors.teal,
      'ideas': Colors.purple,
      'health': Colors.green,
      'finance': Colors.amber,
      'education': Colors.indigo,
      'entertainment': Colors.cyan,
      'other': Colors.grey,
    };
    return colors[category] ?? Colors.grey;
  }

  String _getCategoryLabel(String category) {
    final labels = {
      'work': '💼 งาน',
      'personal': '👤 ส่วนตัว',
      'travel': '✈️ ท่องเที่ยว',
      'food': '🍽️ อาหาร',
      'shopping': '🛍️ ช้อปปิ้ง',
      'ideas': '💡 ไอเดีย',
      'health': '❤️ สุขภาพ',
      'finance': '💰 การเงิน',
      'education': '📚 การศึกษา',
      'entertainment': '🎬 บันเทิง',
      'other': '📄 อื่นๆ',
    };
    return labels[category] ?? '📄 อื่นๆ';
  }

  Widget _buildAIButton({
    required IconData icon,
    required String label,
    required bool isLoading,
    required Color color,
    required VoidCallback onTap,
    bool isFullWidth = false,
  }) {
    return Material(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: isFullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              isLoading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    )
                  : Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                isLoading ? '...' : label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryField() {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      key: const Key('summary_field'),
      controller: _summaryController,
      decoration: InputDecoration(
        labelText: '${l10n.summary} (${l10n.optional})',
        hintText: l10n.enterSummary,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Theme.of(context).primaryColor.withAlpha(10),
            width: 2,
          ),
        ),
        prefixIcon: const Icon(Icons.summarize_outlined),
        alignLabelWithHint: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      style: const TextStyle(fontSize: 15, height: 1.5),
      maxLines: 3,
    );
  }

  Widget _buildTagsField() {
    final l10n = AppLocalizations.of(context);
    debugPrint(
      'Building tags field, _generatedTags: $_generatedTags',
    ); // Debug logging

    // Ensure we always have some tags to display - แก้ไขปัญหาแท็กไม่แสดง
    final displayTags = _generatedTags.isNotEmpty
        ? _generatedTags
        : ['general'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          key: const Key('tags_field'),
          controller: _tagsController,
          decoration: InputDecoration(
            labelText: '${l10n.tags} (${l10n.optional})',
            hintText: l10n.enterTags,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: Theme.of(context).primaryColor.withAlpha(10),
                width: 2,
              ),
            ),
            prefixIcon: const Icon(Icons.tag_outlined),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          style: const TextStyle(fontSize: 15),
          onChanged: (value) {
            final tags = value
                .split(',')
                .map((tag) => tag.trim())
                .where((tag) => tag.isNotEmpty)
                .toList();
            setState(() {
              _generatedTags = tags;
            });
            debugPrint('Tags changed: $tags'); // Debug logging
          },
        ),
        const SizedBox(height: 8),
        // Always show tags section - แก้ไขปัญหาแท็กไม่แสดง
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayTags.length == 1 && displayTags.first == 'general'
                  ? 'แท็กเริ่มต้น (คลิกเพื่อแก้ไข):'
                  : 'แท็กที่สร้าง (${displayTags.length}):',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: displayTags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withAlpha(10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).primaryColor.withAlpha(10),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ],
    );
  }
}
