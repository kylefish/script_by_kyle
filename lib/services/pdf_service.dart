import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Service for extracting text from PDF files
class PdfService {
  /// Extract text from a PDF file
  Future<String> extractTextFromPdf(String filePath) async {
    try {
      // Load the PDF document
      final File file = File(filePath);
      final List<int> bytes = await file.readAsBytes();
      
      // Load the PDF document from bytes
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      
      // Extract text from all pages
      final StringBuffer extractedText = StringBuffer();
      
      for (int i = 0; i < document.pages.count; i++) {
        // Extract text from each page
        final PdfTextExtractor extractor = PdfTextExtractor(document);
        final String pageText = extractor.extractText(startPageIndex: i, endPageIndex: i);
        
        extractedText.writeln('--- Page ${i + 1} ---');
        extractedText.writeln(pageText);
        extractedText.writeln();
      }
      
      // Dispose the document
      document.dispose();
      
      return extractedText.toString();
    } catch (e) {
      throw Exception('Failed to extract text from PDF: $e');
    }
  }
  
  /// Get PDF document information
  Future<Map<String, dynamic>> getPdfInfo(String filePath) async {
    try {
      final File file = File(filePath);
      final List<int> bytes = await file.readAsBytes();
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      
      final info = {
        'pageCount': document.pages.count,
        'fileSize': bytes.length,
        'fileName': filePath.split('/').last,
      };
      
      document.dispose();
      return info;
    } catch (e) {
      throw Exception('Failed to get PDF info: $e');
    }
  }
}
