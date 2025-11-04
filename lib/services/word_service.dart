import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Service for generating Word documents
class WordService {
  /// Generate a Word document from translated text
  Future<String> generateWordDocument({
    required String originalText,
    required String translatedText,
    required String originalFileName,
  }) async {
    try {
      // For now, use the text file approach as it's more reliable
      return await saveAsTextFile(
        translatedText: translatedText,
        originalFileName: originalFileName,
      );
    } catch (e) {
      throw Exception('Failed to generate Word document: $e');
    }
  }
  

  
  /// Generate Word document with simple text formatting (alternative approach)
  Future<String> generateSimpleWordDocument({
    required String translatedText,
    required String originalFileName,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${path.basenameWithoutExtension(originalFileName)}_translated_$timestamp.docx';
      final filePath = path.join(directory.path, fileName);
      
      // Create a minimal DOCX structure
      final content = _createMinimalDocx(translatedText, originalFileName);
      
      final file = File(filePath);
      await file.writeAsBytes(content);
      
      return filePath;
    } catch (e) {
      throw Exception('Failed to generate Word document: $e');
    }
  }
  
  /// Create minimal DOCX file structure
  List<int> _createMinimalDocx(String content, String originalFileName) {
    // This creates a very basic DOCX structure
    // DOCX is essentially a ZIP file with XML files
    
    final header = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>
    <w:p>
      <w:pPr>
        <w:pStyle w:val="Heading1"/>
      </w:pPr>
      <w:r>
        <w:t>Translation Result</w:t>
      </w:r>
    </w:p>
    <w:p>
      <w:r>
        <w:t>Original File: $originalFileName</w:t>
      </w:r>
    </w:p>
    <w:p>
      <w:r>
        <w:t></w:t>
      </w:r>
    </w:p>
''';

    final footer = '''
  </w:body>
</w:document>''';

    // Split content into paragraphs and wrap in XML
    final paragraphs = content.split('\n\n').map((para) {
      final escaped = para
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;');
      return '''
    <w:p>
      <w:r>
        <w:t xml:space="preserve">$escaped</w:t>
      </w:r>
    </w:p>''';
    }).join('\n');

    final xmlContent = header + paragraphs + footer;
    
    // For a real DOCX, you would need to create a proper ZIP structure
    // with [Content_Types].xml, _rels/.rels, word/document.xml, etc.
    // This is simplified for demonstration
    
    return xmlContent.codeUnits;
  }
  
  /// Save translated text as plain text file (fallback option)
  Future<String> saveAsTextFile({
    required String translatedText,
    required String originalFileName,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${path.basenameWithoutExtension(originalFileName)}_translated_$timestamp.txt';
      final filePath = path.join(directory.path, fileName);
      
      final file = File(filePath);
      await file.writeAsString(translatedText);
      
      return filePath;
    } catch (e) {
      throw Exception('Failed to save text file: $e');
    }
  }
}
