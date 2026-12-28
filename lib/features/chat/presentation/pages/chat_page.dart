import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/cocinaya_logo.dart';
import '../../../balance/domain/entities/user_balance.dart';
import '../../../balance/presentation/state/balance_providers.dart';
import '../../domain/entities/recipe_generation_result.dart';
import '../../domain/failures/chat_failure.dart';
import '../state/chat_providers.dart';
import '../widgets/ad_reward_sheet.dart';
import '../widgets/recipe_generating_view.dart';
import '../widgets/recipe_generator_options.dart';
import '../widgets/recipe_input_bar.dart';
import '../widgets/recipe_result_view.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _promptController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final SpeechToText _speech = SpeechToText();

  bool _isListening = false;
  bool _speechAvailable = false;
  String _textBeforeSpeech = '';

  @override
  void dispose() {
    _speech.stop();
    _promptController.dispose();
    super.dispose();
  }

  // ── Speech ────────────────────────────────────────────────────────────

  Future<void> _toggleListening() async {
    final l10n = ref.read(l10nProvider);
    final locale = ref.read(localeProvider);

    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    if (!_speechAvailable) {
      _speechAvailable = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            setState(() => _isListening = false);
          }
        },
        onError: (error) {
          debugPrint('Speech recognition error: ${error.errorMsg}');
          if (mounted) setState(() => _isListening = false);
        },
      );
    }

    if (!_speechAvailable) {
      if (mounted) {
        AppToast.warning(context, l10n.speechNotAvailable);
      }
      return;
    }

    _textBeforeSpeech = _promptController.text.trim();
    final speechLocale = locale.languageCode == 'en' ? 'en_US' : 'es_ES';

    setState(() => _isListening = true);
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
        localeId: speechLocale,
      ),
      onResult: (result) {
        final spoken = result.recognizedWords.trim();
        final rawCombined = _textBeforeSpeech.isEmpty
            ? spoken
            : (spoken.isEmpty
                  ? _textBeforeSpeech
                  : '$_textBeforeSpeech $spoken');
        final combined = rawCombined.length > RecipeInputLimits.maxPromptLength
            ? rawCombined.substring(0, RecipeInputLimits.maxPromptLength)
            : rawCombined;
        _promptController.value = TextEditingValue(
          text: combined,
          selection: TextSelection.collapsed(offset: combined.length),
        );
      },
    );
  }

  // ── Image picking ─────────────────────────────────────────────────────

  Future<void> _showImageSourceSheet() async {
    final l10n = ref.read(l10nProvider);
    final colors = context.appColors;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.camera_alt_outlined,
                    color: colors.accent,
                  ),
                  title: Text(l10n.takePhoto),
                  onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
                ),
                ListTile(
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: colors.accent,
                  ),
                  title: Text(l10n.chooseFromGallery),
                  onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null || !mounted) return;
    await _pickImages(source);
  }

  Future<void> _pickImages(ImageSource source) async {
    final l10n = ref.read(l10nProvider);
    final formNotifier = ref.read(recipeGeneratorFormProvider.notifier);

    try {
      if (source == ImageSource.gallery) {
        final files = await _imagePicker.pickMultiImage(
          imageQuality: 85,
          maxWidth: 1600,
        );
        if (files.isNotEmpty) {
          formNotifier.addImages(files.map((e) => e.path).toList());
        }
      } else {
        final file = await _imagePicker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
          maxWidth: 1600,
        );
        if (file != null) formNotifier.addImages([file.path]);
      }
    } catch (error) {
      debugPrint('Image pick error: $error');
      if (mounted) {
        AppToast.error(context, l10n.imagePickError);
      }
    }
  }

  // ── Generate ──────────────────────────────────────────────────────────

  Future<void> _onGeneratePressed() async {
    final l10n = ref.read(l10nProvider);
    final form = ref.read(recipeGeneratorFormProvider);
    final prompt = _promptController.text.trim();

    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
    }

    if (prompt.isEmpty && form.imagePaths.isEmpty) {
      if (!mounted) return;
      AppToast.warning(context, l10n.emptyInputError);
      return;
    }

    final balance = ref.read(balanceNotifierProvider).valueOrNull;
    if (balance != null && !balance.canGenerateRecipe) {
      if (!mounted) return;
      final earned = await AdRewardSheet.show(context);
      if (!mounted || !earned) return;
      AppToast.success(context, l10n.adRewardGranted);
    }

    await ref
        .read(recipeGeneratorNotifierProvider.notifier)
        .generate(prompt: prompt);
  }

  void _onNewRecipe() {
    _promptController.clear();
    ref.read(recipeGeneratorNotifierProvider.notifier).resetSession();
  }

  Future<void> _onSaveRecipe(GeneratedRecipe recipe) async {
    final locale = ref.read(localeProvider);
    await ref
        .read(recipeSaveNotifierProvider.notifier)
        .save(recipe: recipe, languageCode: locale.languageCode);
  }

  Future<void> _onImproveRecipe(String prompt) async {
    await ref
        .read(recipeGeneratorNotifierProvider.notifier)
        .improve(prompt: prompt);
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  String _mapFailureMessage(AppLocalizations l10n, Object error) {
    if (error is ChatFailure) {
      return switch (error.message) {
        'SERVICE_NOT_CONNECTED' => l10n.serviceNotConnected,
        'NETWORK_ERROR' => l10n.networkError,
        'TIMEOUT' => l10n.timeoutError,
        'UNAUTHORIZED' => l10n.unauthorizedError,
        'RATE_LIMIT' => l10n.rateLimitError,
        'SERVER_ERROR' => l10n.serverError,
        'NO_AUTH_SESSION' => l10n.unauthorizedError,
        'NO_CREDITS_LEFT' => l10n.dailyQuotaEmpty,
        _ => error.message,
      };
    }
    return error.toString();
  }

  // ── Build ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final form = ref.watch(recipeGeneratorFormProvider);
    final generationAsync = ref.watch(recipeGeneratorNotifierProvider);
    final isLoading = generationAsync.isLoading;

    // Show snack on generation errors.
    ref.listen<AsyncValue<RecipeGenerationResult?>>(
      recipeGeneratorNotifierProvider,
      (_, next) {
        next.whenOrNull(
          error: (error, _) {
            if (!mounted) return;
            AppToast.error(context, _mapFailureMessage(l10n, error));
          },
        );
      },
    );

    // Show snack on save success or error.
    ref.listen<AsyncValue<bool>>(recipeSaveNotifierProvider, (prev, next) {
      next.whenOrNull(
        data: (saved) {
          if (!mounted || !saved || prev?.valueOrNull == true) return;
          AppToast.success(context, l10n.recipeSavedSuccess);
          _onNewRecipe();
        },
        error: (error, _) {
          if (!mounted) return;
          AppToast.error(context, _mapFailureMessage(l10n, error));
        },
      );
    });

    // If we have a result, show the recipe view.
    final hasResult = generationAsync.valueOrNull != null;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(l10n.recipeGeneratorTitle),
        centerTitle: false,
      ),
      body: SafeArea(
        child: isLoading
            ? const RecipeGeneratingView()
            : hasResult
            ? RecipeResultView(
                result: generationAsync.value!,
                onNewRecipe: _onNewRecipe,
                onSaveRecipe: _onSaveRecipe,
                onImproveRecipe: _onImproveRecipe,
              )
            : _buildFormView(colors, l10n, form, isLoading),
      ),
    );
  }

  Widget _buildFormView(
    AppColorsExtension colors,
    AppLocalizations l10n,
    RecipeGeneratorFormState form,
    bool isLoading,
  ) {
    final balanceAsync = ref.watch(balanceNotifierProvider);
    final balance = balanceAsync.valueOrNull;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeaderBanner(subtitle: l10n.recipeGeneratorSubtitle),
          if (balance != null) ...[
            const SizedBox(height: 12),
            _QuotaStatusBar(
              balance: balance,
              l10n: l10n,
              onWatchAd: () async {
                final earned = await AdRewardSheet.show(context);
                if (!mounted || !earned) return;
                AppToast.success(context, l10n.adRewardGranted);
              },
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const RecipeGeneratorOptions(),
                const SizedBox(height: 18),
                RecipeInputBar(
                  controller: _promptController,
                  l10n: l10n,
                  imagePaths: form.imagePaths,
                  isListening: _isListening,
                  onPickImage: _showImageSourceSheet,
                  onToggleListening: _toggleListening,
                  onRemoveImage: ref
                      .read(recipeGeneratorFormProvider.notifier)
                      .removeImageAt,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _onGeneratePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(l10n.generatingRecipe),
                            ],
                          )
                        : Text(l10n.generateRecipeButton),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBanner extends StatelessWidget {
  const _HeaderBanner({required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: colors.brandOrange.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: const CocinayaLogo(
            variant: CocinayaLogoVariant.mark,
            height: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              height: 1.35,
              color: colors.secondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _QuotaStatusBar extends StatelessWidget {
  const _QuotaStatusBar({
    required this.balance,
    required this.l10n,
    required this.onWatchAd,
  });

  final UserBalance balance;
  final AppLocalizations l10n;
  final VoidCallback onWatchAd;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isUnlimited = balance.isUnlimited;
    final hasCredits = balance.canGenerateRecipe;

    final statusColor = isUnlimited
        ? colors.accent
        : hasCredits
        ? colors.brandOrange
        : colors.error;

    final label = isUnlimited
        ? l10n.unlimitedPlanBadge
        : balance.remainingCredits > 0
        ? l10n.dailyQuotaRemaining(balance.remainingCredits)
        : l10n.dailyQuotaEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(
            isUnlimited
                ? Icons.all_inclusive_rounded
                : hasCredits
                ? Icons.bolt_rounded
                : Icons.lock_clock_rounded,
            size: 18,
            color: statusColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
          ),
          if (!isUnlimited && !hasCredits)
            TextButton.icon(
              onPressed: onWatchAd,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(
                Icons.play_circle_outline_rounded,
                size: 16,
                color: colors.accent,
              ),
              label: Text(
                l10n.watchAdForRecipe,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: colors.accent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
