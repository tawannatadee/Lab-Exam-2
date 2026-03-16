import 'package:flutter/material.dart';
import '../../domain/entities/journal.dart';
import '../pages/home/home_page.dart';
import '../pages/add_journal/add_journal_page.dart';
import '../pages/journal_detail/journal_detail_page.dart';
import '../pages/gallery/gallery_picker_page.dart';

class AppRouter {
  static const String home = '/';
  static const String addJournal = '/add-journal';
  static const String journalDetail = '/journal-detail';
  static const String galleryPicker = '/gallery-picker';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
          settings: settings,
        );
      case addJournal:
        return MaterialPageRoute(
          builder: (_) => const AddJournalPage(),
          settings: settings,
        );
      case galleryPicker:
        return MaterialPageRoute(
          builder: (_) => const GalleryPickerPage(),
          settings: settings,
        );
      case journalDetail:
        final args = settings.arguments;
        if (args is Journal) {
          return MaterialPageRoute(
            builder: (_) => JournalDetailPage(journal: args),
            settings: settings,
          );
        } else if (args is Map<String, dynamic> &&
            args.containsKey('journal')) {
          return MaterialPageRoute(
            builder: (_) => JournalDetailPage(journal: args['journal']),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
          settings: settings,
        );
    }
  }
}
