import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/journal/journal_bloc.dart';
import '../../bloc/journal/journal_event.dart';
import '../../bloc/journal/journal_state.dart';
import '../../l10n/app_localizations.dart';
import '../../../domain/entities/journal.dart';

class JournalDetailPage extends StatefulWidget {
  final Journal journal;

  const JournalDetailPage({super.key, required this.journal});

  @override
  State<JournalDetailPage> createState() => _JournalDetailPageState();
}

class _JournalDetailPageState extends State<JournalDetailPage>
    with TickerProviderStateMixin {
  late Journal _journal;
  bool _isEditing = false;
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _summaryController = TextEditingController();
  final _tagsController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _journal = widget.journal;
    _titleController.text = _journal.title;
    _contentController.text = _journal.content;
    _summaryController.text = _journal.summary;
    _tagsController.text = _journal.tags.join(', ');
    _setupAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _summaryController.dispose();
    _tagsController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing) {
        _titleController.text = _journal.title;
        _contentController.text = _journal.content;
        _summaryController.text = _journal.summary;
        _tagsController.text = _journal.tags.join(', ');
      }
    });
  }

  void _saveChanges() {
    final l10n = AppLocalizations.of(context);
    if (_formKey.currentState!.validate()) {
      final tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();

      final updatedJournal = _journal.copyWith(
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        summary: _summaryController.text.trim(),
        tags: tags,
        updatedAt: DateTime.now(),
      );

      context.read<JournalBloc>().add(UpdateJournal(updatedJournal));
      setState(() {
        _journal = updatedJournal;
        _isEditing = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.journalUpdated)));
    }
  }

  void _deleteJournal() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTitle),
        content: Text(l10n.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<JournalBloc>().add(DeleteJournal(_journal.id));
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<JournalBloc, JournalState>(
      listener: (context, state) {
        if (state is JournalError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _isEditing ? l10n.editJournal : l10n.journalDetail,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          actions: [
            if (_isEditing)
              TextButton(
                onPressed: _saveChanges,
                child: Text(
                  l10n.save,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              )
            else
              IconButton(
                onPressed: _toggleEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
            if (!_isEditing)
              IconButton(
                onPressed: _deleteJournal,
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
          ],
        ),
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: _isEditing ? _buildEditForm() : _buildDetailView(),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_journal.imagePath.isNotEmpty) _buildImageSection(),
        if (_journal.imagePath.isNotEmpty) const SizedBox(height: 24),
        _buildTitleSection(),
        const SizedBox(height: 24),
        _buildContentSection(),
        const SizedBox(height: 24),
        _buildSummarySection(),
        const SizedBox(height: 24),
        // Always show tags section - แก้ไขปัญหาแท็กไม่แสดง
        _buildTagsSection(),
        const SizedBox(height: 24),
        _buildMetadataSection(),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildEditForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_journal.imagePath.isNotEmpty) _buildImageSection(),
          const SizedBox(height: 16),
          _buildTitleField(),
          const SizedBox(height: 16),
          _buildContentField(),
          const SizedBox(height: 16),
          _buildSummaryField(),
          const SizedBox(height: 16),
          _buildTagsField(),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Hero(
      tag: 'journal_${_journal.id}',
      child: Container(
        width: double.infinity,
        height: 280,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.file(File(_journal.imagePath), fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Text(
      _journal.title,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.bold,
        height: 1.3,
      ),
    );
  }

  Widget _buildContentSection() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.content,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[500],
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _journal.content,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(height: 1.6, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.summarize_outlined, size: 16, color: Colors.blue[400]),
              const SizedBox(width: 8),
              Text(
                l10n.summary,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[400],
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _journal.summary,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.6,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagsSection() {
    final l10n = AppLocalizations.of(context);

    // Ensure tags are never empty - แก้ไขปัญหาแท็กไม่แสดง
    final tags = _journal.tags.isNotEmpty ? _journal.tags : ['general'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.tags,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[500],
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          // Force refresh UI - แก้ไขปัญหาแท็กไม่แสดง
          if (_isEditing) ...[
            Text(
              'กำลังรอบข้อมูล...',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _titleController.text = _journal.title;
                    _contentController.text = _journal.content;
                    _summaryController.text = _journal.summary;
                    _tagsController.text = _journal.tags.join(', ');
                    _isEditing = false;
                  });
                },
                child: Text(
                  'รีเฟรชข้อมูล',
                  style: TextStyle(color: Colors.blue, fontSize: 12),
                ),
              ),
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetadataSection() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Information',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[500],
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          _buildMetaRow(
            Icons.calendar_today_outlined,
            l10n.createdAt,
            _formatDate(_journal.createdAt),
          ),
          const SizedBox(height: 12),
          _buildMetaRow(
            Icons.update_outlined,
            l10n.updatedAt,
            _formatDate(_journal.updatedAt),
          ),
          const SizedBox(height: 12),
          _buildMetaRow(
            Icons.cloud_off_outlined,
            l10n.status,
            _journal.isOffline ? l10n.offline : l10n.synced,
            valueColor: _journal.isOffline ? Colors.orange : Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[400]),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: valueColor ?? Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildTitleField() {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: _titleController,
      decoration: InputDecoration(
        labelText: l10n.title,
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
            color: Theme.of(context).primaryColor,
            width: 2,
          ),
        ),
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
      controller: _contentController,
      decoration: InputDecoration(
        labelText: l10n.content,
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
            color: Theme.of(context).primaryColor,
            width: 2,
          ),
        ),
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

  Widget _buildSummaryField() {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: _summaryController,
      decoration: InputDecoration(
        labelText: l10n.summary,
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
            color: Theme.of(context).primaryColor,
            width: 2,
          ),
        ),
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
    return TextFormField(
      controller: _tagsController,
      decoration: InputDecoration(
        labelText: l10n.tags,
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
            color: Theme.of(context).primaryColor,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      style: const TextStyle(fontSize: 15),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
