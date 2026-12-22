import 'dart:math' as math;

import 'package:flutter/material.dart';

const Color _kBlue = Color(0xFF046CB8);
const Color _kLightBlue = Color(0xFF0A84FF);

/// One topic the assistant knows about.
/// [keys] = words/phrases to look for in the user's question.
class _Faq {
  final List<String> keys;
  final String answer;
  const _Faq(this.keys, this.answer);
}

// ---------------------------------------------------------------------------
// Knowledge base. Edit the answers so they match your final app features.
// ---------------------------------------------------------------------------
const List<_Faq> _faqs = [
  _Faq(
    ['hi', 'hello', 'hey', 'ayubowan'],
    'Ayubowan! I can help with planning trips, saving places, searching, '
        'using the app offline and more. What would you like to know?',
  ),
  _Faq(
    ['thanks', 'thank', 'thx', 'bye', 'goodbye'],
    "You're welcome! Have a wonderful trip around Sri Lanka.",
  ),
  _Faq(
    ['about', 'features', 'abc travels', 'what can'],
    'ABC Travels is an all-in-one guide for exploring Sri Lanka. You can '
        'browse destinations, search, plan trips, save favourites, view places '
        'on a map and keep using your saved data offline.',
  ),
  _Faq(
    ['trip', 'itinerary', 'plan', 'planner', 'schedule'],
    'Open the My Trips tab and tap the add button to create a trip. Give it a '
        'title and dates, then add the places you want to visit. Open any trip '
        'from the list to view, edit or delete it.',
  ),
  _Faq(
    ['save', 'saved', 'favourite', 'favorite', 'heart', 'bookmark', 'wishlist'],
    'Tap the heart icon on any destination card to save it. Your saved places '
        'appear in the Saved tab, and tapping the heart again removes them. '
        'Saved places stay available offline.',
  ),
  _Faq(
    ['search', 'find', 'filter', 'category', 'categories'],
    'Tap the search bar on the Home screen or open the Explore tab. Type a '
        'destination name and use the filters to narrow the results, for '
        'example by category.',
  ),
  _Faq(
    ['offline', 'internet', 'connection', 'wifi', 'network'],
    'ABC Travels keeps destinations, saved places and trips on your device, so '
        'they stay available without internet. A banner on the Home screen '
        'tells you when you are viewing saved data. New searches, images and '
        'map tiles need a connection.',
  ),
  _Faq(
    ['map', 'maps', 'location', 'directions', 'navigate'],
    'Tap Map on the Home screen to see destinations on the map. Map tiles are '
        'loaded from the internet, so the map works best when you are online.',
  ),
  _Faq(
    ['budget', 'cost', 'price', 'money', 'lkr', 'expense', 'cheap'],
    'Destination cards show an estimated cost in LKR. Tap Budget on the Home '
        'screen to jump to My Trips and plan your trip spending.',
  ),
  _Faq(
    ['emergency', 'sos', 'police', 'ambulance', 'hospital', 'urgent'],
    'Tap Emergency on the Home screen to see important contact numbers. In a '
        'life-threatening situation, call your local emergency number straight '
        'away.',
  ),
  _Faq(
    [
      'login', 'log in', 'sign in', 'signin', 'register', 'sign up', 'signup',
      'account', 'logout', 'log out', 'password', 'email'
    ],
    'To create an account, tap "Create an account" on the login screen and '
        'register with your name, email and a password (8+ characters with a '
        'letter and a number). To log in, use the same email and password. You '
        'can log out from the Profile tab.',
  ),
  _Faq(
    ['image', 'images', 'photo', 'photos', 'picture', 'pictures', 'blank'],
    'Images are loaded from the internet the first time you view a '
        'destination. If they are missing, check your connection and reopen '
        'the screen.',
  ),
  _Faq(
    [
      'not working', 'crash', 'crashes', 'bug', 'error', 'problem', 'issue',
      'stuck', 'slow', 'freeze', 'broken', 'fail', 'failed'
    ],
    'Sorry about that. Try these steps:\n'
        '1) Check your internet connection.\n'
        '2) Close and reopen the app.\n'
        '3) Log out and log in again.\n'
        'If the problem continues, note what you were doing and report it to '
        'the ABC Travels team.',
  ),
];

