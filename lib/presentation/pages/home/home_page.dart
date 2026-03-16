import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../../main.dart';
import '../../bloc/journal/journal_bloc.dart';
import '../../bloc/journal/journal_event.dart';
import '../../bloc/journal/journal_state.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../../domain/entities/journal.dart';
import '../../routes/app_router.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin, RouteAware {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isGridView = false;
  String _sortBy = 'newest';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(
      () => _onSearchChanged(_searchController.text),
    );
    // Load journals when page opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<JournalBloc>().add(const LoadAllJournals());
      _checkAndAutoImport();
    });
  }

  Future<void> _checkAndAutoImport() async {
    // Add delay to ensure UI is ready
    await Future.delayed(const Duration(seconds: 1));

    final prefs = await SharedPreferences.getInstance();
    final hasAutoImported = prefs.getBool('auto_import_completed') ?? false;

    if (!hasAutoImported) {
      // Show dialog to ask user
      final bool shouldAutoImport =
          await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('🎉 ยินดีต้อนรับ!'),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ต้องการให้นำเข้ารูปภาพทั้งหมดจากแกลเลอรี่อัตโนมัติหรือไม่?',
                  ),
                  SizedBox(height: 12),
                  Text(
                    'ระบบจะวิเคราะห์รูปภาพด้วย AI และสร้างบันทึกอัตโนมัติพร้อม Tags, Summary และหมวดหมู่',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('ไม่ต้องการ'),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('นำเข้าทั้งหมด'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ) ??
          false;

      if (shouldAutoImport) {
        await prefs.setBool('auto_import_completed', true);
        _startAutoImport();
      }
    }
  }

  void _startAutoImport() {
    // Navigate to gallery picker with auto-import mode
    Navigator.pushNamed(
      context,
      AppRouter.galleryPicker,
      arguments: {'autoImport': true},
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribe to route observer
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _searchController.dispose();
    super.dispose();
  }

  // Called when returning from another page
  @override
  void didPopNext() {
    // Reload journals when coming back from add/edit page
    context.read<JournalBloc>().add(const LoadAllJournals());
  }

  @override
  void didPush() {}

  @override
  void didPop() {}

  @override
  void didPushNext() {}

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });

    if (query.isEmpty) {
      context.read<JournalBloc>().add(const LoadAllJournals());
    } else {
      context.read<JournalBloc>().add(SearchJournals(query));
    }
  }

  List<Journal> _sortJournals(List<Journal> journals) {
    switch (_sortBy) {
      case 'newest':
        return journals..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case 'oldest':
        return journals..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case 'title':
        return journals..sort((a, b) => a.title.compareTo(b.title));
      default:
        return journals;
    }
  }

  void _showSmartMenu() {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildQuickActionTile(
                      icon: Icons.add_photo_alternate_outlined,
                      title: l10n.addJournal,
                      subtitle: 'Create with image',
                      color: Colors.blue,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, AppRouter.addJournal);
                      },
                    ),
                    _buildQuickActionTile(
                      icon: Icons.auto_awesome,
                      title: 'Smart Import',
                      subtitle: 'Import photos from gallery',
                      color: Colors.pink,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, AppRouter.galleryPicker);
                      },
                    ),
                    _buildQuickActionTile(
                      icon: Icons.cloud_download,
                      title: 'Auto Import All',
                      subtitle: 'Import ALL photos automatically',
                      color: Colors.deepPurple,
                      onTap: () {
                        Navigator.pop(context);
                        _showAutoImportAllDialog();
                      },
                    ),
                    _buildQuickActionTile(
                      icon: Icons.text_fields,
                      title: 'Quick Note',
                      subtitle: 'Text only entry',
                      color: Colors.green,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, AppRouter.addJournal);
                      },
                    ),
                    _buildQuickActionTile(
                      icon: Icons.sort,
                      title: 'Sort & Filter',
                      subtitle: 'Organize your journals',
                      color: Colors.orange,
                      onTap: () {
                        Navigator.pop(context);
                        _showSortOptions();
                      },
                    ),
                    _buildQuickActionTile(
                      icon: Icons.language,
                      title: l10n.language,
                      subtitle: 'Change app language',
                      color: Colors.purple,
                      onTap: () {
                        Navigator.pop(context);
                        _showLanguageSelector(context);
                      },
                    ),
                    _buildQuickActionTile(
                      icon: Icons.palette_outlined,
                      title: 'Appearance',
                      subtitle: 'Theme settings',
                      color: Colors.teal,
                      onTap: () {
                        Navigator.pop(context);
                        _showThemeOptions();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey[600], fontSize: 12),
      ),
      onTap: onTap,
    );
  }

  void _showAutoImportAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('นำเข้ารูปภาพทั้งหมด?'),
        content: const Text(
          'ระบบจะนำเข้ารูปภาพทั้งหมดจากแกลเลอรี่และวิเคราะห์ด้วย AI อัตโนมัติ\n\nอาจใช้เวลาสักครู่หากมีรูปภาพจำนวนมาก',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _autoImportAllPhotos();
            },
            icon: const Icon(Icons.auto_awesome),
            label: const Text('นำเข้าทั้งหมด'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _autoImportAllPhotos() async {
    // Navigate to gallery picker with auto-import mode
    final result = await Navigator.pushNamed(
      context,
      AppRouter.galleryPicker,
      arguments: {'autoImport': true},
    );

    if (result == true && mounted) {
      // Refresh the journals list
      context.read<JournalBloc>().add(const LoadAllJournals());
    }
  }

  void _showSortOptions() {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort by', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _buildSortOption('newest', 'Newest First', Icons.arrow_downward),
            _buildSortOption('oldest', 'Oldest First', Icons.arrow_upward),
            _buildSortOption('title', 'Title A-Z', Icons.sort_by_alpha),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String value, String label, IconData icon) {
    final isSelected = _sortBy == value;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected
            ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
            : Colors.grey,
      ),
      title: Text(label),
      trailing: isSelected
          ? Icon(Icons.check, color: Theme.of(context).primaryColor)
          : null,
      onTap: () {
        setState(() => _sortBy = value);
        Navigator.pop(context);
      },
    );
  }

  void _showThemeOptions() {
    final themeProvider = context.read<ThemeProvider>();
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Theme', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.light_mode),
              title: const Text('Light'),
              trailing: themeProvider.themeMode == ThemeMode.light
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text('Dark'),
              trailing: themeProvider.themeMode == ThemeMode.dark
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_mode),
              title: const Text('System'),
              trailing: themeProvider.themeMode == ThemeMode.system
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.system);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Theme.of(context).colorScheme.surface,
            title: Text(
              l10n.appName,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 24,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
                onPressed: () => setState(() => _isGridView = !_isGridView),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: _showSmartMenu,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: BlocBuilder<JournalBloc, JournalState>(
              builder: (context, state) {
                if (state is JournalsLoaded || state is JournalsSearched) {
                  final journals = state is JournalsLoaded
                      ? state.journals
                      : (state as JournalsSearched).journals;
                  if (journals.isNotEmpty) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${journals.length} ${journals.length == 1 ? 'entry' : 'entries'}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (_searchQuery.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                              child: const Text('Clear'),
                            ),
                        ],
                      ),
                    );
                  }
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          BlocBuilder<JournalBloc, JournalState>(
            builder: (context, state) {
              if (state is JournalLoading) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              } else if (state is JournalsLoaded) {
                if (state.journals.isEmpty) {
                  return SliverFillRemaining(child: _buildEmptyState(context));
                }
                return _isGridView
                    ? _buildGridView(_sortJournals(state.journals))
                    : _buildListView(_sortJournals(state.journals));
              } else if (state is JournalsSearched) {
                if (state.journals.isEmpty) {
                  return SliverFillRemaining(
                    child: _buildNoResultsState(context),
                  );
                }
                return _isGridView
                    ? _buildGridView(_sortJournals(state.journals))
                    : _buildListView(_sortJournals(state.journals));
              } else if (state is JournalError) {
                return SliverFillRemaining(
                  child: _buildErrorState(context, state.message),
                );
              }
              return SliverFillRemaining(child: _buildEmptyState(context));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRouter.addJournal),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              Icons.book_outlined,
              size: 64,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.noJournals,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.createFirstJournal,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            l10n.noJournals,
            style: TextStyle(fontSize: 20, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
          const SizedBox(height: 16),
          Text(
            l10n.errorOccurred,
            style: TextStyle(fontSize: 20, color: Colors.red[600]),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(fontSize: 16, color: Colors.red[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<JournalBloc>().add(const LoadAllJournals());
            },
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<Journal> journals) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final journal = journals[index];
        return _buildJournalCard(journal, index);
      }, childCount: journals.length),
    );
  }

  Widget _buildGridView(List<Journal> journals) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildJournalGridCard(journals[index]),
          childCount: journals.length,
        ),
      ),
    );
  }

  Widget _buildJournalCard(Journal journal, int index) {
    return Hero(
      tag: 'journal_${journal.id}',
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
          child: InkWell(
            onTap: () => Navigator.pushNamed(
              context,
              AppRouter.journalDetail,
              arguments: journal,
            ),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (journal.imagePath.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(journal.imagePath),
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.3),
                            Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.1),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.image_outlined,
                        color: Theme.of(
                          context,
                        ).primaryColor.withValues(alpha: 0.5),
                      ),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          journal.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          journal.summary.isNotEmpty
                              ? journal.summary
                              : journal.content,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        // Add tags display - แก้ไขปัญหาแท็กไม่แสดง
                        if (journal.tags.isNotEmpty)
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: journal.tags.take(3).map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 12,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDate(journal.createdAt),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[400],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJournalGridCard(Journal journal) {
    return Hero(
      tag: 'journal_${journal.id}',
      child: Material(
        color: Colors.transparent,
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
          child: InkWell(
            onTap: () => Navigator.pushNamed(
              context,
              AppRouter.journalDetail,
              arguments: journal,
            ),
            borderRadius: BorderRadius.circular(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: journal.imagePath.isNotEmpty
                        ? Image.file(
                            File(journal.imagePath),
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(
                                    context,
                                  ).primaryColor.withOpacity(0.3),
                                  Theme.of(
                                    context,
                                  ).primaryColor.withOpacity(0.1),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 40,
                                color: Theme.of(
                                  context,
                                ).primaryColor.withOpacity(0.5),
                              ),
                            ),
                          ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          journal.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          journal.summary.isNotEmpty
                              ? journal.summary
                              : journal.content,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 11,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDate(journal.createdAt),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _showLanguageSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageProvider = context.read<LanguageProvider>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.language),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Text('🇹🇭', style: TextStyle(fontSize: 24)),
              title: Text(l10n.thai),
              trailing: languageProvider.isThai
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                languageProvider.setLocale(const Locale('th', 'TH'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Text('🇺🇸', style: TextStyle(fontSize: 24)),
              title: Text(l10n.english),
              trailing: languageProvider.isEnglish
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                languageProvider.setLocale(const Locale('en', 'US'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}

class JournalSearchDelegate extends SearchDelegate<String> {
  final JournalBloc journalBloc;

  JournalSearchDelegate(this.journalBloc);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty) {
      journalBloc.add(const LoadAllJournals());
    } else {
      journalBloc.add(SearchJournals(query));
    }

    return BlocBuilder<JournalBloc, JournalState>(
      builder: (context, state) {
        if (state is JournalLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is JournalsSearched) {
          return ListView.builder(
            itemCount: state.journals.length,
            itemBuilder: (context, index) {
              final journal = state.journals[index];
              return ListTile(
                title: Text(journal.title),
                subtitle: Text(journal.summary),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRouter.journalDetail,
                    arguments: {'journal': journal},
                  );
                },
              );
            },
          );
        }
        return Container();
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Container();
  }
}
