import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/translation_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _apiKeyController;
  late TextEditingController _apiEndpointController;
  late TextEditingController _modelController;
  
  bool _isTestingConnection = false;
  bool? _connectionTestResult;
  
  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    _apiKeyController = TextEditingController(text: appState.apiKey);
    _apiEndpointController = TextEditingController(text: appState.apiEndpoint);
    _modelController = TextEditingController(text: appState.model);
  }
  
  @override
  void dispose() {
    _apiKeyController.dispose();
    _apiEndpointController.dispose();
    _modelController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Settings'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Information Card
              Card(
                color: Colors.blue.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700),
                          const SizedBox(width: 12),
                          const Text(
                            'LLM API Configuration',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Configure your LLM API settings to enable translation. '
                        'This application supports OpenAI-compatible APIs.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // API Key Field
              const Text(
                'API Key',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _apiKeyController,
                decoration: InputDecoration(
                  hintText: 'Enter your API key',
                  prefixIcon: const Icon(Icons.key),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                ),
                obscureText: true,
              ),
              
              const SizedBox(height: 20),
              
              // API Endpoint Field
              const Text(
                'API Endpoint',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _apiEndpointController,
                decoration: InputDecoration(
                  hintText: 'https://api.openai.com/v1/chat/completions',
                  prefixIcon: const Icon(Icons.link),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Model Field
              const Text(
                'Model Name',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _modelController,
                decoration: InputDecoration(
                  hintText: 'gpt-4, gpt-3.5-turbo, etc.',
                  prefixIcon: const Icon(Icons.model_training),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Common API Providers
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Common API Providers',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildProviderTile(
                        'OpenAI',
                        'https://api.openai.com/v1/chat/completions',
                        'gpt-4',
                      ),
                      _buildProviderTile(
                        'Anthropic (Claude)',
                        'https://api.anthropic.com/v1/messages',
                        'claude-3-opus-20240229',
                      ),
                      _buildProviderTile(
                        'Custom OpenAI-compatible',
                        'Your custom endpoint',
                        'Your model name',
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Test Connection Button
              ElevatedButton.icon(
                onPressed: _isTestingConnection ? null : _testConnection,
                icon: _isTestingConnection
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.wifi_tethering),
                label: Text(_isTestingConnection ? 'Testing...' : 'Test Connection'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
              
              if (_connectionTestResult != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _connectionTestResult!
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _connectionTestResult!
                            ? Icons.check_circle
                            : Icons.error,
                        color: _connectionTestResult! ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _connectionTestResult!
                              ? 'Connection successful! API is working.'
                              : 'Connection failed. Please check your settings.',
                          style: TextStyle(
                            color: _connectionTestResult! ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              // Save Button
              ElevatedButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save),
                label: const Text('Save Settings'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildProviderTile(String name, String endpoint, String model) {
    return InkWell(
      onTap: () {
        _apiEndpointController.text = endpoint;
        _modelController.text = model;
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'Endpoint: $endpoint',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    'Model: $model',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _testConnection() async {
    if (_apiKeyController.text.isEmpty || _apiEndpointController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in API key and endpoint'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    setState(() {
      _isTestingConnection = true;
      _connectionTestResult = null;
    });
    
    try {
      final service = TranslationService(
        apiKey: _apiKeyController.text,
        apiEndpoint: _apiEndpointController.text,
        model: _modelController.text,
      );
      
      final result = await service.testConnection();
      
      setState(() {
        _connectionTestResult = result;
      });
    } catch (e) {
      setState(() {
        _connectionTestResult = false;
      });
    } finally {
      setState(() {
        _isTestingConnection = false;
      });
    }
  }
  
  void _saveSettings() {
    final appState = Provider.of<AppState>(context, listen: false);
    
    appState.setApiKey(_apiKeyController.text);
    appState.setApiEndpoint(_apiEndpointController.text);
    appState.setModel(_modelController.text);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully'),
        backgroundColor: Colors.green,
      ),
    );
    
    Navigator.pop(context);
  }
}