const String _fallback =
    "I'm not sure about that yet. I can help with trips, saved places, "
    'searching, offline use, the map, budget, emergency info and your account. '
    'Try asking about one of those.';

const List<String> _suggestions = [
  'How do I plan a trip?',
  'How do I save places?',
  'Does it work offline?',
  'How do I search?',
  'Emergency help',
  'Something is not working',
];

class _Message {
  final String text;
  final bool fromUser;
  const _Message(this.text, {required this.fromUser});
}

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<_Message> _messages = [
    const _Message(
      "Ayubowan! I'm the ABC Travels assistant. Ask me how to use the app, "
          'or pick a topic below.',
      fromUser: false,
    ),
  ];
  bool _typing = false;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Finds the FAQ with the most matching keywords.
  String _answer(String input) {
    final text = input.toLowerCase();

    // Split into words, also keep a version without a trailing "s"
    final words = <String>{};
    for (final m in RegExp(r'[a-z0-9]+').allMatches(text)) {
      final w = m.group(0)!;
      words.add(w);
      if (w.length > 3 && w.endsWith('s')) {
        words.add(w.substring(0, w.length - 1));
      }
    }

    var best = -1;
    var bestScore = 0;
    for (var i = 0; i < _faqs.length; i++) {
      var score = 0;
      for (final k in _faqs[i].keys) {
        final hit = k.contains(' ') ? text.contains(k) : words.contains(k);
        if (hit) score++;
      }
      if (score > bestScore) {
        bestScore = score;
        best = i;
      }
    }
    return best == -1 ? _fallback : _faqs[best].answer;
  }

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _typing) return;
    _controller.clear();
    setState(() {
      _messages.add(_Message(text, fromUser: true));
      _typing = true;
    });
    _scrollToEnd();

    // Short delay so the reply feels natural
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _messages.add(_Message(_answer(text), fromUser: false));
      _typing = false;
    });
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFE6F1FF),
              ),
              child: Image.asset(
                'assets/images/logo.png',
                errorBuilder: (_, __, ___) =>
                const Icon(Icons.support_agent_rounded, color: _kBlue),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ABC Assistant',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Works offline',
                  style: TextStyle(
                      fontSize: 12, color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              itemCount: _messages.length + (_typing ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _messages.length) return const _TypingBubble();
                return _Bubble(message: _messages[i]);
              },
            ),
          ),

          // Quick questions
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ActionChip(
                label: Text(_suggestions[i]),
                backgroundColor: const Color(0x14046CB8),
                side: const BorderSide(color: Color(0x33046CB8)),
                shape: const StadiumBorder(),
                onPressed: () => _send(_suggestions[i]),
              ),
            ),
          ),

          // Input
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: 'Ask about the app...',
                        filled: true,
                        fillColor: scheme.surfaceContainerHighest,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient:
                      LinearGradient(colors: [_kLightBlue, _kBlue]),
                    ),
                    child: IconButton(
                      onPressed: () => _send(_controller.text),
                      icon: const Icon(Icons.send_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final _Message message;
  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = message.fromUser;

    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: user
              ? const LinearGradient(colors: [_kLightBlue, _kBlue])
              : null,
          color: user ? null : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(user ? 18 : 4),
            bottomRight: Radius.circular(user ? 4 : 18),
          ),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            fontSize: 15,
            height: 1.35,
            color: user ? Colors.white : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Three bouncing dots shown while the assistant is "typing".
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final t = (_c.value + i * 0.2) % 1.0;
              final opacity = 0.3 + 0.7 * math.sin(t * math.pi);
              return Opacity(
                opacity: opacity,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: _kBlue,
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}