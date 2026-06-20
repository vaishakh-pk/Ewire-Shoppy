import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../shared/widgets/app_logo.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDarkSelected = themeMode == ThemeMode.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header matching Discover styling
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Profile',
                          style: GoogleFonts.poppins(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage your preferences & settings',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                children: [
                  // Appearance section
          _SectionLabel('Appearance'),
          _SettingCard(
            children: [
              _ToggleTile(
                icon: LucideIcons.moon,
                iconBg: const Color(0xFF1F2937),
                iconColor: Colors.white,
                title: 'Dark Mode',
                value: isDarkSelected,
                onChanged: (_) =>
                    ref.read(themeProvider.notifier).toggleTheme(),
              ),
            ],
          ),

          const SizedBox(height: 20),
          _SectionLabel('Preferences'),
          _SettingCard(
            children: [
              _ArrowTile(
                icon: LucideIcons.languages,
                iconBg: const Color(0xFF3B82F6),
                title: 'Language',
                trailing: 'English',
              ),
              Divider(height: 1, color: context.borderColor),
              _ArrowTile(
                icon: LucideIcons.dollarSign,
                iconBg: const Color(0xFF10B981),
                title: 'Currency',
                trailing: 'INR - ₹',
              ),
            ],
          ),

          const SizedBox(height: 20),
          _SectionLabel('Legal'),
          _SettingCard(
            children: [
              _ArrowTile(
                icon: LucideIcons.shieldCheck,
                iconBg: const Color(0xFF8B5CF6),
                title: 'Privacy Policy',
              ),
              Divider(height: 1, color: context.borderColor),
              _ArrowTile(
                icon: LucideIcons.fileText,
                iconBg: const Color(0xFF6C35E8),
                title: 'Terms & Conditions',
              ),
            ],
          ),

          const SizedBox(height: 20),
          _SectionLabel('More'),
          _SettingCard(
            children: [
              _ArrowTile(
                icon: LucideIcons.star,
                iconBg: const Color(0xFFF59E0B),
                title: 'Rate Ewire Shoppy',
              ),
              Divider(height: 1, color: context.borderColor),
              _ArrowTile(
                icon: LucideIcons.info,
                iconBg: const Color(0xFF06B6D4),
                title: 'About Us',
              ),
            ],
          ),

          const SizedBox(height: 32),

          // App version
          Center(
            child: Column(
              children: [
                const AppLogo(size: 56, borderRadius: 14),
                const SizedBox(height: 12),
                const Text(
                  'Ewire Shoppy',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version ${AppConstants.appVersion}',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ProfileLink(
                      label: 'GitHub',
                      url: 'https://github.com/vaishakh-pk',
                    ),
                    _ProfileLink(
                      label: 'LinkedIn',
                      url: 'https://www.linkedin.com/in/vaishakh-pk',
                    ),
                    _ProfileLink(
                      label: 'Portfolio',
                      url: 'https://vaishakhpk.com',
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    ),
  ],
),
),
    );
  }
}

class _ProfileLink extends StatelessWidget {
  final String label;
  final String url;

  const _ProfileLink({
    required this.label,
    required this.url,
  });

  Future<void> _openLink(BuildContext context) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open $label')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open $label')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openLink(context),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.primary.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.lightTextSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(children: children),
    );
  }
}

class _ArrowTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String? trailing;

  const _ArrowTile({
    required this.icon,
    required this.iconBg,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null)
            Text(
              trailing!,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.5),
              ),
            ),
          const SizedBox(width: 4),
          Icon(
            LucideIcons.chevronRight,
            size: 16,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.4),
          ),
        ],
      ),
      onTap: () {},
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      secondary: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      value: value,
      activeThumbColor: AppColors.primary,
      onChanged: onChanged,
    );
  }
}
