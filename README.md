# PDF Translator - English to Chinese Desktop Application

A professional Flutter desktop application for translating English PDF documents to Chinese using LLM-powered semantic correction.

![App Icon](assets/icons/app_icon.png)

## Features

✨ **Core Functionality**
- 📄 Extract text from PDF documents with multi-page support
- 🌐 Translate English to Chinese using LLM APIs (OpenAI, Claude, etc.)
- 📝 Export translated text to Word documents
- 💾 Save settings locally for convenience
- 🎨 Modern Material Design 3 UI with dark mode support

🔧 **Advanced Features**
- **Smart Text Chunking**: Automatically splits large documents into manageable chunks
- **Progress Tracking**: Real-time translation progress with status updates
- **API Testing**: Test your API connection before starting translation
- **Multiple API Support**: Compatible with OpenAI, Anthropic, and custom OpenAI-compatible APIs
- **Semantic Correction**: Deep semantic analysis and format adjustment using LLM

## Platform Support

- ✅ **Windows Desktop** (Primary target)
- ✅ **Web Preview** (For testing and demonstration)
- 🔄 **Linux Desktop** (Supported but untested)
- 🔄 **macOS Desktop** (Supported but untested)

## Prerequisites

### For Running
- Flutter 3.35.4 or later
- Dart 3.9.2 or later
- LLM API key (OpenAI, Anthropic, or compatible)

### For Development
- Flutter SDK installed
- IDE with Flutter support (VS Code, Android Studio, IntelliJ)
- Git for version control

## Installation & Setup

### 1. Clone the Repository
```bash
git clone <repository-url>
cd flutter_app
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Configure API Settings
1. Launch the application
2. Click the Settings icon (⚙️) in the top-right corner
3. Enter your API credentials:
   - **API Key**: Your LLM provider's API key
   - **API Endpoint**: API endpoint URL
   - **Model Name**: Model identifier (e.g., gpt-4, claude-3-opus)
4. Click "Test Connection" to verify
5. Click "Save Settings"

### 4. Run the Application

**For Windows Desktop:**
```bash
flutter run -d windows
```

**For Web Preview:**
```bash
flutter run -d chrome
```

**For Production Build:**
```bash
# Windows executable
flutter build windows --release

# Web deployment
flutter build web --release
```

## Usage Guide

### Step-by-Step Translation Process

1. **Select PDF File**
   - Click "Choose PDF File" button
   - Navigate to and select your English PDF document
   - File name will be displayed once selected

2. **Start Translation**
   - Click "Start Translation" button
   - Watch the progress bar as the application:
     - Extracts text from PDF
     - Translates content using LLM API
     - Applies semantic corrections
   - Progress percentage and status updates shown in real-time

3. **Export Result**
   - Click "Export to Word" button once translation completes
   - Document is saved to your Documents folder
   - File path is displayed in the success message
   - Preview the translation in the app before exporting

### API Configuration Options

**OpenAI (GPT-4)**
- Endpoint: `https://api.openai.com/v1/chat/completions`
- Model: `gpt-4` or `gpt-3.5-turbo`
- Get API key: https://platform.openai.com/api-keys

**Anthropic (Claude)**
- Endpoint: `https://api.anthropic.com/v1/messages`
- Model: `claude-3-opus-20240229` or `claude-3-sonnet-20240229`
- Get API key: https://console.anthropic.com/

**Custom OpenAI-Compatible API**
- Use your custom endpoint URL
- Specify your model name
- Ensure API follows OpenAI chat completion format

## Project Structure

```
lib/
├── main.dart                 # Application entry point
├── models/                   # Data models (future use)
├── providers/
│   └── app_state.dart       # Application state management
├── screens/
│   ├── home_screen.dart     # Main translation interface
│   └── settings_screen.dart # API configuration screen
├── services/
│   ├── pdf_service.dart     # PDF text extraction
│   ├── translation_service.dart  # LLM API integration
│   └── word_service.dart    # Document generation
├── widgets/                 # Reusable UI components (future)
└── utils/                   # Utility functions (future)
```

## Key Dependencies

- **syncfusion_flutter_pdf**: 28.2.12 - PDF text extraction
- **file_picker**: ^8.1.4 - Cross-platform file selection
- **http**: 1.5.0 - HTTP client for API calls
- **provider**: 6.1.5+1 - State management
- **shared_preferences**: 2.5.3 - Local settings storage
- **path_provider**: ^2.1.5 - File system access

## Development Notes

### Building for Windows
```bash
# Debug build
flutter build windows

# Release build with optimizations
flutter build windows --release
```

### Web Preview
The application includes a web preview for testing:
```bash
# Development server
flutter run -d chrome

# Production build
flutter build web --release
```

### Testing
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widget_test.dart
```

## Troubleshooting

### Common Issues

**Issue: Translation fails with API error**
- Solution: Verify API key and endpoint in settings
- Use "Test Connection" to diagnose connection issues
- Check API quota and rate limits

**Issue: PDF text extraction fails**
- Solution: Ensure PDF contains extractable text (not just images)
- Some encrypted PDFs may not be supported
- Try re-saving the PDF with text extraction enabled

**Issue: Export fails**
- Solution: Check file permissions for Documents folder
- Ensure sufficient disk space
- Close any Word documents with the same name

**Issue: Application crashes on startup**
- Solution: Delete app data and restart
- Reinstall dependencies: `flutter pub get`
- Check Flutter doctor: `flutter doctor -v`

## Performance Tips

1. **Large PDFs**: Break large documents into smaller chunks for better performance
2. **API Limits**: Be aware of your API provider's rate limits and token quotas
3. **Memory**: Close other applications when processing large documents
4. **Network**: Stable internet connection required for API calls

## Security Considerations

- ⚠️ **API Keys**: Never commit API keys to version control
- 🔒 **Local Storage**: API keys are stored locally using secure preferences
- 🌐 **Network**: All API communications use HTTPS
- 📁 **File Access**: Application only accesses explicitly selected files

## Future Enhancements

- [ ] Batch processing multiple PDFs
- [ ] Support for more document formats (DOCX input, etc.)
- [ ] Translation memory/cache for repeated phrases
- [ ] Custom translation glossary support
- [ ] PDF with images and formatting preservation
- [ ] Offline translation using local models
- [ ] Translation quality scoring and validation
- [ ] Support for more language pairs

## License

This project is created for demonstration purposes.

## Support

For issues, questions, or contributions, please contact the development team.

---

**Built with Flutter 3.35.4** | **Desktop-First Design** | **LLM-Powered Translation**
