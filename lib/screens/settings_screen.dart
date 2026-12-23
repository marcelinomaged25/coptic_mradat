import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';
import '../widgets/figma_surfaces.dart';

/// الإعدادات — Figma frosted glass setting panels.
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
          const EditorialHeader(
            kicker: 'تخصيص القراءة والاستماع',
            title: 'الإعدادات',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pageMargin,
                8,
                AppTheme.pageMargin,
                110,
              ),
              children: [
                // 1. Theme
                FigmaGlassCard(
                  borderRadius: 22,
                  padding: const EdgeInsets.all(18),
                  child: _SettingBlock(
                    title: 'المظهر',
                    subtitle: 'ورق دافئ وذهبي للنهار أو ليلي هادئ',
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
                ),
                const SizedBox(height: 14),

                // 2. Text size (3 steps) + live Naskh preview
                FigmaGlassCard(
                  borderRadius: 22,
                  padding: const EdgeInsets.all(18),
                  child: _SettingBlock(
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
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: p.searchFill,
                            border: Border.all(color: p.glassBorder, width: 1),
                            borderRadius: BorderRadius.circular(14),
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
                ),
                const SizedBox(height: 14),

                // 3. Default Speed
                FigmaGlassCard(
                  borderRadius: 22,
                  padding: const EdgeInsets.all(18),
                  child: _SettingBlock(
                    title: 'السرعة الافتراضية للتشغيل',
                    subtitle: 'تُطبّق تلقائياً عند تشغيل أي مردّ',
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
                ),
                const SizedBox(height: 14),

                // 4. Clear Listening History
                FigmaGlassCard(
                  borderRadius: 22,
                  padding: const EdgeInsets.all(18),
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
                              'يعيد تعيين مواضع التشغيل ولا يؤثر على المفضلة',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _confirmClearHistory(context, ref),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: p.oxblood.withValues(alpha: 0.14),
                            border: Border.all(
                              color: p.oxblood.withValues(alpha: 0.6),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'مسح',
                            style: textTheme.labelLarge
                                ?.copyWith(color: p.oxblood),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 5. About
                FigmaGlassCard(
                  borderRadius: 22,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'عن التطبيق',
                        style: textTheme.titleMedium
                            ?.copyWith(color: p.cyanAccent),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'مردات وألحان الشماس — الإصدار 1.0.0',
                        style: textTheme.bodyLarge
                            ?.copyWith(fontWeight: FontWeight.w600),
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
        backgroundColor: p.bgTop,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('مسح سجل الاستماع؟', style: textTheme.titleLarge),
        content: Text(
          'سيتم إعادة تعيين مواضع التشغيل لجميع المردّات ولن تتأثر قائمة المفضلة.',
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
            backgroundColor: p.cardStart,
            content: const Text(
              'تم مسح سجل الاستماع',
              style: TextStyle(
                fontFamily: AppTheme.uiFont,
                color: Colors.white,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(subtitle, style: textTheme.bodyMedium),
        const SizedBox(height: 14),
        child,
      ],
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
              borderRadius: BorderRadius.circular(18),
              onTap: () => onChanged(items[i].value),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: items[i].value == value
                      ? p.activeAccent
                      : p.searchFill,
                  border: Border.all(
                    color: items[i].value == value
                        ? Colors.white.withValues(alpha: 0.35)
                        : p.glassBorder,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  items[i].label,
                  style: textTheme.labelLarge?.copyWith(
                    color: items[i].value == value
                        ? Colors.white
                        : p.inkSecondary,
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
