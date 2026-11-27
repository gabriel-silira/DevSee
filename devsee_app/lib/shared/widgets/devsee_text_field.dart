import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';

class DevSeeTextField extends StatelessWidget {
  const DevSeeTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.maxLines = 1,
    this.validator,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.onChanged,
    this.sensitive = false,
    this.obscureText = false,
    this.fieldKey,
    this.style,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool enabled;
  final int maxLines;
  final FormFieldValidator<String>? validator;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final bool sensitive;
  final bool obscureText;
  final GlobalKey<FormFieldState<String>>? fieldKey;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TextFormField(
    key: fieldKey,
    style: style,
    controller: controller,
    focusNode: focusNode,
    enabled: enabled,
    maxLines: maxLines,
    validator: validator,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    onFieldSubmitted: onFieldSubmitted,
    onChanged: onChanged,
    autocorrect: !sensitive,
    enableSuggestions: !sensitive,
    obscureText: obscureText,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      errorMaxLines: 4,
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, size: DevSeeIcons.small),
      suffixIcon: suffix,
    ),
  );
}
