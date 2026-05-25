import 'package:flutter/material.dart';
import 'package:ai_app/screens/ai_chat_screen.dart';
import 'package:ai_app/screens/modules_screen.dart';
import 'package:ai_app/screens/settings_screen.dart';
import 'package:ai_app/widgets/bottom_nav_bar.dart';

class MainNavigationScreen extends StatefulWidget {
  final Function(Locale) onLanguageChange;
  const MainNavigationScreen({super.key, required this.onLanguageChange});

  @override
  State<MainNavigationScreen> createState() => MainNavigationScreenState();
}

class MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late GlobalKey<AIChatScreenState> _aiChatKey;
  static MainNavigationScreenState? _instance;

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _instance = this;
    _aiChatKey = GlobalKey<AIChatScreenState>();
    _screens.addAll([
      AIChatScreen(key: _aiChatKey, onLanguageChange: widget.onLanguageChange),
      const ModulesScreen(),
      SettingsScreen(onLanguageChange: widget.onLanguageChange),
    ]);
  }

  @override
  void dispose() {
    _instance = null;
    super.dispose();
  }

  static MainNavigationScreenState? get instance => _instance;

  void switchToAIChat(String message) {
    setState(() {
      _currentIndex = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _aiChatKey.currentState?.setInitialMessage(message);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
