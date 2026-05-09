import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../models/chat_agent_response.dart';
import '../services/chat_agent_router_service.dart';

class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  final ChatAgentRouterService _router = ChatAgentRouterService();
  late stt.SpeechToText _speech;
  late FlutterTts _tts;
  bool _isListening = false;
  bool _isLoading = false;
  String _cropContext = '';
  String _location = 'Uttar Pradesh';
  String _activatedIntent = '';
  String _activatedAgent = '';

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _tts = FlutterTts();
    _loadContext();
    _addInitialMessage();
  }

  Future<void> _loadContext() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _cropContext = prefs.getString('lastSelectedCrop') ?? '';
    });
  }

  void _addInitialMessage() {
    _messages.add({
      'type': 'ai',
      'text': 'Hello! I\'m your AgriSeva Voice Assistant. How can I help you today?',
      'agent': 'General Assistant',
      'intent': 'GENERAL_INTENT',
    });
  }

  void _addMessage(String text, String type, {String agent = '', String intent = ''}) {
    setState(() {
      _messages.add({
        'type': type,
        'text': text,
        'agent': agent,
        'intent': intent,
      });
    });
  }

  Future<void> _processQuery(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _activatedIntent = '';
      _activatedAgent = '';
    });

    _addMessage(query, 'user');

    try {
      ChatAgentResponse response = await _router.processQuery(query);
      setState(() {
        _activatedIntent = response.intent;
        _activatedAgent = response.agentName;
      });
      _addMessage(response.message, 'ai', agent: response.agentName, intent: response.intent);

      // Handle action buttons if any
      if (response.actionButtons.isNotEmpty) {
        // For demo, just show snackbar on button tap
      }
    } catch (e) {
      _addMessage('Sorry, I couldn\'t process your request. Please try again.', 'ai');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _startListening() async {
    bool available = await _speech.initialize(
      onStatus: (status) => print('Speech status: $status'),
      onError: (error) => print('Speech error: $error'),
    );

    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          setState(() {
            _controller.text = result.recognizedWords;
          });
          if (result.finalResult) {
            _stopListening();
          }
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech recognition is not available on this emulator. Please type your question or test on a real phone.')),
      );
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
  }

  Future<void> _speak(String text) async {
    await _tts.speak(text);
  }

  void _handleActionButton(String action) {
    switch (action) {
      case 'Confirm Sell':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sell request created for demo')),
        );
        break;
      case 'Negotiate Higher':
        _addMessage('Negotiating higher price...', 'ai');
        break;
      case 'View Markets':
        Navigator.pushNamed(context, '/market-prices');
        break;
      case 'Book Transport':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transport request created for demo')),
        );
        break;
      case 'Upload Crop Photo':
        Navigator.pushNamed(context, '/upload-produce');
        break;
      case 'Create Group Lot':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Micro-coop group created for demo')),
        );
        break;
      case 'Confirm Supply':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Community supply scheduled for demo')),
        );
        break;
      case 'Read Aloud':
        if (_messages.isNotEmpty) {
          String lastAiMessage = _messages.lastWhere((m) => m['type'] == 'ai', orElse: () => {'text': ''})['text'];
          _speak(lastAiMessage);
        }
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$action tapped')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8F3),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6A1B9A), Color(0xFFAB47BC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AgriSeva Voice Assistant',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Ask, sell, negotiate, transport & get farming help',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFCEA6D8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Suggested chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildChip('I want to sell my crop'),
                    _buildChip('I need transport'),
                    _buildChip('Check subsidy'),
                    _buildChip('Leaves have spots'),
                    _buildChip('Form cooperative'),
                    _buildChip('Donate surplus'),
                    _buildChip('Today\'s advice'),
                  ],
                ),
              ],
            ),
          ),
          // Debug context card
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildContextItem('Crop', _cropContext.isEmpty ? 'None' : _cropContext),
                _buildContextItem('Location', _location),
                _buildContextItem('Intent', _activatedIntent.isEmpty ? 'None' : _activatedIntent),
                _buildContextItem('Agent', _activatedAgent.isEmpty ? 'None' : _activatedAgent),
              ],
            ),
          ),
          // Chat messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          // Input area
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Type your question...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _isListening ? _stopListening : _startListening,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _isListening ? Colors.red : const Color(0xFF6A1B9A),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isListening ? Icons.mic_off : Icons.mic,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _isLoading ? null : () {
                    String text = _controller.text.trim();
                    if (text.isNotEmpty) {
                      _processQuery(text);
                      _controller.clear();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A1B9A),
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(12),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String text) {
    return GestureDetector(
      onTap: () => _processQuery(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildContextItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    bool isUser = message['type'] == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF6A1B9A) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isUser ? 18 : 4),
            topRight: Radius.circular(isUser ? 4 : 18),
            bottomLeft: const Radius.circular(18),
            bottomRight: const Radius.circular(18),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message['agent'] != null && message['agent'].isNotEmpty)
              Text(
                '${message['agent']} activated',
                style: TextStyle(
                  fontSize: 10,
                  color: isUser ? Colors.white70 : Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            Text(
              message['text'],
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black,
                fontSize: 14,
              ),
            ),
            if (!isUser && message['intent'] != null && message['intent'] == 'SELL_INTENT')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  children: ['Confirm Sell', 'Negotiate Higher', 'View Markets'].map((action) {
                    return ElevatedButton(
                      onPressed: () => _handleActionButton(action),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6A1B9A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        textStyle: const TextStyle(fontSize: 12),
                      ),
                      child: Text(action),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}