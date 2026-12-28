import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/utils/share_helper.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import 'quiz_models.dart';

/// Displays quiz score, percentage, correct/incorrect breakdown, answer review,
/// retry action, and a downloadable Cashora completion certificate.
class QuizResultsView extends StatefulWidget {
  const QuizResultsView({
    super.key,
    required this.summary,
    required this.onRetry,
    required this.onChangeDifficulty,
    this.onRetryIncorrect,
  });

  final QuizResultSummary summary;
  final VoidCallback onRetry;
  final VoidCallback onChangeDifficulty;
  final VoidCallback? onRetryIncorrect;

  @override
  State<QuizResultsView> createState() => _QuizResultsViewState();
}

class _QuizResultsViewState extends State<QuizResultsView> {
  final GlobalKey _certificateKey = GlobalKey();
  bool _showReview = false;
  bool _isSaving = false;
  String? _savedPath;

  Future<void> _downloadCertificate() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final boundary = _certificateKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();
      final filename =
          'cashora_certificate_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${Directory.systemTemp.path}${Platform.pathSeparator}$filename');
      await file.writeAsBytes(bytes);

      if (!mounted) return;
      setState(() => _savedPath = file.path);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Certificate saved: $filename'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = widget.summary;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CashoraCard(
          child: Column(
            children: [
              Icon(
                summary.passed
                    ? Icons.emoji_events_rounded
                    : Icons.school_outlined,
                size: 48,
                color: summary.passed ? AppColors.tealSecondary : AppColors.warning,
              ),
              const SizedBox(height: 10),
              Text(
                summary.modeLabel ?? '${summary.difficulty.label} Quiz Complete',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                '${summary.score} / ${summary.total} (${summary.percentage}%)',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: AppColors.tealSecondary,
                ),
              ),
              if (summary.elapsedSeconds != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Completed in ${summary.elapsedSeconds}s  •  +${summary.score * 10} pts earned',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CashoraBadge(
                    label: '${summary.score} Correct',
                    icon: Icons.check_circle_outline,
                    backgroundColor: AppColors.success.withValues(alpha: 0.14),
                    foregroundColor: AppColors.success,
                  ),
                  const SizedBox(width: 10),
                  CashoraBadge(
                    label: '${summary.incorrectCount} Incorrect',
                    icon: Icons.cancel_outlined,
                    backgroundColor: AppColors.danger.withValues(alpha: 0.14),
                    foregroundColor: AppColors.danger,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            CashoraButton(
              label: _showReview ? 'Hide Answer Review' : 'Review Answers',
              icon: Icons.fact_check_outlined,
              variant: CashoraButtonVariant.primary,
              onPressed: () => setState(() => _showReview = !_showReview),
            ),
            CashoraButton(
              label: 'Retry Quiz',
              icon: Icons.replay_rounded,
              variant: CashoraButtonVariant.secondary,
              onPressed: widget.onRetry,
            ),
            if (summary.incorrectCount > 0 && widget.onRetryIncorrect != null)
              CashoraButton(
                label: 'Retry Incorrect (${summary.incorrectCount})',
                icon: Icons.refresh_rounded,
                variant: CashoraButtonVariant.danger,
                onPressed: widget.onRetryIncorrect,
              ),
            CashoraButton(
              label: 'Change Difficulty',
              variant: CashoraButtonVariant.outline,
              onPressed: widget.onChangeDifficulty,
            ),
          ],
        ),
        if (_showReview) ...[
          const SizedBox(height: 16),
          Text('Answer Review', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...summary.records.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final record = entry.value;
            final q = record.question;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CashoraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          record.isCorrect
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: record.isCorrect
                              ? AppColors.success
                              : AppColors.danger,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Q$idx. ${q.question}',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your answer: ${q.options[record.selectedIndex]}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: record.isCorrect
                            ? AppColors.success
                            : AppColors.danger,
                      ),
                    ),
                    if (!record.isCorrect) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Correct answer: ${q.options[q.correctIndex]}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      q.explanation,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
        const SizedBox(height: 18),
        Text('Completion Certificate', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        RepaintBoundary(
          key: _certificateKey,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyPrimary, AppColors.navyContainer],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.tealAccent, width: 2),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  size: 40,
                  color: AppColors.tealAccent,
                ),
                const SizedBox(height: 8),
                const Text(
                  'CASHORA ATM SAFETY CERTIFICATE',
                  style: TextStyle(
                    color: AppColors.tealAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Certificate of Completion',
                  style: TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Successfully completed the ${summary.difficulty.label} ATM Safety Assessment with a score of ${summary.percentage}%.',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                CashoraBadge(
                  label: summary.passed ? 'Certified Safe' : 'Completed',
                  backgroundColor: Colors.white24,
                  foregroundColor: AppColors.pureWhite,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        CashoraButton(
          label: _isSaving ? 'Saving Certificate...' : 'Download Certificate',
          icon: Icons.download_rounded,
          variant: CashoraButtonVariant.secondary,
          isFullWidth: true,
          onPressed: _isSaving ? null : _downloadCertificate,
        ),
        const SizedBox(height: 10),
        CashoraButton(
          label: 'Share Quiz Achievement',
          icon: Icons.share_outlined,
          variant: CashoraButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => ShareHelper.shareText(
            context,
            label: 'Quiz Achievement',
            text:
                'I scored ${summary.percentage}% on the Cashora ${summary.difficulty.label} ATM Safety Quiz!',
          ),
        ),
        if (_savedPath != null) ...[
          const SizedBox(height: 8),
          Text(
            'Saved to: $_savedPath',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
