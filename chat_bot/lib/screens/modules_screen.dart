import 'package:flutter/material.dart';
import 'package:ai_app/localization/app_localizations.dart';
import 'package:ai_app/theme/app_theme.dart';
import 'package:ai_app/widgets/module_card.dart';
import 'package:ai_app/widgets/packages_dialog.dart';
import 'package:ai_app/screens/main_navigation_screen.dart';

class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  void _showPackagesDialog(
      BuildContext context, String titleKey, List<String> packageKeys) {
    final mainNavState = MainNavigationScreenState.instance;

    List<String> translatedPackages =
        packageKeys.map((key) => key.tr(context)).toList();

    PackagesDialog.show(
      context,
      titleKey.tr(context),
      translatedPackages,
      onPackageSelected: (String selectedPackage) {
        if (mainNavState != null) {
          mainNavState.switchToAIChat(selectedPackage);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('appName'.tr(context)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.borderLight, height: 1),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isWide = constraints.maxWidth > 600;
          return Center(
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(maxWidth: isWide ? 800 : double.infinity),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text('modules'.tr(context),
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.5)),
                  const SizedBox(height: 24),
                  ModuleCard(
                    icon: Icons.groups_outlined,
                    title: 'familyHealth'.tr(context),
                    description: 'familyHealthDesc'.tr(context),
                    tag: 'packages'.tr(context),
                    onTap: () => _showPackagesDialog(
                      context,
                      'familyHealthPackages',
                      [
                        'maternalChildHealth',
                        'familyPlanning',
                        'immunization',
                        'nutritionGuidance',
                        'adolescentReproductiveHealth'
                      ],
                    ),
                  ),
                  ModuleCard(
                    icon: Icons.school_outlined,
                    title: 'healthEducation'.tr(context),
                    description: 'healthEducationDesc'.tr(context),
                    tag: 'packages'.tr(context),
                    onTap: () => _showPackagesDialog(
                      context,
                      'healthEducationPackages',
                      [
                        'healthCommunication',
                        'diseaseAwareness',
                        'preventionStrategies',
                        'communicationHealth',
                        'healthPromotion'
                      ],
                    ),
                  ),
                  ModuleCard(
                    icon: Icons.sanitizer_outlined,
                    title: 'hygieneSanitation'.tr(context),
                    description: 'hygieneSanitationDesc'.tr(context),
                    tag: 'packages'.tr(context),
                    onTap: () => _showPackagesDialog(
                      context,
                      'hygienePackages',
                      [
                        'safeExcretaDisposal',
                        'wasteManagement',
                        'waterSupplySafety',
                        'foodHygiene',
                        'personalHygiene'
                      ],
                    ),
                  ),
                  ModuleCard(
                    icon: Icons.add_moderator_outlined,
                    title: 'diseasePrevention'.tr(context),
                    description: 'diseasePreventionDesc'.tr(context),
                    tag: 'packages'.tr(context),
                    onTap: () => _showPackagesDialog(
                      context,
                      'diseasePackages',
                      [
                        'hivAidsPrevention',
                        'tuberculosisControl',
                        'malariaManagement',
                        'firstAidEmergency',
                        'infectiousDiseases'
                      ],
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
