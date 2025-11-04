import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service for translating text using LLM APIs
class TranslationService {
  final String apiKey;
  final String apiEndpoint;
  final String model;
  
  TranslationService({
    required this.apiKey,
    required this.apiEndpoint,
    this.model = 'gpt-4',
  });
  
  /// Translate English text to Chinese with semantic correction
  Future<String> translateText(String englishText, {
    Function(double)? onProgress,
  }) async {
    try {
      // Split text into manageable chunks (API token limits)
      final chunks = _splitTextIntoChunks(englishText, maxChunkSize: 2000);
      final translatedChunks = <String>[];
      
      for (int i = 0; i < chunks.length; i++) {
        final translatedChunk = await _translateChunk(chunks[i]);
        translatedChunks.add(translatedChunk);
        
        // Report progress
        if (onProgress != null) {
          onProgress((i + 1) / chunks.length);
        }
      }
      
      return translatedChunks.join('\n\n');
    } catch (e) {
      throw Exception('Translation failed: $e');
    }
  }
  
  /// Translate a single chunk of text
  Future<String> _translateChunk(String chunk) async {
    final prompt = '''
You are a professional English to Chinese translator specializing in technical and academic documents. 

Please translate the following English text to Chinese with these requirements:
1. Maintain professional and accurate terminology
2. Preserve the original meaning and context
3. Use natural Chinese expressions
4. Keep proper nouns and technical terms appropriately
5. Maintain formatting and paragraph structure

Text to translate:
$chunk

Provide only the Chinese translation, without explanations or notes.
''';

    final response = await http.post(
      Uri.parse(apiEndpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {
            'role': 'system',
            'content': 'You are a professional English to Chinese translator.',
          },
          {
            'role': 'user',
            'content': prompt,
          }
        ],
        'temperature': 0.3,
        'max_tokens': 4000,
      }),
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['choices'][0]['message']['content'].toString().trim();
    } else {
      throw Exception('API request failed: ${response.statusCode} - ${response.body}');
    }
  }
  
  /// Split text into chunks for processing
  List<String> _splitTextIntoChunks(String text, {int maxChunkSize = 2000}) {
    final chunks = <String>[];
    final paragraphs = text.split('\n\n');
    
    StringBuffer currentChunk = StringBuffer();
    
    for (final paragraph in paragraphs) {
      if (currentChunk.length + paragraph.length > maxChunkSize) {
        if (currentChunk.isNotEmpty) {
          chunks.add(currentChunk.toString());
          currentChunk.clear();
        }
        
        // If single paragraph is too long, split by sentences
        if (paragraph.length > maxChunkSize) {
          final sentences = paragraph.split('. ');
          for (final sentence in sentences) {
            if (currentChunk.length + sentence.length > maxChunkSize) {
              chunks.add(currentChunk.toString());
              currentChunk = StringBuffer(sentence);
            } else {
              currentChunk.write(sentence);
              if (!sentence.endsWith('.')) currentChunk.write('. ');
            }
          }
        } else {
          currentChunk.write(paragraph);
          currentChunk.write('\n\n');
        }
      } else {
        currentChunk.write(paragraph);
        currentChunk.write('\n\n');
      }
    }
    
    if (currentChunk.isNotEmpty) {
      chunks.add(currentChunk.toString());
    }
    
    return chunks;
  }
  
  /// Test API connection
  Future<bool> testConnection() async {
    try {
      final response = await http.post(
        Uri.parse(apiEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': model,
          'messages': [
            {'role': 'user', 'content': 'Hello'}
          ],
          'max_tokens': 10,
        }),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
