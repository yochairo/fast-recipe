import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../state/chat_providers.dart';

class RecipeInputBar extends StatelessWidget {
  const RecipeInputBar({
    super.key,
    required this.controller,
    required this.l10n,
    required this.imagePaths,
    required this.isListening,
    required this.onPickImage,
    required this.onToggleListening,
    required this.onRemoveImage,
  });

  final TextEditingController controller;
  final AppLocalizations l10n;
  final List<String> imagePaths;
  final bool isListening;
  final VoidCallback onPickImage;
  final VoidCallback onToggleListening;
  final ValueChanged<int> onRemoveImage;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imagePaths.isNotEmpty) ...[
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: imagePaths.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return _ImageThumbnail(
                  path: imagePaths[index],
                  onRemove: () => onRemoveImage(index),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (isListening) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.graphic_eq_rounded, size: 18, color: colors.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.listeningHint,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: colors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isListening ? colors.accent : colors.border,
              width: isListening ? 1.5 : 1,
            ),
          ),
          padding: const EdgeInsets.only(left: 16, right: 6, top: 4, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: RecipeInputLimits.maxPromptLength,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  textInputAction: TextInputAction.newline,
                  style: TextStyle(fontSize: 14, color: colors.text),
                  decoration: InputDecoration(
                    hintText: l10n.ingredientsHint,
                    hintStyle: TextStyle(fontSize: 14, color: colors.secondary),
                    counterText: '',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    isDense: true,
                  ),
                ),
              ),
              IconButton(
                onPressed: onPickImage,
                tooltip: l10n.addImageTitle,
                icon: Icon(
                  Icons.camera_alt_outlined,
                  color: colors.secondary,
                  size: 22,
                ),
              ),
              IconButton(
                onPressed: onToggleListening,
                icon: Icon(
                  isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                  color: isListening ? colors.accent : colors.accent,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            const max = RecipeInputLimits.maxPromptLength;
            final count = value.text.length;
            final counterColor = count >= max
                ? colors.error
                : (count >= (max * 0.9).round()
                      ? colors.brandOrange
                      : colors.secondary);

            return Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  '$count/$max',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: count >= (max * 0.9).round()
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: counterColor,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ImageThumbnail extends StatelessWidget {
  const _ImageThumbnail({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(path),
            width: 68,
            height: 68,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 68,
              height: 68,
              color: colors.background,
              child: Icon(Icons.broken_image_outlined, color: colors.secondary),
            ),
          ),
        ),
        Positioned(
          top: -4,
          right: -4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: colors.text,
                shape: BoxShape.circle,
                border: Border.all(color: colors.surface, width: 1.5),
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
