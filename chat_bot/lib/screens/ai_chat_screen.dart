import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/message.dart';
import '../theme/app_theme.dart';
import '../localization/app_localizations.dart';
import '../widgets/chat_bubble.dart';
import 'login_screen.dart';

class AIChatScreen extends StatefulWidget {
  final String? initialMessage;
  final Function(Locale)? onLanguageChange;

  const AIChatScreen({super.key, this.initialMessage, this.onLanguageChange});

  @override
  State<AIChatScreen> createState() => AIChatScreenState();
}

class AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  List<ChatConversation> _conversations = [];
  int? _currentConversationIndex;
  bool _isLoading = true;
  bool _isSidebarOpen = false;
  bool _isSending = false;

  String? _sessionHash;

  final String apiBaseUrl =
      "https://therealbereket-multilingual-health-chatbot.hf.space";

  @override
  void initState() {
    super.initState();
    _loadAllConversations();
    _generateSessionHash();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  void _generateSessionHash() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().microsecondsSinceEpoch;
    _sessionHash = String.fromCharCodes(
      Iterable.generate(
          11, (i) => chars.codeUnitAt((random + i) % chars.length)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.initialMessage != null && widget.initialMessage!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _messageController.text = widget.initialMessage!;
      });
    }
  }

  void setInitialMessage(String message) {
    _messageController.text = message;
    FocusScope.of(context).requestFocus(_messageFocusNode);
  }

  Future<void> _loadAllConversations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? conversationsJson = prefs.getString('all_conversations');

      if (conversationsJson != null) {
        List<dynamic> decodedList = json.decode(conversationsJson);
        setState(() {
          _conversations = decodedList
              .map((item) => ChatConversation.fromMap(item))
              .toList();

          _currentConversationIndex = null;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _currentConversationIndex = null;
        });
      }
    } catch (e) {
      print('Error loading conversations: $e');
      setState(() {
        _isLoading = false;
        _currentConversationIndex = null;
      });
    }
  }

  Future<void> _saveAllConversations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nonEmptyConversations =
          _conversations.where((conv) => conv.messages.isNotEmpty).toList();

      List<Map<String, dynamic>> conversationsMap =
          nonEmptyConversations.map((conv) => conv.toMap()).toList();
      String encodedData = json.encode(conversationsMap);
      await prefs.setString('all_conversations', encodedData);
    } catch (e) {
      print('Error saving conversations: $e');
    }
  }

  void _createNewConversation() {
    final newConversation = ChatConversation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'newChat'.tr(context),
      messages: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    setState(() {
      _conversations.insert(0, newConversation);
      _currentConversationIndex = 0;
      _isSidebarOpen = false;
    });
    _saveAllConversations();
  }

  void _deleteConversation(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text('deleteConversation'.tr(context)),
          content: Text('deleteConfirm'.tr(context)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('cancel'.tr(context),
                  style: const TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _conversations.removeAt(index);
                  if (_conversations.isEmpty) {
                    _currentConversationIndex = null;
                  } else if (_currentConversationIndex == index) {
                    _currentConversationIndex = null;
                  } else if (_currentConversationIndex! > index) {
                    _currentConversationIndex = _currentConversationIndex! - 1;
                  }
                });
                _saveAllConversations();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('conversationDeleted'.tr(context))),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                foregroundColor: Colors.white,
              ),
              child: Text('delete'.tr(context)),
            ),
          ],
        );
      },
    );
  }

  void _updateConversationTitle(int index) {
    final conversation = _conversations[index];
    if (conversation.messages.isNotEmpty &&
        conversation.title == 'newChat'.tr(context)) {
      final firstMessage = conversation.messages.first.text;
      String newTitle = firstMessage.length > 30
          ? '${firstMessage.substring(0, 30)}...'
          : firstMessage;

      setState(() {
        _conversations[index].title = newTitle;
        _conversations[index].updatedAt = DateTime.now();
      });
      _saveAllConversations();
    }
  }

  String _getLanguageCode() {
    final locale = Localizations.localeOf(context);
    String langCode = locale.languageCode;
    if (langCode == 'am') return 'am';
    if (langCode == 'om') return 'om';
    return 'en';
  }

  Future<void> _sendMessageToAPI(String message) async {
    setState(() {
      _isSending = true;
    });

    try {
      final languageCode = _getLanguageCode();

      final joinUrl = "$apiBaseUrl/gradio_api/queue/join";
      final joinBody = {
        "data": [message, [], languageCode],
        "fn_index": 0,
        "trigger_id": 5,
        "session_hash": _sessionHash
      };

      print('📤 Step 1 - Joining queue...');
      print('URL: $joinUrl');
      print('Body: ${json.encode(joinBody)}');

      final joinResponse = await http
          .post(
            Uri.parse(joinUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode(joinBody),
          )
          .timeout(const Duration(seconds: 10));

      print('Response status: ${joinResponse.statusCode}');
      print('Response body: ${joinResponse.body}');

      if (joinResponse.statusCode == 200) {
        final responseData = json.decode(joinResponse.body);
        final eventId = responseData['event_id'];

        if (eventId != null) {
          print('✅ Event ID received: $eventId');

          await Future.delayed(const Duration(seconds: 2));

          final dataUrl =
              "$apiBaseUrl/gradio_api/queue/data?event_id=$eventId&session_hash=$_sessionHash";
          print('📥 Step 2 - Fetching result...');
          print('URL: $dataUrl');

          final dataResponse = await http.get(
            Uri.parse(dataUrl),
            headers: {'Accept': 'application/json'},
          ).timeout(const Duration(seconds: 30));

          print('Data response status: ${dataResponse.statusCode}');

          if (dataResponse.statusCode == 200) {
            final dataResponseBody = dataResponse.body;
            String assistantResponse = '';

            final lines = dataResponseBody.split('\n');
            for (var line in lines) {
              if (line.startsWith('data: ')) {
                final jsonStr = line.substring(6);
                if (jsonStr.isNotEmpty && jsonStr != '[DONE]') {
                  try {
                    final eventData = json.decode(jsonStr);

                    if (eventData['msg'] == 'process_completed' &&
                        eventData['output'] != null) {
                      final output = eventData['output'];

                      if (output['data'] != null &&
                          output['data'] is List &&
                          output['data'].isNotEmpty) {
                        final conversation = output['data'][0];
                        if (conversation is List) {
                          for (var msg in conversation) {
                            if (msg['role'] == 'assistant') {
                              if (msg['content'] != null &&
                                  msg['content'] is List &&
                                  msg['content'].isNotEmpty) {
                                final contentItem = msg['content'][0];
                                if (contentItem['text'] != null) {
                                  assistantResponse = contentItem['text'];
                                  break;
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  } catch (e) {
                    print('Error parsing event data: $e');
                  }
                }
              }
            }

            if (assistantResponse.isNotEmpty) {
              setState(() {
                final aiMessage = Message(
                  text: assistantResponse,
                  isUser: false,
                );
                _conversations[_currentConversationIndex!]
                    .messages
                    .add(aiMessage);
                _conversations[_currentConversationIndex!].updatedAt =
                    DateTime.now();
              });
              _saveAllConversations();
              print('✅ AI Response received successfully');
            } else {
              print('⚠️ No assistant response found');
              _showError('No response from AI');
            }
          } else {
            _showError('Failed to get response: ${dataResponse.statusCode}');
          }
        } else {
          _showError('No event ID received');
        }
      } else {
        _showError('Failed to connect: ${joinResponse.statusCode}');
      }
    } catch (e) {
      print('❌ Connection error: $e');
      _showError(
          'Unable to connect to AI service. Please check your internet connection.');
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
    );
  }

  void _sendMessage() {
    if (_messageController.text.isNotEmpty && !_isSending) {
      if (_currentConversationIndex == null) {
        _createNewConversation();
      }

      if (_currentConversationIndex != null) {
        final userMessage = Message(
          text: _messageController.text,
          isUser: true,
        );

        setState(() {
          _conversations[_currentConversationIndex!].messages.add(userMessage);
          _conversations[_currentConversationIndex!].updatedAt = DateTime.now();
          _messageController.clear();
        });

        _updateConversationTitle(_currentConversationIndex!);
        _saveAllConversations();

        _sendMessageToAPI(userMessage.text);
      }
    }
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => LoginScreen(
          onLanguageChange: widget.onLanguageChange ?? (Locale locale) {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu, color: AppTheme.primaryDark),
          onPressed: () {
            setState(() {
              _isSidebarOpen = !_isSidebarOpen;
            });
          },
        ),
        title: Text('appName'.tr(context)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.primaryDark),
            onPressed: _logout,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.borderLight, height: 1),
        ),
      ),
      body: SafeArea(
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Stack(
            children: [
          Column(
            children: [
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary,
                        ),
                      )
                    : _currentConversationIndex == null ||
                            _conversations.isEmpty ||
                            _currentConversationIndex! >=
                                _conversations.length ||
                            _conversations[_currentConversationIndex!]
                                .messages
                                .isEmpty
                        ? SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              16,
                              24,
                              16,
                              MediaQuery.of(context).viewInsets.bottom + 24,
                            ),
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline,
                                  size: 80,
                                  color: AppTheme.textTertiary.withOpacity(0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'welcomeToAI'.tr(context),
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'selectTopic'.tr(context),
                                  style: const TextStyle(
                                    color: AppTheme.textTertiary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Center(
                                  child: SizedBox(
                                    width: 200,
                                    height: 48,
                                    child: ElevatedButton.icon(
                                      onPressed: _createNewConversation,
                                      icon: const Icon(Icons.add, size: 20),
                                      label: Text(
                                        'newChat'.tr(context),
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primary,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              bool isWide = constraints.maxWidth > 600;
                              return ListView.builder(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  16,
                                  16,
                                  16 + MediaQuery.of(context).viewInsets.bottom,
                                ),
                                itemCount:
                                    _conversations[_currentConversationIndex!]
                                        .messages
                                        .length,
                                itemBuilder: (context, index) {
                                  final message =
                                      _conversations[_currentConversationIndex!]
                                          .messages[index];
                                  return ChatBubble(
                                    message: message.text,
                                    isUser: message.isUser,
                                    isWide: isWide,
                                  );
                                },
                              );
                            },
                          ),
              ),
              _buildInputArea(),
            ],
          ),
          if (_isSidebarOpen)
            GestureDetector(
              onTap: () {
                setState(() {
                  _isSidebarOpen = false;
                });
              },
              child: Container(
                color: Colors.black.withOpacity(0.5),
              ),
            ),
          // Fixed AnimatedContainer - added ConstrainedBox to prevent overflow
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            width: _isSidebarOpen ? MediaQuery.of(context).size.width * 0.8 : 0,
            height: double.infinity,
            color: Colors.white,
            child: ClipRect(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: _isSidebarOpen
                      ? MediaQuery.of(context).size.width * 0.8
                      : 0,
                ),
                child: Material(
                  elevation: 4,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryDark,
                          borderRadius: BorderRadius.only(
                            bottomRight: Radius.circular(20),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.chat,
                                color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'appName'.tr(context),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                              ),
                            ),
                            IconButton(
                              icon:
                                  const Icon(Icons.close, color: Colors.white),
                              onPressed: () {
                                setState(() {
                                  _isSidebarOpen = false;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              _createNewConversation();
                              setState(() {
                                _isSidebarOpen = false;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add, size: 20),
                                const SizedBox(width: 8),
                                Text('newChat'.tr(context),
                                    style: const TextStyle(fontSize: 16)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Divider(),
                      Expanded(
                        child: _conversations
                                .where((conv) => conv.messages.isNotEmpty)
                                .isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_outline,
                                      size: 48,
                                      color: AppTheme.textTertiary
                                          .withOpacity(0.5),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'noConversations'.tr(context),
                                      style: const TextStyle(
                                        color: AppTheme.textTertiary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'startNewChat'.tr(context),
                                      style: const TextStyle(
                                        color: AppTheme.textTertiary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                itemCount: _conversations.length,
                                itemBuilder: (context, index) {
                                  final conversation = _conversations[index];
                                  if (conversation.messages.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  final isSelected =
                                      _currentConversationIndex == index;
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 6),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppTheme.primary.withOpacity(0.1)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: ListTile(
                                            dense: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 0),
                                            title: Text(
                                              conversation.title,
                                              style: TextStyle(
                                                color: isSelected
                                                    ? AppTheme.primary
                                                    : AppTheme.textPrimary,
                                                fontWeight: isSelected
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontSize: 13,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              softWrap: false,
                                            ),
                                            onTap: () {
                                              setState(() {
                                                _currentConversationIndex =
                                                    index;
                                                _isSidebarOpen = false;
                                              });
                                            },
                                          ),
                                        ),
                                        SizedBox(
                                          width: 48,
                                          height: 48,
                                          child: IconButton(
                                            icon: Icon(
                                              Icons.delete_outline,
                                              size: 18,
                                              color: isSelected
                                                  ? AppTheme.primary
                                                  : AppTheme.textTertiary,
                                            ),
                                            onPressed: () {
                                              _deleteConversation(index);
                                            },
                                            splashRadius: 20,
                                            padding: EdgeInsets.zero,
                                            constraints:
                                                const BoxConstraints.tightFor(
                                                    width: 48, height: 48),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isSending)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.primary,
                ),
              ),
            ),
        ],
      ),
    ),
    ));
  }

  Widget _buildInputArea() {
    bool isWide = MediaQuery.of(context).size.width > 600;
    final sendButtonColor =
        _isSending ? AppTheme.textTertiary : AppTheme.primaryDark;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        MediaQuery.of(context).padding.bottom +
            MediaQuery.of(context).viewInsets.bottom +
            8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isWide ? 800 : double.infinity),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_circle_outline,
                      color: AppTheme.textSecondary),
                  onPressed: () {},
                  constraints:
                      const BoxConstraints(minWidth: 40, minHeight: 40),
                  padding: const EdgeInsets.all(8),
                  splashRadius: 20,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 0),
                    child: TextField(
                      focusNode: _messageFocusNode,
                      controller: _messageController,
                      enabled: !_isSending,
                      decoration: InputDecoration(
                        hintText: 'typeClinicalQuery'.tr(context),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  decoration: BoxDecoration(
                    color: sendButtonColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: _isSending ? null : _sendMessage,
                    constraints:
                        const BoxConstraints(minWidth: 40, minHeight: 40),
                    padding: const EdgeInsets.all(8),
                    splashRadius: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChatConversation {
  final String id;
  String title;
  List<Message> messages;
  final DateTime createdAt;
  DateTime updatedAt;

  ChatConversation({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'messages': messages.map((msg) => msg.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ChatConversation.fromMap(Map<String, dynamic> map) {
    return ChatConversation(
      id: map['id'],
      title: map['title'],
      messages:
          (map['messages'] as List).map((msg) => Message.fromMap(msg)).toList(),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }
}
