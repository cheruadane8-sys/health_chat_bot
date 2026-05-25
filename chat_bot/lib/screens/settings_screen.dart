import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_app/localization/app_localizations.dart';
import 'package:ai_app/theme/app_theme.dart';
import 'package:ai_app/utils/constants.dart';
import 'package:ai_app/screens/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  final Function(Locale) onLanguageChange;
  const SettingsScreen({super.key, required this.onLanguageChange});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String selectedLanguage = 'English';

  @override
  void initState() {
    super.initState();
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    String savedLanguage =
        prefs.getString('selected_display_language') ?? 'English';
    setState(() {
      selectedLanguage = savedLanguage;
    });
  }

  String _getTranslatedLanguageName(String languageKey) {
    switch (languageKey) {
      case 'English':
        return 'englishLanguage'.tr(context);
      case 'አማርኛ':
        return 'amharicLanguage'.tr(context);
      case 'Afaan Oromoo':
        return 'afaanOromooLanguage'.tr(context);
      default:
        return languageKey;
    }
  }

  void _changeLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });

    Locale locale;
    switch (language) {
      case 'አማርኛ':
        locale = const Locale('am');
        break;
      case 'Afaan Oromoo':
        locale = const Locale('om');
        break;
      default:
        locale = const Locale('en');
    }
    widget.onLanguageChange(locale);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_display_language', language);
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (context) =>
              LoginScreen(onLanguageChange: widget.onLanguageChange)),
    );
  }

  void _showHelpAndSupport() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.7,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('helpAndSupport'.tr(context),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary)),
                    IconButton(
                        icon: const Icon(Icons.close,
                            color: AppTheme.textTertiary),
                        onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHelpSection(
                            icon: Icons.contact_support,
                            title: 'contactUs'.tr(context),
                            content: 'contactUsContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildHelpSection(
                            icon: Icons.question_answer,
                            title: 'faq'.tr(context),
                            content: 'faqContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildHelpSection(
                            icon: Icons.bug_report,
                            title: 'reportIssue'.tr(context),
                            content: 'reportIssueContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildHelpSection(
                            icon: Icons.feedback,
                            title: 'sendFeedback'.tr(context),
                            content: 'sendFeedbackContent'.tr(context)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.7,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('termsOfService'.tr(context),
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary)),
                    IconButton(
                        icon: const Icon(Icons.close,
                            color: AppTheme.textTertiary),
                        onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTermsSection(
                            title: 'acceptanceOfTerms'.tr(context),
                            content: 'acceptanceOfTermsContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildTermsSection(
                            title: 'medicalDisclaimer'.tr(context),
                            content: 'medicalDisclaimerContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildTermsSection(
                            title: 'userResponsibilities'.tr(context),
                            content: 'userResponsibilitiesContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildTermsSection(
                            title: 'privacyDataCollection'.tr(context),
                            content:
                                'privacyDataCollectionContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildTermsSection(
                            title: 'acceptableUsePolicy'.tr(context),
                            content: 'acceptableUsePolicyContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildTermsSection(
                            title: 'intellectualProperty'.tr(context),
                            content: 'intellectualPropertyContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildTermsSection(
                            title: 'limitationOfLiability'.tr(context),
                            content:
                                'limitationOfLiabilityContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildTermsSection(
                            title: 'modificationsToService'.tr(context),
                            content:
                                'modificationsToServiceContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildTermsSection(
                            title: 'termination'.tr(context),
                            content: 'terminationContent'.tr(context)),
                        const SizedBox(height: 16),
                        _buildTermsSection(
                            title: 'contactInformation'.tr(context),
                            content: 'contactInformationContent'.tr(context)),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12)),
                          child: Text('lastUpdated'.tr(context),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                  fontStyle: FontStyle.italic)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHelpSection(
      {required IconData icon,
      required String title,
      required String content}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 20, color: AppTheme.primary)),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary))),
            ],
          ),
          const SizedBox(height: 12),
          Text(content,
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary, height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildTermsSection({required String title, required String content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary)),
        const SizedBox(height: 8),
        Text(content,
            style: const TextStyle(
                fontSize: 13, color: AppTheme.textSecondary, height: 1.5)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: Text('settings'.tr(context))),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isWide = constraints.maxWidth > 600;
          return Center(
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(maxWidth: isWide ? 600 : double.infinity),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text('preferences'.tr(context),
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textSecondary,
                          letterSpacing: 1.2)),
                  const SizedBox(height: 12),
                  _buildLanguageCard(),
                  const SizedBox(height: 32),
                  Text('support'.tr(context),
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textSecondary,
                          letterSpacing: 1.2)),
                  const SizedBox(height: 12),
                  _buildSupportCard(
                      icon: Icons.help_outline,
                      title: 'helpAndSupport'.tr(context),
                      onTap: _showHelpAndSupport),
                  const SizedBox(height: 12),
                  _buildSupportCard(
                      icon: Icons.description_outlined,
                      title: 'termsOfService'.tr(context),
                      onTap: _showTermsOfService),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.border,
                        foregroundColor: AppTheme.error,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.logout),
                          const SizedBox(width: 12),
                          Text('logout'.tr(context),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold))
                        ]),
                  ),
                  const SizedBox(height: 40),
                  Text('${'appVersion'.tr(context)} ${AppConstants.appVersion}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textTertiary,
                          letterSpacing: 0.5)),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLanguageCard() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border)),
      child: Column(
        children: [
          ListTile(
              leading: const CircleAvatar(
                  backgroundColor: Color(0xFFCCFBF1),
                  child: Icon(Icons.translate, color: AppTheme.primaryLight)),
              title: Text('language'.tr(context),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.keyboard_arrow_down)),
          const Divider(height: 1, indent: 70),
          _buildLanguageOption('English'),
          _buildLanguageOption('አማርኛ'),
          _buildLanguageOption('Afaan Oromoo'),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(String languageKey) {
    String displayName = _getTranslatedLanguageName(languageKey);
    bool isSelected = selectedLanguage == languageKey;
    return InkWell(
      onTap: () => _changeLanguage(languageKey),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const SizedBox(width: 54),
            Expanded(
                child: Text(displayName,
                    style: TextStyle(
                        fontSize: 16,
                        color: isSelected
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal))),
            Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                        width: isSelected ? 6 : 2))),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportCard(
      {required IconData icon,
      required String title,
      required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border)),
      child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
              backgroundColor: AppTheme.borderLight,
              child: Icon(icon, color: AppTheme.textSecondary)),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing:
              const Icon(Icons.chevron_right, color: AppTheme.textTertiary)),
    );
  }
}
