import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Detects if text contains Arabic/Kurdish script characters.
bool containsRtlScript(String text) {
  for (final code in text.runes) {
    if ((code >= 0x0600 && code <= 0x06FF) ||
        (code >= 0x0750 && code <= 0x077F) ||
        (code >= 0xFB50 && code <= 0xFDFF) ||
        (code >= 0xFE70 && code <= 0xFEFF)) {
      return true;
    }
  }
  return false;
}

TextDirection directionForText(String text) {
  if (text.isEmpty) return TextDirection.rtl;
  return containsRtlScript(text) ? TextDirection.rtl : TextDirection.ltr;
}

TextStyle get kInputTextStyle => GoogleFonts.notoSansArabic(
      fontSize: 14,
      color: AppColors.textDark,
    );

/// Text field for Kurdish + English — auto direction per typed content.
class BidiTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final int? maxLines;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final InputDecoration? decoration;
  final ValueChanged<String>? onChanged;

  const BidiTextField({
    super.key,
    this.controller,
    this.hintText,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.decoration,
    this.onChanged,
  });

  @override
  State<BidiTextField> createState() => _BidiTextFieldState();
}

class _BidiTextFieldState extends State<BidiTextField> {
  TextDirection _textDirection = TextDirection.rtl;

  @override
  void initState() {
    super.initState();
    final initial = widget.controller?.text ?? '';
    _textDirection = directionForText(initial);
    widget.controller?.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant BidiTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
      _onControllerChanged();
    }
  }

  void _onControllerChanged() {
    final next = directionForText(widget.controller?.text ?? '');
    if (next != _textDirection && mounted) {
      setState(() => _textDirection = next);
    }
  }

  void _handleChanged(String value) {
    final next = directionForText(value);
    if (next != _textDirection) {
      setState(() => _textDirection = next);
    }
    widget.onChanged?.call(value);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      onChanged: _handleChanged,
      maxLines: widget.maxLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textDirection: _textDirection,
      textAlign: _textDirection == TextDirection.rtl ? TextAlign.right : TextAlign.left,
      textAlignVertical: TextAlignVertical.center,
      enableIMEPersonalizedLearning: true,
      enableSuggestions: true,
      autocorrect: false,
      style: kInputTextStyle,
      decoration: (widget.decoration ?? const InputDecoration()).copyWith(
        hintText: widget.hintText ?? widget.decoration?.hintText,
        hintStyle: GoogleFonts.notoSansArabic(
          color: AppColors.textMuted,
          fontSize: 14,
        ),
        alignLabelWithHint: widget.maxLines != null && widget.maxLines! > 1,
      ),
    );
  }
}

/// Numeric / price field — always LTR.
class LtrTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final TextInputType keyboardType;
  final InputDecoration? decoration;

  const LtrTextField({
    super.key,
    this.controller,
    this.hintText,
    this.keyboardType = TextInputType.number,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      autocorrect: false,
      style: kInputTextStyle,
      decoration: (decoration ?? const InputDecoration()).copyWith(
        hintText: hintText ?? decoration?.hintText,
      ),
    );
  }
}
