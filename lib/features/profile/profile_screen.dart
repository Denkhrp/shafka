import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/services/crash_reporting.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/user_text.dart';
import '../../core/widgets/widgets.dart';
import '../../state/auth_provider.dart';
import '../../state/profile_provider.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

/// Профіль: дані беруться з ProfileProvider (Consumer перебудовує лише вміст).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const AppTopBar(title: 'Профіль', showBack: false),
          Expanded(
            child: Consumer<ProfileProvider>(
              builder: (context, state, _) {
                final profile = state.profile;
                final name = profile?.name ?? '';
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Column(
                    children: [
                      UserAvatar(
                        initials: initialsOf(name),
                        imageUrl: profile?.photoUrl,
                        size: 88,
                      ),
                      const SizedBox(height: 16),
                      Text(name, style: AppText.title),
                      const SizedBox(height: 8),
                      Text(profile?.email ?? '', style: AppText.caption),
                      const SizedBox(height: 24),
                      MenuCard(rows: [
                        MenuRow(
                          icon: Icons.edit,
                          label: 'Редагувати профіль',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              settings: const RouteSettings(name: 'edit_profile'),
                              builder: (_) => const EditProfileScreen(),
                            ),
                          ),
                        ),
                        MenuRow(
                          icon: Icons.lock,
                          label: 'Змінити пароль',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              settings: const RouteSettings(name: 'change_password'),
                              builder: (_) => const ChangePasswordScreen(),
                            ),
                          ),
                        ),
                        MenuRow(
                          icon: Icons.arrow_back,
                          label: 'Вийти з акаунту',
                          destructive: true,
                          // AuthGate відкриє екран входу
                          onTap: () => context.read<AuthProvider>().signOut(),
                        ),
                      ]),
                      const SizedBox(height: 24),
                      // Поточна конфігурація збірки (dev / prod).
                      Builder(builder: (context) {
                        final config = context.read<AppConfig>();
                        return Text(
                          '${config.appName} \u00B7 середовище: ${config.label}',
                          style: AppText.caption,
                        );
                      }),
                      // ТИМЧАСОВО: для демонстрації Crashlytics у звіті.
                      AppTextButton(
                        label: 'Згенерувати тестову помилку',
                        onPressed: CrashReporting.generateTestCrash,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
