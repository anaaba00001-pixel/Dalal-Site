import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../widgets/app_button.dart';
import '../widgets/max_width.dart';

class NotFoundScreen extends StatelessWidget {
  final String? path;
  const NotFoundScreen({super.key, this.path});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: MaxWidthBox(
        maxWidth: 560,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('404', style: TextStyle(fontSize: 76, fontWeight: FontWeight.w900, color: AppColors.coral)),
                const SizedBox(height: AppSpacing.lg),
                Text('الصفحة غير موجودة', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.sm),
                Text('ربما تغيّر الرابط أو كُتب بطريقة غير صحيحة.', style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.xl),
                AppButton('ابدأ الاستكشاف', icon: Icons.travel_explore_rounded, onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
