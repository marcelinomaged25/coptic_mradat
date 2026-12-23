import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';

/// Screen 6: الإعدادات — theme (light/dark/system), text size (3 steps),
/// default playback speed, clear listening history, and about.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditorialHeader(
            kicker: 'تخصيص القراءة والاستماع',
            title: 'الإعدادات',
            trailing: CopticIcon(
              CopticSvgs.settings,
              size: 22,
              color: p.gold,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 36),
              children: [
                // 1. Theme
                _SettingBlock(
                  title: 'المظهر',
                  subtitle: 'ورق دافئ للنهار أو حبر داكن للقداسات المبكرة',
                  child: _SegmentedChoice<ThemeMode>(
                    value: settings.themeMode,
                    items: const [
                      (label: 'فاتح', value: ThemeMode.light),
                      (label: 'داكن', value: ThemeMode.dark),
                      (label: 'تلقائي', value: ThemeMode.system),
                    ],
                    onChanged: settingsNotifier.setThemeMode,
                  ),
                ),
                Divider(height: 1, color: p.hairline),

                // 2. Text size (3 steps) + live Naskh preview
                _SettingBlock(
                  title: 'حجم خط المردّات',
                  subtitle: 'خط النسخ للقراءة أثناء الترتيل داخل الهيكل',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SegmentedChoice<int>(
                        value: settings.textSizeStep,
                        items: const [
                          (label: 'صغير', value: 0),
                          (label: 'متوسط', value: 1),
                          (label: 'كبير', value: 2),
                        ],
                        onChanged: settingsNotifier.setTextSizeStep,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: p.surfaceAlt,
                          border: Border.all(color: p.hairline, width: 1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          'للصلاة قفوا — إيبى إبروس إفكى إستاثيتيه',
                          style: AppTheme.chantTextStyle(
                            context,
                            sizeStep: settings.textSizeStep,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: p.hairline),

                // 3. Default Speed
                _SettingBlock(
                  title: 'السرعة الافتراضية للتشغيل',
                  subtitle: 'تُطبّق تلقائياً عند بدء أي مردّ أو قسم جديد',
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: _SegmentedChoice<double>(
                      value: settings.defaultSpeed,
                      items: [
                        (label: formatSpeedLatin(0.75), value: 0.75),
                        (label: formatSpeedLatin(1.0), value: 1.0),
                        (label: formatSpeedLatin(1.25), value: 1.25),
                      ],
                      onChanged: (spd) {
                        settingsNotifier.setDefaultSpeed(spd);
                        ref.read(audioHandlerProvider).setSpeed(spd);
                      },
                    ),
                  ),
                ),
                Divider(height: 1, color: p.hairline),

                // 4. Clear Listening History
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.pageMargin,
                    vertical: 18,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('مسح سجل الاستماع',
                                style: textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              'يمسح مواضع التوقف السابقة ولا يؤثر على المفضلة',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: () => _confirmClearHistory(context, ref),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: p.oxblood, width: 1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            'مسح',
                            style: textTheme.labelLarge?.copyWith(
                              color: p.oxblood,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: p.hairline),

                // 5. About
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    22,
                    AppTheme.pageMargin,
                    12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'عن التطبيق',
                        style: textTheme.titleMedium?.copyWith(color: p.gold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'مردات وألحان الشماس — الإصدار 1.0.0',
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'كتاب صوتي ونصّي لمردّات الشماس داخل الهيكل ودليل مصوّر للطقوس الكنسية القبطية الأرثوذكسية. يعمل التطبيق بالكامل بدون إنترنت ولا يطلب أي صلاحية للشبكة.',
                        style: textTheme.bodyMedium?.copyWith(height: 1.7),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'التسجيلات الصوتية بصوت المعلم جاد لويس (للاستخدام الشخصي والخدمة الكنسية).',
                        style: textTheme.labelSmall?.copyWith(height: 1.6),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearHistory(BuildContext context, WidgetRef ref) async {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.background,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Text('مسح سجل الاستماع؟', style: textTheme.titleLarge),
        content: Text(
          'سيتم إعادة تعيين موضع التوقف لجميع المردّات ولن تتأثر قائمة المفضلة.',
          style: textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('إلغاء', style: TextStyle(color: p.inkSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('مسح السجل', style: TextStyle(color: p.oxblood)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(progressProvider.notifier).clearHistory();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: p.ink,
            content: Text(
              'تم مسح سجل الاستماع',
              style: TextStyle(
                fontFamily: AppTheme.uiFont,
                color: p.background,
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}

class _SettingBlock extends StatelessWidget {
  const _SettingBlock({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.pageMargin,
        vertical: 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(subtitle, style: textTheme.bodyMedium),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SegmentedChoice<T> extends StatelessWidget {
  const _SegmentedChoice({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<({String label, T value})> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: () => onChanged(items[i].value),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: items[i].value == value
                      ? p.activeTint
                      : Colors.transparent,
                  border: Border.all(
                    color: items[i].value == value ? p.gold : p.hairline,
                    width: items[i].value == value ? 1.4 : 1,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  items[i].label,
                  style: textTheme.labelLarge?.copyWith(
                    color: items[i].value == value ? p.gold : p.inkSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
