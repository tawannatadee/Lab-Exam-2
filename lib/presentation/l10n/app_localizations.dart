import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);
  
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }
  
  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
  
  static final Map<String, Map<String, String>> _localizedValues = {
    'th': {
      // App
      'app_name': 'Smart Vision Journal',
      'app_title': 'สมุดบันทึกอัจฉริยะ',
      
      // Navigation
      'home': 'หน้าหลัก',
      'add_journal': 'เพิ่มบันทึก',
      'edit_journal': 'แก้ไขบันทึก',
      'journal_detail': 'รายละเอียด',
      
      // Actions
      'save': 'บันทึก',
      'cancel': 'ยกเลิก',
      'delete': 'ลบ',
      'edit': 'แก้ไข',
      'search': 'ค้นหา',
      'close': 'ปิด',
      'confirm': 'ยืนยัน',
      'retry': 'ลองใหม่',
      
      // Form Fields
      'title': 'หัวข้อ',
      'content': 'เนื้อหา',
      'summary': 'สรุป',
      'tags': 'แท็ก',
      'image': 'รูปภาพ',
      'optional': 'ไม่บังคับ',
      
      // Placeholders
      'enter_title': 'กรุณากรอกหัวข้อ',
      'enter_content': 'กรุณากรอกเนื้อหา',
      'enter_summary': 'กรอกสรุป (ไม่บังคับ)',
      'enter_tags': 'กรอกแท็กคั่นด้วยลูกน้ำ',
      'search_hint': 'ค้นหาบันทึก...',
      
      // AI Features
      'extract_text': 'แยกข้อความ',
      'summarize': 'สรุปด้วย AI',
      'generate_tags': 'สร้างแท็กอัตโนมัติ',
      'choose_image': 'เลือกรูปภาพ',
      'processing': 'กำลังประมวลผล...',
      
      // Messages
      'journal_created': 'สร้างบันทึกสำเร็จ',
      'journal_updated': 'อัปเดตบันทึกสำเร็จ',
      'journal_deleted': 'ลบบันทึกสำเร็จ',
      'error_occurred': 'เกิดข้อผิดพลาด',
      'no_journals': 'ยังไม่มีบันทึก',
      'create_first_journal': 'สร้างบันทึกแรกของคุณ',
      'loading': 'กำลังโหลด...',
      'saving': 'กำลังบันทึก...',
      
      // Delete Dialog
      'delete_title': 'ลบบันทึก',
      'delete_confirm': 'คุณแน่ใจหรือไม่ที่จะลบบันทึกนี้?',
      
      // Information
      'created_at': 'สร้างเมื่อ',
      'updated_at': 'อัปเดตเมื่อ',
      'status': 'สถานะ',
      'offline': 'ออฟไลน์',
      'synced': 'ซิงค์แล้ว',
      
      // Theme
      'light_mode': 'โหมดสว่าง',
      'dark_mode': 'โหมดมืด',
      'auto_mode': 'โหมดอัตโนมัติ',
      
      // Language
      'language': 'ภาษา',
      'thai': 'ไทย',
      'english': 'English',
    },
    'en': {
      // App
      'app_name': 'Smart Vision Journal',
      'app_title': 'Smart Vision Journal',
      
      // Navigation
      'home': 'Home',
      'add_journal': 'Add Journal',
      'edit_journal': 'Edit Journal',
      'journal_detail': 'Journal Detail',
      
      // Actions
      'save': 'Save',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'edit': 'Edit',
      'search': 'Search',
      'close': 'Close',
      'confirm': 'Confirm',
      'retry': 'Retry',
      
      // Form Fields
      'title': 'Title',
      'content': 'Content',
      'summary': 'Summary',
      'tags': 'Tags',
      'image': 'Image',
      'optional': 'Optional',
      
      // Placeholders
      'enter_title': 'Please enter a title',
      'enter_content': 'Please enter content',
      'enter_summary': 'Enter summary (optional)',
      'enter_tags': 'Enter tags separated by commas',
      'search_hint': 'Search journals...',
      
      // AI Features
      'extract_text': 'Extract Text',
      'summarize': 'Summarize with AI',
      'generate_tags': 'Generate Tags',
      'choose_image': 'Choose Image',
      'processing': 'Processing...',
      
      // Messages
      'journal_created': 'Journal created successfully',
      'journal_updated': 'Journal updated successfully',
      'journal_deleted': 'Journal deleted successfully',
      'error_occurred': 'An error occurred',
      'no_journals': 'No journals yet',
      'create_first_journal': 'Create your first journal',
      'loading': 'Loading...',
      'saving': 'Saving...',
      
      // Delete Dialog
      'delete_title': 'Delete Journal',
      'delete_confirm': 'Are you sure you want to delete this journal?',
      
      // Information
      'created_at': 'Created at',
      'updated_at': 'Updated at',
      'status': 'Status',
      'offline': 'Offline',
      'synced': 'Synced',
      
      // Theme
      'light_mode': 'Light Mode',
      'dark_mode': 'Dark Mode',
      'auto_mode': 'Auto Mode',
      
      // Language
      'language': 'Language',
      'thai': 'ไทย',
      'english': 'English',
    },
  };
  
  String translate(String key) {
    final languageCode = locale.languageCode;
    return _localizedValues[languageCode]?[key] ?? 
           _localizedValues['en']?[key] ?? 
           key;
  }
  
  // Convenience getters
  String get appName => translate('app_name');
  String get appTitle => translate('app_title');
  String get home => translate('home');
  String get addJournal => translate('add_journal');
  String get editJournal => translate('edit_journal');
  String get journalDetail => translate('journal_detail');
  String get save => translate('save');
  String get cancel => translate('cancel');
  String get delete => translate('delete');
  String get edit => translate('edit');
  String get search => translate('search');
  String get close => translate('close');
  String get confirm => translate('confirm');
  String get retry => translate('retry');
  String get title => translate('title');
  String get content => translate('content');
  String get summary => translate('summary');
  String get tags => translate('tags');
  String get image => translate('image');
  String get optional => translate('optional');
  String get enterTitle => translate('enter_title');
  String get enterContent => translate('enter_content');
  String get enterSummary => translate('enter_summary');
  String get enterTags => translate('enter_tags');
  String get searchHint => translate('search_hint');
  String get extractText => translate('extract_text');
  String get summarize => translate('summarize');
  String get generateTags => translate('generate_tags');
  String get chooseImage => translate('choose_image');
  String get processing => translate('processing');
  String get journalCreated => translate('journal_created');
  String get journalUpdated => translate('journal_updated');
  String get journalDeleted => translate('journal_deleted');
  String get errorOccurred => translate('error_occurred');
  String get noJournals => translate('no_journals');
  String get createFirstJournal => translate('create_first_journal');
  String get loading => translate('loading');
  String get saving => translate('saving');
  String get deleteTitle => translate('delete_title');
  String get deleteConfirm => translate('delete_confirm');
  String get createdAt => translate('created_at');
  String get updatedAt => translate('updated_at');
  String get status => translate('status');
  String get offline => translate('offline');
  String get synced => translate('synced');
  String get lightMode => translate('light_mode');
  String get darkMode => translate('dark_mode');
  String get autoMode => translate('auto_mode');
  String get language => translate('language');
  String get thai => translate('thai');
  String get english => translate('english');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) {
    return ['th', 'en'].contains(locale.languageCode);
  }
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }
  
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
