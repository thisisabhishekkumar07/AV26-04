import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/chat_agent_response.dart';
import '../models/buyer_match.dart';
import '../services/chat_agent_router_service.dart';
import '../services/farmer_crop_storage_service.dart';

class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});
  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen>
    with TickerProviderStateMixin {
  final _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  final _scrollCtrl = ScrollController();
  final _router = ChatAgentRouterService();
  late stt.SpeechToText _speech;
  late FlutterTts _tts;
  late AnimationController _pulseCtrl;
  bool _isListening = false;
  bool _isLoading = false;
  String _micStatusMessage = '';

  static const _purple = Color(0xFF6C3FB5);
  static const _purpleLight = Color(0xFF9B6DE8);
  static const _green = Color(0xFF2ECC71);
  static const _bg = Color(0xFFF3EEFF);

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _tts = FlutterTts();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _addWelcome();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollCtrl.dispose();
    _pulseCtrl.dispose();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  void _addWelcome() {
    _messages.add({
      'type': 'ai',
      'text': '👋 Hello! I\'m your AgriSeva AI Assistant.\n\nI can help you sell crops at the best price, find transport, negotiate with buyers, check subsidies, and more.\n\nTap a suggestion or type/speak your request!',
      'agent': 'General Assistant',
      'intent': 'GENERAL_INTENT',
      'response': null,
    });
  }

  void _addMsg(String text, String type, {String agent = '', String intent = '', ChatAgentResponse? response}) {
    setState(() {
      _messages.add({'type': type, 'text': text, 'agent': agent, 'intent': intent, 'response': response});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send(String query) async {
    if (query.trim().isEmpty) return;
    _controller.clear();
    _addMsg(query, 'user');
    setState(() => _isLoading = true);
    try {
      final res = await _router.processQuery(query);
      _addMsg(res.message, 'ai', agent: res.agentName, intent: res.intent, response: res);
    } catch (e) {
      _addMsg('Sorry, something went wrong. Please try again.', 'ai');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectListing(Map<String, String> listing) async {
    _addMsg('${listing['emoji'] ?? '🌱'} ${listing['name']}${listing['quantity'] != null ? " • ${listing['quantity']}" : ""}', 'user');
    setState(() => _isLoading = true);
    try {
      final res = await _router.selectCropFromListing(listing);
      _addMsg(res.message, 'ai', agent: res.agentName, intent: res.intent, response: res);
    } catch (_) {
      _addMsg('Error selecting crop. Please try again.', 'ai');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _startListening() async {
    final microphoneStatus = await Permission.microphone.status;
    if (!microphoneStatus.isGranted) {
      final requestResult = await Permission.microphone.request();
      if (!requestResult.isGranted) {
        setState(() {
          _micStatusMessage = requestResult.isPermanentlyDenied
              ? 'Microphone permission denied permanently. Please allow microphone from app settings.'
              : 'Microphone permission denied. Please allow microphone from app settings.';
        });
        return;
      }
    }

    setState(() {
      _micStatusMessage = '';
    });

    final available = await _speech.initialize(
      onStatus: (status) {
        print('Speech status: $status');
        setState(() => _isListening = status.toLowerCase().contains('listening'));
      },
      onError: (error) {
        print('Speech error: ${error.errorMsg}');
        setState(() {
          _micStatusMessage = 'Speech recognition unavailable on this device. You can still type your question below.';
          _isListening = false;
        });
      },
    );

    print('Speech available: $available');
    print('Speech has permission: ${await Permission.microphone.isGranted}');

    if (!available) {
      setState(() {
        _micStatusMessage = 'Speech recognition unavailable on this device. You can still type your question below.';
      });
      return;
    }

    final locale = await _speech.systemLocale();
    print('Speech locale: ${locale?.localeId}');

    await _speech.listen(
      onResult: (result) {
        setState(() => _controller.text = result.recognizedWords);
        if (result.finalResult) {
          _speech.stop();
          setState(() => _isListening = false);
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      localeId: locale?.localeId,
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  void _handleAction(String action, ChatAgentResponse res) {
    switch (action) {
      case 'Yes, Continue':
        if (res.data['crop'] != null) {
          final crop = res.data['crop'] as String;
          final id = res.data['id'] as String?;
          _router.context.updateWithCrop(crop, null, null, id: id);
          _send(crop);
        }
        break;
      case 'Sell Crop': _send('I want to sell my crop'); break;
      case 'Negotiate Higher': _send('Negotiate higher'); break;
      case 'Show Buyers':
      case 'Show Buyers at This Rate': _send('Show buyers'); break;
      case 'Negotiate Again': _send('Negotiate higher again'); break;
      case 'Create Sell Request':
        final crop = _router.context.selectedCrop;
        final price = _router.context.lastCounterOfferPrice ?? _router.context.lastSuggestedPricePerKg;
        if (crop != null && _router.context.selectedCropId != null) {
          FarmerCropStorageService.updateNegotiatedPrice(_router.context.selectedCropId!, price ?? 0);
          FarmerCropStorageService.updateCropListingStatus(_router.context.selectedCropId!, 'sell_request_created');
        }
        _addMsg('✅ Sell request created for $crop at ₹${price?.toStringAsFixed(2) ?? "—"}/kg.\n\nStatus: Pending buyer confirmation.', 'ai', agent: 'Scout Agent', intent: 'SELL_INTENT');
        break;
      case 'Copy Message':
        if (res.negotiationTemplate != null) {
          Clipboard.setData(ClipboardData(text: res.negotiationTemplate!));
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message copied to clipboard!')));
        }
        break;
      case 'Accept Offer':
        _addMsg('Offer noted at ₹${_router.context.lastCounterOfferPrice?.toStringAsFixed(2)}/kg. Create a sell request to proceed.', 'ai', agent: 'Negotiator Agent');
        break;
      case 'Change Crop':
        _router.context.awaitingCropSelection = true;
        _router.context.selectedCrop = null;
        _send('Change crop');
        break;
      case 'Upload Produce':
        Navigator.pushNamed(context, '/upload-produce');
        break;
      case 'Select Crop Manually':
        _router.context.awaitingCropSelection = true;
        _addMsg('Please type or tap a crop below to select it.', 'ai', agent: 'General Assistant');
        break;
      case 'Retry Market Price': _send('Sell crop'); break;
      case 'Continue Without Live Price': _send('Continue'); break;
      case 'View Markets': Navigator.pushNamed(context, '/market-prices'); break;
      case 'Book Transport':
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transport request created for demo!')));
        break;
      case 'Compare Again': _send('Transport options'); break;
      case 'Use for Selected Crop': _addMsg('Transport options filtered for ${_router.context.selectedCrop}', 'ai'); break;
      case 'Upload Crop Photo': Navigator.pushNamed(context, '/upload-produce'); break;
      case 'Find KVK': _addMsg('Finding nearest KVK office in your district...', 'ai'); break;
      case 'Run Quality Check': Navigator.pushNamed(context, '/quality-check'); break;
      case 'Create Group Lot': ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Micro-coop group created for demo!'))); break;
      case 'Invite Farmers': _addMsg('Farmer invitations sent. Waiting for confirmations...', 'ai'); break;
      case 'Confirm Supply': ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Community supply scheduled for demo!'))); break;
      case 'Schedule Pickup': _addMsg('Pickup scheduled. Logistics team will contact you.', 'ai'); break;
      case 'View Documents Checklist': _addMsg('Documents needed:\n• Aadhaar Card\n• Bank Passbook\n• Land Records\n• ID Proof', 'ai'); break;
      case 'Get Form Help': _addMsg('Form assistance: Visit your nearest block office or use AgriSeva app.', 'ai'); break;
      case 'Save Checklist': _addMsg('Checklist saved to your profile.', 'ai'); break;
      case 'View Market Trends': Navigator.pushNamed(context, '/market-prices'); break;
      case 'Subscribe to Daily': _addMsg('Daily advisory subscribed! Updates every morning at 6 AM.', 'ai'); break;
      case 'Transport': _send('I need transport'); break;
      case 'Crop Health': _send('Crop health help'); break;
      case 'Subsidies': _send('Check subsidies'); break;
      case 'Cooperative': _send('Form cooperative'); break;
      case 'Donate Surplus': _send('Donate surplus'); break;
      case "Today's Advice": _send("Today's advice"); break;
      default: break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctx = _router.context;
    return Scaffold(
      backgroundColor: _bg,
      body: Column(children: [
        // ── Premium Header ──
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF4A1B8A), _purple, Color(0xFF2E7D52)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: SafeArea(bottom: false, child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context)),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('AgriSeva Voice Assistant', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('Multi-agent AI for farming', style: TextStyle(color: Color(0xFFD4B8FF), fontSize: 12)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: _green.withOpacity(0.2), borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _green.withOpacity(0.5))),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 7, height: 7, decoration: const BoxDecoration(color: _green, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    const Text('Multi-Agent Active', style: TextStyle(color: _green, fontSize: 10, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              // Context card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Row(children: [
                  Expanded(child: _ctxChip('🌾', 'Crop', ctx.selectedCrop ?? 'Select crop')),
                  _ctxDivider(),
                  Expanded(child: _ctxChip('📍', 'Location', ctx.selectedLocation ?? 'Select location')),
                  _ctxDivider(),
                  Expanded(child: _ctxChip('🤖', 'Agent', _isLoading ? 'Routing...' : ctx.lastAgent.split(' ').first)),
                ]),
              ),
            ]),
          )),
        ),
        // ── Messages ──
        Expanded(child: ListView.builder(
          controller: _scrollCtrl,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
          itemCount: _messages.length + (_isLoading ? 1 : 0),
          itemBuilder: (_, i) {
            if (_isLoading && i == _messages.length) return _buildTypingIndicator();
            return _buildMsg(_messages[i]);
          },
        )),
        // ── Chips ──
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: SizedBox(height: 36, child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final chip in ['Sell Crop', 'Negotiate Higher', 'Show Buyers', 'Transport', 'Crop Health', 'Subsidies', 'Cooperative', 'Donate Surplus', "Today's Advice"])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => _send(chip),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF7B4FD4), _purple]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(chip, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
          ])),
        ),
        // ── Input ──
        Container(
          padding: EdgeInsets.fromLTRB(12, 8, 12, MediaQuery.of(context).padding.bottom + 8),
          decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: _purple.withOpacity(0.08), blurRadius: 16)]),
          child: Column(children: [
          Row(children: [
            Expanded(child: TextField(
              controller: _controller,
              onSubmitted: _send,
              decoration: InputDecoration(
                hintText: 'Type or speak your question…',
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                filled: true,
                fillColor: _bg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            )),
            const SizedBox(width: 8),
            _iconBtn(_isListening ? Icons.stop_rounded : Icons.mic_rounded,
                _isListening ? Colors.redAccent : _purple,
                _isListening ? _stopListening : _startListening),
            const SizedBox(width: 8),
            _iconBtn(Icons.send_rounded, _isLoading ? Colors.grey : _purple,
                _isLoading ? null : () => _send(_controller.text)),
          ]),
          if (_micStatusMessage.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.yellow.shade100,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.orange.shade300),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  _micStatusMessage,
                  style: const TextStyle(color: Colors.black87, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  GestureDetector(
                    onTap: () async {
                      if (!await openAppSettings()) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open app settings.')));
                      }
                    },
                    child: Text(
                      'Open Settings',
                      style: TextStyle(color: _purple, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Mic unavailable? Type your question below.', style: TextStyle(fontSize: 12, color: Colors.black54))),
                ]),
              ]),
            ),
          ],
        ]),
        ),
      ]),
    );
  }

  Widget _ctxChip(String emoji, String label, String value) => Column(mainAxisSize: MainAxisSize.min, children: [
    Text('$emoji $label', style: const TextStyle(color: Color(0xFFD4B8FF), fontSize: 9, fontWeight: FontWeight.w600)),
    const SizedBox(height: 2),
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
  ]);

  Widget _ctxDivider() => Container(width: 1, height: 30, color: Colors.white24, margin: const EdgeInsets.symmetric(horizontal: 6));

  Widget _iconBtn(IconData icon, Color color, VoidCallback? onTap) => GestureDetector(
    onTap: onTap,
    child: Container(width: 46, height: 46,
        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.3))),
        child: Icon(icon, color: color, size: 22)),
  );

  Widget _buildTypingIndicator() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: _purple.withOpacity(0.08), blurRadius: 8)]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('Agents working', style: TextStyle(color: _purple, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          AnimatedBuilder(animation: _pulseCtrl, builder: (_, __) => Row(children: List.generate(3, (i) =>
            Container(margin: const EdgeInsets.symmetric(horizontal: 2), width: 6, height: 6,
                decoration: BoxDecoration(
                    color: _purple.withOpacity(i == 0 ? _pulseCtrl.value : i == 1 ? (1 - _pulseCtrl.value) : _pulseCtrl.value * 0.5),
                    shape: BoxShape.circle)),
          ))),
        ]),
      ),
    ]),
  );

  Widget _buildMsg(Map<String, dynamic> msg) {
    final isUser = msg['type'] == 'user';
    final response = msg['response'] as ChatAgentResponse?;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
        if (!isUser && (msg['agent'] as String).isNotEmpty)
          Padding(padding: const EdgeInsets.only(bottom: 4, left: 4),
              child: _agentBadge(msg['agent'] as String)),
        Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: isUser ? const LinearGradient(colors: [Color(0xFF7B4FD4), _purple]) : null,
            color: isUser ? null : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
            boxShadow: [BoxShadow(color: _purple.withOpacity(0.07), blurRadius: 10)],
          ),
          child: Text(msg['text'] as String,
              style: TextStyle(color: isUser ? Colors.white : Colors.black87, fontSize: 14, height: 1.45)),
        ),
        if (!isUser && response?.structuredCard != null) ...[
          const SizedBox(height: 8),
          _buildStructuredCard(response!.structuredCard!),
        ],
        if (!isUser && response?.buyerMatches != null && response!.buyerMatches!.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...response.buyerMatches!.map(_buildBuyerCard),
        ],
        if (!isUser && response?.cropOptions != null && response!.cropOptions!.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildCropChips(response.cropOptions!),
        ],
        if (!isUser && response?.actionButtons.isNotEmpty == true) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: response!.actionButtons.map((a) => _actionChip(a, response)).toList()),
        ],
      ]),
    );
  }

  Widget _agentBadge(String agent) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF4A1B8A), _purple]),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 12),
      const SizedBox(width: 4),
      Text(agent, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
    ]),
  );

  Widget _buildStructuredCard(Map<String, dynamic> card) => Container(
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F4FF),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _purple.withOpacity(0.18)),
      boxShadow: [BoxShadow(color: _purple.withOpacity(0.06), blurRadius: 12)],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: card.entries.where((e) => e.value != null).map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 120, child: Text(e.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _purple))),
            Expanded(child: Text(e.value.toString(), style: const TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500))),
          ]),
        )).toList()),
  );

  Widget _buildCropChips(List<Map<String, String>> options) => Wrap(spacing: 8, runSpacing: 8,
      children: options.map((c) => GestureDetector(
        onTap: () => c.containsKey('quantity') ? _selectListing(c) : _send(c['name'] ?? ''),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _purple.withOpacity(0.08), borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _purple.withOpacity(0.4)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(c['emoji'] ?? '🌱', style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(c['name'] ?? '', style: const TextStyle(color: _purple, fontWeight: FontWeight.w700, fontSize: 13)),
              if (c['quantity'] != null)
                Text('${c['quantity']} • ${c['location'] ?? ''} • ${c['grade'] ?? ''}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 10)),
            ]),
          ]),
        ),
      )).toList());

  Widget _buildBuyerCard(BuyerMatch b) => Container(
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: b.canMatchNegotiatedPrice ? _green.withOpacity(0.4) : Colors.orange.withOpacity(0.3)),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 40, height: 40,
            decoration: BoxDecoration(color: _purple.withOpacity(0.1), shape: BoxShape.circle),
            child: Center(child: Text(b.buyerType == 'NGO' ? '❤️' : b.buyerType == 'mandi' ? '🏪' : '🤝',
                style: const TextStyle(fontSize: 20)))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(b.buyerName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          Text('${b.buyerType.toUpperCase()} • ${b.location}', style: TextStyle(color: Colors.grey[600], fontSize: 11)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
              color: b.canMatchNegotiatedPrice ? _green.withOpacity(0.12) : Colors.orange.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20)),
          child: Text(b.canMatchNegotiatedPrice ? '✓ Can Match' : '↓ Below Target',
              style: TextStyle(color: b.canMatchNegotiatedPrice ? _green : Colors.orange,
                  fontSize: 10, fontWeight: FontWeight.w700)),
        ),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        _buyerStat('Offers', '₹${b.offeredPricePerKg.toStringAsFixed(2)}/kg'),
        const SizedBox(width: 16),
        _buyerStat('Needs', '${b.quantityNeededKg} kg'),
        const SizedBox(width: 16),
        _buyerStat('Reliability', '${b.reliabilityScore}%'),
        const SizedBox(width: 16),
        _buyerStat('Match', '${b.matchScore}%'),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        _smallBtn('Contact Buyer', () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Buyer contact request sent for demo')))),
        const SizedBox(width: 8),
        _smallBtn('Select Buyer', () => _addMsg('Buyer "${b.buyerName}" selected. Status: Pending confirmation.', 'ai', agent: 'Negotiator Agent')),
      ]),
    ]),
  );

  Widget _buyerStat(String label, String value) => Column(mainAxisSize: MainAxisSize.min, children: [
    Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: _purple)),
    Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
  ]);

  Widget _smallBtn(String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(border: Border.all(color: _purple.withOpacity(0.4)), borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: const TextStyle(color: _purple, fontSize: 11, fontWeight: FontWeight.w700)),
    ),
  );

  Widget _actionChip(String label, ChatAgentResponse res) => GestureDetector(
    onTap: () => _handleAction(label, res),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: label == 'Confirm Sell' || label == 'Create Sell Request'
            ? const LinearGradient(colors: [Color(0xFF1A5C36), _green])
            : const LinearGradient(colors: [Color(0xFF5A2DA0), _purple]),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: _purple.withOpacity(0.2), blurRadius: 6)],
      ),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
    ),
  );
}
