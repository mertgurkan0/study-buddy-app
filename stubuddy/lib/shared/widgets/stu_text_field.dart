import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/stu_colors.dart';

/// Custom text field widget following StuBuddy design system.
///
/// Renders with consistent input styling including rounded borders,
/// focus states, and error handling.
///
/// Example:
/// ```dart
/// StuTextField(
///   label: 'Term',
///   hint: 'Enter the term to study',
///   controller: termController,
/// )
/// ```
class StuTextField extends StatelessWidget {
  const StuTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.inputFormatters,
  });

  /// Controller for the text field.
  final TextEditingController? controller;

  /// Label text shown above the field.
  final String? label;

  /// Hint text shown when field is empty.
  final String? hint;

  /// Error message to display.
  final String? errorText;

  /// Helper text shown below the field.
  final String? helperText;

  /// Icon shown at the start of the field.
  final IconData? prefixIcon;

  /// Icon shown at the end of the field.
  final IconData? suffixIcon;

  /// Callback when text changes.
  final ValueChanged<String>? onChanged;

  /// Callback when user submits (e.g., presses Enter).
  final ValueChanged<String>? onSubmitted;

  /// Validator function for form validation.
  final FormFieldValidator<String>? validator;

  /// Keyboard type for input.
  final TextInputType? keyboardType;

  /// Action button on the keyboard.
  final TextInputAction? textInputAction;

  /// Maximum character length.
  final int? maxLength;

  /// Maximum number of lines.
  final int? maxLines;

  /// Minimum number of lines.
  final int? minLines;

  /// Whether to obscure text (for passwords).
  final bool obscureText;

  /// Whether the field is enabled.
  final bool enabled;

  /// Whether to autofocus on mount.
  final bool autofocus;

  /// Input formatters for restricting input.
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLength: maxLength,
      maxLines: maxLines,
      minLines: minLines,
      obscureText: obscureText,
      enabled: enabled,
      autofocus: autofocus,
      inputFormatters: inputFormatters,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        helperText: helperText,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: StuColors.textSecondary)
            : null,
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, color: StuColors.textSecondary)
            : null,
        // Use filled style with surface color
        filled: true,
        fillColor: enabled ? StuColors.surface : StuColors.border.withAlpha(50),
        // Consistent border styling
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: StuColors.border.withAlpha(128)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
