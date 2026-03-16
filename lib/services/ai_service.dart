import 'package:dio/dio.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';
import '../core/error/exceptions.dart';
import '../core/constants/app_constants.dart';

class AIService {
  final Dio dio;
  late final TextRecognizer textRecognizer;

  AIService(this.dio) {
    textRecognizer = GoogleMlKit.vision.textRecognizer();
  }

  // ML Kit Text Recognition
  Future<String> extractTextFromImage(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await textRecognizer.processImage(inputImage);

      // Filter out low confidence text
      final blocks = recognizedText.blocks.where((block) {
        return block.lines.any(
          (line) => line.elements.any(
            (element) =>
                (element.confidence ?? 0) >=
                (AppConstants.mlKitConfidenceThreshold / 100),
          ),
        );
      }).toList();

      final extractedText = blocks.map((block) => block.text).join('\n');

      if (extractedText.isEmpty) {
        throw MLKitException('No text found in image');
      }

      return extractedText;
    } catch (e) {
      // Fallback for emulator testing
      if (e.toString().contains('Failed to load') ||
          e.toString().contains('MLKit') ||
          e.toString().contains('emulator')) {
        return _getMockExtractedText();
      }
      throw MLKitException('Failed to extract text from image: $e');
    }
  }

  String _getMockExtractedText() {
    return 'นี่คือข้อความตัวอย่างที่แยกออกมาจากรูปภาพ ในแอปพลิเคชันจริง นี่จะเป็นข้อความที่ Google ML Kit จดจากรูปภาพที่คุณเลือก This is a sample text extracted from an image. In a real application, this would be actual text recognized by Google ML Kit.';
  }

  // Gemini API for text summarization
  Future<String> summarizeTextWithGemini(String text) async {
    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        return _getMockSummary(text);
      }

      final response = await dio.post(
        '${AppConstants.geminiApiUrl}?key=$apiKey',
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text':
                      '''Please summarize the following text in a concise and meaningful way. 
                  Focus on main points and key information. 
                  Provide the summary in the same language as the input text.
                  If the input is in Thai, respond in Thai. If in English, respond in English.
                  
                  Text to summarize:
                  $text''',
                },
              ],
            },
          ],
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200) {
        final candidates = response.data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            return parts[0]['text'] as String;
          }
        }
        throw ServerException('Invalid response format from Gemini API');
      } else {
        throw ServerException('Gemini API error: ${response.statusCode}');
      }
    } catch (e) {
      return _getMockSummary(text);
    }
  }

  String _getMockSummary(String text) {
    // Smart mock summary for testing - supports Thai and English
    if (text.isEmpty) return 'No content to summarize';

    final words = text.split(' ');
    if (words.length <= 10) {
      return text;
    }

    // Check if text contains Thai characters
    final hasThaiChars = RegExp(r'[ก-๙]').hasMatch(text);

    if (hasThaiChars) {
      // Thai summary
      final thaiWords = text
          .split(' ')
          .where((w) => w.length > 2)
          .take(12)
          .join(' ');
      return '$thaiWords... นี่คือสรุปเนื้อหาจากข้อความที่ป้อน';
    } else {
      // English summary
      final englishWords = words.take(15).join(' ');
      return '$englishWords... This is a summary of the provided text.';
    }
  }

  // OpenAI API for text summarization (alternative)
  Future<String> summarizeTextWithOpenAI(String text) async {
    try {
      final apiKey = dotenv.env['OPENAI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        throw ServerException('OpenAI API key not found');
      }

      final response = await dio.post(
        AppConstants.openAiApiUrl,
        data: {
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are a helpful assistant that summarizes text concisely and accurately.',
            },
            {
              'role': 'user',
              'content':
                  '''Please summarize the following text in a concise and meaningful way. 
              Focus on the main points and key information. 
              Provide the summary in a clear, readable format.
              
              Text to summarize:
              $text''',
            },
          ],
          'max_tokens': 500,
          'temperature': 0.7,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $apiKey',
          },
        ),
      );

      if (response.statusCode == 200) {
        final choices = response.data['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final message = choices[0]['message'];
          return message['content'] as String;
        }
        throw ServerException('Invalid response format from OpenAI API');
      } else {
        throw ServerException('OpenAI API error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw ServerException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to summarize text: $e');
    }
  }

  // Generate tags from content
  Future<List<String>> generateTags(String content) async {
    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        return _getMockTags(content);
      }

      final response = await dio.post(
        '${AppConstants.geminiApiUrl}?key=$apiKey',
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text':
                      '''Analyze the following text and generate 5-10 relevant tags.
                  Tags should be single words or short phrases, lowercase, and separated by commas.
                  Focus on key topics, themes, and important concepts.
                  
                  Text:
                  $content''',
                },
              ],
            },
          ],
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200) {
        final candidates = response.data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            final tagsText = parts[0]['text'] as String;
            return tagsText
                .split(',')
                .map((tag) => tag.trim().toLowerCase())
                .where((tag) => tag.isNotEmpty)
                .take(10)
                .toList();
          }
        }
        throw ServerException('Invalid response format');
      } else {
        throw ServerException('API error: ${response.statusCode}');
      }
    } catch (e) {
      return _getMockTags(content);
    }
  }

  List<String> _getMockTags(String content) {
    // Extract actual keywords from content
    if (content.isEmpty) {
      debugPrint('Content is empty, returning default tags');
      return ['general', 'note', 'diary'];
    }

    // Clean and split content into words
    final cleanContent = content
        .toLowerCase()
        .replaceAll(RegExp(r'[^\u0E00-\u0E7Fa-zA-Z0-9\s]'), ' ')
        .trim();

    // Check if content contains Thai characters
    final hasThaiChars = RegExp(r'[ก-๙]').hasMatch(content);

    if (hasThaiChars) {
      // Extract Thai words (split by spaces and common separators)
      final words = cleanContent
          .split(RegExp(r'\s+'))
          .where((word) => word.length >= 2)
          .where((word) => !_isCommonThaiStopWord(word))
          .toList();

      // Count word frequency
      final wordCount = <String, int>{};
      for (final word in words) {
        wordCount[word] = (wordCount[word] ?? 0) + 1;
      }

      // Sort by frequency and take top words
      final sortedWords = wordCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Get unique tags (max 5)
      final tags = sortedWords.map((e) => e.key).take(5).toList();

      // If not enough tags, add some defaults
      if (tags.length < 3) {
        tags.addAll(['บันทึก', 'โน้ต', 'ไดอารี่']);
      }

      final finalTags = tags.take(5).toList();
      debugPrint('Generated Thai tags: $finalTags');
      return finalTags;
    } else {
      // Extract English words
      final words = cleanContent
          .split(RegExp(r'\s+'))
          .where((word) => word.length >= 3)
          .where((word) => !_isCommonEnglishStopWord(word))
          .toList();

      // Count word frequency
      final wordCount = <String, int>{};
      for (final word in words) {
        wordCount[word] = (wordCount[word] ?? 0) + 1;
      }

      // Sort by frequency and take top words
      final sortedWords = wordCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Get unique tags (max 5)
      final tags = sortedWords.map((e) => e.key).take(5).toList();

      // If not enough tags, add some defaults
      if (tags.length < 3) {
        tags.addAll(['journal', 'notes', 'diary']);
      }

      final finalTags = tags.take(5).toList();
      debugPrint('Generated English tags: $finalTags');
      return finalTags;
    }
  }

  bool _isCommonThaiStopWord(String word) {
    final stopWords = [
      'ใน',
      'ที่',
      'ของ',
      'และ',
      'กับ',
      'หรือ',
      'เป็น',
      'มี',
      'ได้',
      'จะ',
      'ให้',
      'ว่า',
      'อยู่',
      'ไป',
      'มา',
      'จาก',
      'นี้',
      'นั้น',
      'แล้ว',
      'แต่',
      'ถ้า',
      'เมื่อ',
      'เพราะ',
      'เพื่อ',
      'กว่า',
      'ตอน',
      'ต้อง',
      'อย่าง',
      'ก็',
      'คือ',
      'หรือ',
      'ยัง',
      'ไม่',
      'แค่',
      'ทั้ง',
      'ทุก',
      'บาง',
      'ตาม',
      'โดย',
      'ผม',
      'ฉัน',
      'ดิฉัน',
      'หนู',
      'เธอ',
      'คุณ',
      'เขา',
      'เรา',
      'พวกเขา',
      'มัน',
      'วัน',
      'เวลา',
      'ตอน',
      'ช่วง',
      'ปี',
      'เดือน',
      'สัปดาห์',
      'นาที',
      'วินาที',
    ];
    return stopWords.contains(word);
  }

  bool _isCommonEnglishStopWord(String word) {
    final stopWords = [
      'the',
      'a',
      'an',
      'and',
      'or',
      'but',
      'in',
      'on',
      'at',
      'to',
      'for',
      'of',
      'with',
      'by',
      'from',
      'up',
      'about',
      'into',
      'through',
      'during',
      'before',
      'after',
      'above',
      'below',
      'between',
      'among',
      'is',
      'are',
      'was',
      'were',
      'be',
      'been',
      'being',
      'have',
      'has',
      'had',
      'do',
      'does',
      'did',
      'will',
      'would',
      'could',
      'should',
      'may',
      'might',
      'can',
      'this',
      'that',
      'these',
      'those',
      'i',
      'you',
      'he',
      'she',
      'it',
      'we',
      'they',
      'my',
      'your',
      'his',
      'her',
      'its',
      'our',
      'their',
    ];
    return stopWords.contains(word);
  }

  // Auto-analyze image: extract text, generate summary, tags, and category
  Future<Map<String, dynamic>> autoAnalyzeImage(String imagePath) async {
    try {
      // Step 1: Extract text from image
      final extractedText = await extractTextFromImage(imagePath);

      // Step 2: Generate all AI features from the extracted text
      final analysis = await autoAnalyzeContent(extractedText);

      return {
        'extractedText': extractedText,
        'summary': analysis['summary'],
        'tags': analysis['tags'],
        'category': analysis['category'],
        'title': analysis['title'],
      };
    } catch (e) {
      // Return mock data for testing
      return _getMockImageAnalysis();
    }
  }

  // Auto-analyze content: generate summary, tags, category, and suggested title
  Future<Map<String, dynamic>> autoAnalyzeContent(String content) async {
    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        return _getMockContentAnalysis(content);
      }

      final response = await dio.post(
        '${AppConstants.geminiApiUrl}?key=$apiKey',
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text': '''Analyze the following text and provide:
1. A concise summary (2-3 sentences)
2. 5-8 relevant tags (comma-separated, lowercase)
3. A category from: [work, personal, travel, food, shopping, ideas, health, finance, education, entertainment, other]
4. A suggested short title (3-7 words)

Format your response EXACTLY like this:
SUMMARY: [summary text]
TAGS: [tag1, tag2, tag3, tag4, tag5]
CATEGORY: [category]
TITLE: [suggested title]

Text to analyze:
$content''',
                },
              ],
            },
          ],
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200) {
        final candidates = response.data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            final responseText = parts[0]['text'] as String;
            return _parseAIAnalysisResponse(responseText, content);
          }
        }
      }
      throw ServerException('Invalid response from Gemini API');
    } catch (e) {
      return _getMockContentAnalysis(content);
    }
  }

  Map<String, dynamic> _parseAIAnalysisResponse(
    String responseText,
    String originalContent,
  ) {
    String summary = '';
    List<String> tags = [];
    String category = 'other';
    String title = '';

    final lines = responseText.split('\n');
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('SUMMARY:')) {
        summary = trimmed.replaceFirst('SUMMARY:', '').trim();
      } else if (trimmed.startsWith('TAGS:')) {
        final tagsText = trimmed.replaceFirst('TAGS:', '').trim();
        tags = tagsText
            .split(',')
            .map((t) => t.trim().toLowerCase())
            .where((t) => t.isNotEmpty)
            .take(8)
            .toList();
      } else if (trimmed.startsWith('CATEGORY:')) {
        category = trimmed.replaceFirst('CATEGORY:', '').trim().toLowerCase();
      } else if (trimmed.startsWith('TITLE:')) {
        title = trimmed.replaceFirst('TITLE:', '').trim();
      }
    }

    // Fallbacks - แก้ไขปัญหาแท็กหายไป
    if (summary.isEmpty) summary = _getMockSummary(originalContent);
    if (tags.isEmpty) {
      tags = _getMockTags(originalContent);
      debugPrint('AI Tags were empty, using mock tags: $tags');
    }
    if (category.isEmpty)
      category = _detectCategoryFromContent(originalContent);
    if (title.isEmpty) title = _generateTitleFromContent(originalContent);

    debugPrint('Final tags: $tags');

    return {
      'summary': summary,
      'tags': tags,
      'category': category,
      'title': title,
    };
  }

  Map<String, dynamic> _getMockImageAnalysis() {
    return {
      'extractedText':
          'นี่คือข้อความจากรูปภาพที่ AI วิเคราะห์ได้ ระบบได้อ่านและสรุปเนื้อหาโดยอัตโนมัติ',
      'summary': 'เนื้อหาจากรูปภาพถูกวิเคราะห์และสรุปโดย AI อัตโนมัติ',
      'tags': ['ai', 'image', 'analysis', 'automatic', 'summary'],
      'category': 'other',
      'title': 'วิเคราะห์รูปภาพอัตโนมัติ',
    };
  }

  Map<String, dynamic> _getMockContentAnalysis(String content) {
    final hasThai = RegExp(r'[ก-๙]').hasMatch(content);

    if (hasThai) {
      return {
        'summary': _getMockSummary(content),
        'tags': _getMockTags(content),
        'category': _detectCategoryFromContent(content),
        'title': _generateTitleFromContent(content),
      };
    } else {
      return {
        'summary': _getMockSummary(content),
        'tags': _getMockTags(content),
        'category': _detectCategoryFromContent(content),
        'title': _generateTitleFromContent(content),
      };
    }
  }

  String _detectCategoryFromContent(String content) {
    final lowerContent = content.toLowerCase();

    // Category keywords
    final categories = {
      'work': [
        'work',
        'job',
        'office',
        'meeting',
        'project',
        'business',
        'งาน',
        'ออฟฟิศ',
        'ประชุม',
        'โปรเจค',
      ],
      'personal': [
        'personal',
        'family',
        'home',
        'life',
        'ส่วนตัว',
        'ครอบครัว',
        'บ้าน',
        'ชีวิต',
      ],
      'travel': [
        'travel',
        'trip',
        'vacation',
        'hotel',
        'flight',
        'เที่ยว',
        'ทริป',
        'พักผ่อน',
        'โรงแรม',
        'เดินทาง',
      ],
      'food': [
        'food',
        'restaurant',
        'cooking',
        'recipe',
        'meal',
        'อาหาร',
        'ร้านอาหาร',
        'ทำอาหาร',
        'สูตร',
      ],
      'shopping': [
        'shopping',
        'buy',
        'purchase',
        'store',
        'shop',
        'shopping',
        'ซื้อ',
        'ช้อปปิ้ง',
        'ร้านค้า',
      ],
      'ideas': [
        'idea',
        'concept',
        'brainstorm',
        'creative',
        'ไอเดีย',
        'ความคิด',
        'สร้างสรรค์',
      ],
      'health': [
        'health',
        'medical',
        'doctor',
        'exercise',
        'fitness',
        'สุขภาพ',
        'หมอ',
        'แพทย์',
        'ออกกำลังกาย',
      ],
      'finance': [
        'money',
        'finance',
        'budget',
        'expense',
        'income',
        'เงิน',
        'การเงิน',
        'งบประมาณ',
        'รายรับ',
        'รายจ่าย',
      ],
      'education': [
        'study',
        'learn',
        'education',
        'school',
        'course',
        'เรียน',
        'การศึกษา',
        'โรงเรียน',
        'คอร์ส',
      ],
      'entertainment': [
        'movie',
        'music',
        'game',
        'fun',
        'entertainment',
        'หนัง',
        'เพลง',
        'เกม',
        'บันเทิง',
      ],
    };

    for (final entry in categories.entries) {
      for (final keyword in entry.value) {
        if (lowerContent.contains(keyword)) {
          return entry.key;
        }
      }
    }

    return 'other';
  }

  String _generateTitleFromContent(String content) {
    final hasThai = RegExp(r'[ก-๙]').hasMatch(content);
    final words = content.split(RegExp(r'\s+'));

    if (hasThai) {
      final thaiWords = words.where((w) => w.length >= 2).take(5).join(' ');
      return thaiWords.isNotEmpty ? thaiWords : 'บันทึกใหม่';
    } else {
      final englishWords = words.where((w) => w.length >= 3).take(6).join(' ');
      return englishWords.isNotEmpty ? englishWords : 'New Journal';
    }
  }

  // Analyze image content directly (visual analysis)
  Future<Map<String, dynamic>> analyzeImageVisual(String imagePath) async {
    // This would use Gemini's vision capabilities in production
    // For now, we extract text and analyze that
    return autoAnalyzeImage(imagePath);
  }

  void dispose() {
    textRecognizer.close();
  }
}
