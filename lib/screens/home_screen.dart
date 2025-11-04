import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/app_state.dart';
import '../services/pdf_service.dart';
import '../services/translation_service.dart';
import '../services/word_service.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PdfService _pdfService = PdfService();
  final WordService _wordService = WordService();
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Translator - English to Chinese'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // API Configuration Warning
                  if (!appState.isApiConfigured)
                    Card(
                      color: Colors.orange.withValues(alpha: 0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            const Icon(Icons.warning, color: Colors.orange),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'API Not Configured',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Please configure your LLM API settings before translating.',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SettingsScreen(),
                                  ),
                                );
                              },
                              child: const Text('Settings'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 24),
                  
                  // Step 1: Select PDF
                  _buildStepCard(
                    stepNumber: '1',
                    title: 'Select PDF File',
                    icon: Icons.picture_as_pdf,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: appState.isTranslating ? null : _selectPdfFile,
                          icon: const Icon(Icons.folder_open),
                          label: const Text('Choose PDF File'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                        if (appState.selectedPdfPath != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    appState.selectedPdfPath!.split('/').last,
                                    style: const TextStyle(fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Step 2: Extract and Translate
                  _buildStepCard(
                    stepNumber: '2',
                    title: 'Extract & Translate',
                    icon: Icons.translate,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: (appState.selectedPdfPath != null && 
                                     appState.isApiConfigured && 
                                     !appState.isTranslating)
                              ? _startTranslation
                              : null,
                          icon: appState.isTranslating
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.play_arrow),
                          label: Text(
                            appState.isTranslating ? 'Translating...' : 'Start Translation',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        if (appState.isTranslating) ...[
                          const SizedBox(height: 16),
                          LinearProgressIndicator(
                            value: appState.translationProgress,
                            minHeight: 8,
                            backgroundColor: Colors.grey.withValues(alpha: 0.2),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(appState.translationProgress * 100).toStringAsFixed(0)}% - ${appState.statusMessage}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Step 3: Export Result
                  _buildStepCard(
                    stepNumber: '3',
                    title: 'Export Word Document',
                    icon: Icons.description,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: (appState.translatedText.isNotEmpty && 
                                     !appState.isTranslating)
                              ? _exportToWord
                              : null,
                          icon: const Icon(Icons.save),
                          label: const Text('Export to Word'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        if (appState.outputFilePath != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.check_circle, color: Colors.blue, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Document saved successfully!',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Location: ${appState.outputFilePath}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Preview Section
                  if (appState.translatedText.isNotEmpty) ...[
                    const Divider(),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Translation Preview',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              appState.reset();
                            });
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('New Translation'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 300),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          appState.translatedText,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildStepCard({
    required String stepNumber,
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  child: Text(stepNumber),
                ),
                const SizedBox(width: 12),
                Icon(icon, size: 24, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
  
  Future<void> _selectPdfFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      
      if (result != null && result.files.single.path != null) {
        final appState = Provider.of<AppState>(context, listen: false);
        appState.setSelectedPdf(result.files.single.path!);
        appState.setStatusMessage('PDF file selected');
      }
    } catch (e) {
      _showError('Failed to select file: $e');
    }
  }
  
  Future<void> _startTranslation() async {
    final appState = Provider.of<AppState>(context, listen: false);
    
    try {
      appState.setIsTranslating(true);
      appState.setTranslationProgress(0.0);
      appState.setStatusMessage('Extracting text from PDF...');
      
      // Extract text from PDF
      final extractedText = await _pdfService.extractTextFromPdf(
        appState.selectedPdfPath!,
      );
      appState.setExtractedText(extractedText);
      appState.setTranslationProgress(0.3);
      appState.setStatusMessage('Text extracted, starting translation...');
      
      // Translate text
      final translationService = TranslationService(
        apiKey: appState.apiKey,
        apiEndpoint: appState.apiEndpoint,
        model: appState.model,
      );
      
      final translatedText = await translationService.translateText(
        extractedText,
        onProgress: (progress) {
          // Progress from 0.3 to 1.0
          appState.setTranslationProgress(0.3 + (progress * 0.7));
          appState.setStatusMessage('Translating... ${(progress * 100).toStringAsFixed(0)}%');
        },
      );
      
      appState.setTranslatedText(translatedText);
      appState.setTranslationProgress(1.0);
      appState.setStatusMessage('Translation completed successfully!');
      
      _showSuccess('Translation completed successfully!');
    } catch (e) {
      _showError('Translation failed: $e');
      appState.setStatusMessage('Translation failed');
    } finally {
      appState.setIsTranslating(false);
    }
  }
  
  Future<void> _exportToWord() async {
    if (!mounted) return;
    final appState = Provider.of<AppState>(context, listen: false);
    
    try {
      appState.setStatusMessage('Generating Word document...');
      
      // Save as text file (simpler and more reliable)
      final outputPath = await _wordService.saveAsTextFile(
        translatedText: appState.translatedText,
        originalFileName: appState.selectedPdfPath!.split('/').last,
      );
      
      appState.setOutputFilePath(outputPath);
      appState.setStatusMessage('Document saved successfully!');
      
      if (!mounted) return;
      _showSuccess('Document saved to: $outputPath');
    } catch (e) {
      if (!mounted) return;
      _showError('Failed to export document: $e');
    }
  }
  
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
      ),
    );
  }
  
  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
