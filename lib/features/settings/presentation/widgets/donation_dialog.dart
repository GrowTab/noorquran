import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

/// A single bank detail (e.g. "Account Number") shown inside [DonationInfoCard],
/// with its own copy-to-clipboard action.
class _DonationField {
  const _DonationField(this.label, this.value);

  final String label;
  final String value;
}

const _bankName = 'Meezan Bank';
const _accountHolder = 'Pirzada Jahanzaib';
const _accountNumber = '02140103585750';
const _iban = 'PK80MEZN0002140103585750';

const _donationFields = [
  _DonationField('Bank Name', _bankName),
  _DonationField('Account Holder', _accountHolder),
  _DonationField('Account Number', _accountNumber),
  _DonationField('IBAN', _iban),
];

String get _allDonationDetailsText => _donationFields.map((f) => '${f.label}: ${f.value}').join('\n');

/// Copies [text] to the clipboard and shows a friendly confirmation snackbar.
Future<void> _copyToClipboard(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;

  final theme = Theme.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: theme.colorScheme.primary,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
        margin: EdgeInsets.all(AppSpacing.lg),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: AppSpacing.sm),
            const Text('Copied to clipboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
}

/// Shows the "Support Development" donation dialog with a smooth fade + scale
/// entrance, matching the app's Islamic-green premium visual language.
Future<void> showDonationDialog(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Support Development',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, animation, secondaryAnimation) => const DonationDialog(),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: Tween(begin: 0.85, end: 1.0).animate(curved), child: child),
      );
    },
  );
}

/// A row displaying a single donation detail (label + value) with a copy
/// button, used inside [DonationInfoCard].
class CopyTile extends StatelessWidget {
  const CopyTile({super.key, required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: theme.colorScheme.primary),
            SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                SizedBox(height: AppSpacing.xs / 2),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.2),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy $label',
            onPressed: () => _copyToClipboard(context, value),
            icon: Icon(Icons.copy_rounded, size: 19, color: theme.colorScheme.primary),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.smRadius),
            ),
          ),
        ],
      ),
    );
  }
}

/// Glassmorphism-style card listing every donation/bank field as a
/// [CopyTile], separated by subtle dividers.
class DonationInfoCard extends StatelessWidget {
  const DonationInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumCard(
      glass: true,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _donationFields.length; i++) ...[
            CopyTile(
              label: _donationFields[i].label,
              value: _donationFields[i].value,
              icon: switch (_donationFields[i].label) {
                'Bank Name' => Icons.account_balance_rounded,
                'Account Holder' => Icons.person_outline_rounded,
                'Account Number' => Icons.tag_rounded,
                _ => Icons.qr_code_rounded,
              },
            ),
            if (i != _donationFields.length - 1) Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.4)),
          ],
        ],
      ),
    );
  }
}

/// The "Support Development" donation dialog: a gradient header with a
/// gently pulsing heart, a warm message, the bank details in
/// [DonationInfoCard], and "Copy All Details" / "Donate Later" actions.
///
/// Present it with [showDonationDialog] rather than constructing directly,
/// so the fade + scale entrance transition is applied consistently.
class DonationDialog extends StatelessWidget {
  const DonationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mediaWidth = MediaQuery.sizeOf(context).width;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xxl),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: mediaWidth > 480 ? 440 : mediaWidth),
        child: Material(
          color: theme.colorScheme.surface,
          borderRadius: AppRadius.xlRadius,
          clipBehavior: Clip.antiAlias,
          elevation: 12,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DonationHeader(isDark: isDark),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'If you enjoy using this Quran app and would like to support its continued '
                        'development, maintenance, and future improvements, you are welcome to make a '
                        'voluntary donation.',
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                      SizedBox(height: AppSpacing.md),
                      Text(
                        'Your support helps keep the app free and allows ongoing updates for the '
                        'benefit of everyone.',
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                      SizedBox(height: AppSpacing.md),
                      Text(
                        'May Allah reward you for your generosity.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xl),
                      const DonationInfoCard(),
                      SizedBox(height: AppSpacing.xl),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
                        ),
                        child: const Text('Donate Later', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      SizedBox(height: AppSpacing.sm),
                      OutlinedButton.icon(
                        onPressed: () => _copyToClipboard(context, _allDonationDetailsText),
                        icon: const Icon(Icons.copy_all_rounded, size: 18),
                        label: const Text('Copy All Details'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.primary,
                          side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.4)),
                          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonationHeader extends StatelessWidget {
  const _DonationHeader({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [theme.colorScheme.primary.withValues(alpha: 0.35), theme.colorScheme.primary.withValues(alpha: 0.08)]
              : [theme.colorScheme.primary, theme.colorScheme.primary.withValues(alpha: 0.75)],
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.volunteer_activism_rounded, color: Colors.white, size: 32)
                .animate(onPlay: (controller) => controller.repeat(reverse: true))
                .scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.14, 1.14),
                  duration: 900.ms,
                  curve: Curves.easeInOut,
                ),
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            '❤️ Support Development',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}
