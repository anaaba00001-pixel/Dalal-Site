import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/spot.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/feedback.dart';
import '../../widgets/photo_picker.dart';

/// A review form. Returns `(rating, comment, photos)` to the caller, which owns
/// the persistence + aggregate-rating update.
class AddReviewScreen extends StatefulWidget {
  final Spot spot;
  const AddReviewScreen({super.key, required this.spot});

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  double _rating = 0;
  final _comment = TextEditingController();
  List<String> _photos = [];
  final _openedAt = DateTime.now();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    if (_rating == 0) {
      AppSnackbar.error(context, 'Tap the stars to rate this spot.');
      return;
    }
    final comment = _comment.text.trim();
    if (comment.length < 3 || comment.length > 1000) {
      AppSnackbar.error(context, 'اكتب مراجعة من 3 إلى 1000 حرف.');
      return;
    }
    if (DateTime.now().difference(_openedAt) < const Duration(seconds: 2)) {
      AppSnackbar.error(context, 'تم الإرسال بسرعة غير معتادة. حاول مجددًا.');
      return;
    }
    Navigator.pop(context, (_rating, comment, _photos));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Write a review')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.spot.name, style: text.titleLarge),
            Text(widget.spot.location, style: text.bodySmall),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      iconSize: 40,
                      onPressed: () => setState(() => _rating = i.toDouble()),
                      icon: Icon(
                        _rating >= i
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: AppColors.amber,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _comment,
              label: 'Your review',
              hint: 'What made this place special?',
              maxLines: 5,
              maxLength: 1000,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Add photos (optional)', style: text.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            PhotoPickerRow(
              photos: _photos,
              onChanged: (p) => setState(() => _photos = p),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              'Post review',
              icon: Icons.send_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
