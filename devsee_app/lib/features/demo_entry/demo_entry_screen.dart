import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_text_field.dart';
import '../../shared/widgets/devsee_wordmark.dart';

enum DemoEntryView { login, register, recovery }

class DemoEntryScreen extends StatefulWidget {
  const DemoEntryScreen({
    super.key,
    required this.view,
    required this.onDemo,
    required this.onRegister,
    required this.onRecovery,
    required this.onBack,
  });

  final DemoEntryView view;
  final VoidCallback onDemo;
  final VoidCallback onRegister;
  final VoidCallback onRecovery;
  final VoidCallback onBack;

  @override
  State<DemoEntryScreen> createState() => _DemoEntryScreenState();
}

class _DemoEntryScreenState extends State<DemoEntryScreen> {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _usernamePattern = RegExp(r'^[a-zA-Z0-9_]{3,20}$');
  final _form = GlobalKey<FormState>();
  final _password = GlobalKey<FormFieldState<String>>();
  final _status = GlobalKey();
  bool _validated = false;

  String? _required(String? value, AppLocalizations strings) =>
      (value ?? '').trim().isEmpty ? strings.authRequired : null;

  void _submit() {
    FocusScope.of(context).unfocus();
    final invalidFields = _form.currentState!.validateGranularly();
    if (invalidFields.isNotEmpty) {
      setState(() => _validated = false);
      final firstInvalid = invalidFields.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (firstInvalid.mounted) {
          Scrollable.ensureVisible(firstInvalid.context);
        }
      });
      return;
    }
    _form.currentState!.reset();
    setState(() => _validated = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final statusContext = _status.currentContext;
      if (statusContext != null) Scrollable.ensureVisible(statusContext);
    });
  }

  void _leave(VoidCallback navigate) {
    FocusScope.of(context).unfocus();
    _form.currentState!.reset();
    navigate();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final login = widget.view == DemoEntryView.login;
    final register = widget.view == DemoEntryView.register;
    final recovery = widget.view == DemoEntryView.recovery;
    final title = switch (widget.view) {
      DemoEntryView.login => strings.authLogin,
      DemoEntryView.register => strings.authRegister,
      DemoEntryView.recovery => strings.authRecovery,
    };
    final fields = Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DevSeeSpace.md,
        children: [
          if (register) ...[
            DevSeeTextField(
              label: strings.authName,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              validator: (value) => _required(value, strings),
            ),
            DevSeeTextField(
              label: strings.authUsername,
              textInputAction: TextInputAction.next,
              sensitive: true,
              validator: (value) =>
                  _required(value, strings) ??
                  (_usernamePattern.hasMatch(value!.trim())
                      ? null
                      : strings.authInvalidUsername),
            ),
          ],
          DevSeeTextField(
            label: strings.authEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: recovery
                ? TextInputAction.done
                : TextInputAction.next,
            onFieldSubmitted: recovery ? (_) => _submit() : null,
            sensitive: true,
            validator: (value) =>
                _required(value, strings) ??
                (_emailPattern.hasMatch(value!.trim())
                    ? null
                    : strings.authInvalidEmail),
          ),
          if (!recovery)
            _PasswordField(
              fieldKey: _password,
              label: strings.authPassword,
              showLabel: strings.authShowPassword,
              hideLabel: strings.authHidePassword,
              onDone: login ? _submit : null,
              validator: (value) =>
                  _required(value, strings) ??
                  (register && value!.runes.length < 8
                      ? strings.authShortPassword
                      : null),
            ),
          if (register)
            _PasswordField(
              label: strings.authConfirm,
              showLabel: strings.authShowConfirm,
              hideLabel: strings.authHideConfirm,
              onDone: _submit,
              validator: (value) =>
                  _required(value, strings) ??
                  (value == _password.currentState?.value
                      ? null
                      : strings.authMismatch),
            ),
          if (login) ...[
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _LinkButton(
                label: strings.authForgot,
                onPressed: () => _leave(widget.onRecovery),
              ),
            ),
            SecondaryButton(label: strings.authLogin, onPressed: _submit),
          ] else
            PrimaryButton(
              label: recovery ? strings.authCheckEmail : strings.authRegister,
              onPressed: _submit,
            ),
        ],
      ),
    );
    final panel = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!login)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _LinkButton(
                label: strings.authBackToLogin,
                onPressed: () => _leave(widget.onBack),
              ),
            ),
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.displaySmall),
          ),
          const SizedBox(height: DevSeeSpace.sm),
          Text(
            recovery ? strings.authRecoveryHint : strings.authSampleHint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: DevSeeSpace.xl),
          if (login) ...[
            PrimaryButton(
              label: strings.authDemo,
              onPressed: () => _leave(widget.onDemo),
            ),
            const SizedBox(height: DevSeeSpace.xl),
            const Divider(),
            const SizedBox(height: DevSeeSpace.xl),
          ],
          fields,
          if (_validated) ...[
            const SizedBox(height: DevSeeSpace.lg),
            Semantics(
              key: _status,
              liveRegion: true,
              child: Text(
                recovery
                    ? strings.authRecoveryValidated
                    : strings.authValidated,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.tertiary,
                ),
              ),
            ),
          ],
          if (register) ...[
            const SizedBox(height: DevSeeSpace.lg),
            SecondaryButton(
              label: strings.authDemo,
              onPressed: () => _leave(widget.onDemo),
            ),
          ],
          if (login) ...[
            const SizedBox(height: DevSeeSpace.sm),
            Align(
              alignment: Alignment.center,
              child: _LinkButton(
                label: strings.authRegister,
                onPressed: () => _leave(widget.onRegister),
              ),
            ),
          ],
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final wide = DevSeeLayout.isWide(width);
            final gutter = DevSeeLayout.gutter(width);
            return SingleChildScrollView(
              padding: EdgeInsets.all(gutter),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 2 * gutter).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: wide
                        ? Row(
                            children: [
                              const Expanded(
                                child: Center(
                                  child: DevSeeWordmark(fontSize: 60),
                                ),
                              ),
                              const SizedBox(width: DevSeeSpace.section),
                              Expanded(child: panel),
                            ],
                          )
                        : Align(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: DevSeeWordmark(),
                                  ),
                                  const SizedBox(height: DevSeeSpace.xl),
                                  panel,
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style:
        TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: DevSeeColors.secondary,
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.focused) ? DevSeeShape.focus : null,
          ),
        ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    this.fieldKey,
    required this.label,
    required this.showLabel,
    required this.hideLabel,
    required this.validator,
    required this.onDone,
  });

  final GlobalKey<FormFieldState<String>>? fieldKey;
  final String label;
  final String showLabel;
  final String hideLabel;
  final FormFieldValidator<String> validator;
  final VoidCallback? onDone;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => DevSeeTextField(
    label: widget.label,
    fieldKey: widget.fieldKey,
    keyboardType: TextInputType.visiblePassword,
    textInputAction: widget.onDone == null
        ? TextInputAction.next
        : TextInputAction.done,
    onFieldSubmitted: widget.onDone == null ? null : (_) => widget.onDone!(),
    sensitive: true,
    obscureText: _hidden,
    validator: widget.validator,
    suffix: IconButton(
      tooltip: _hidden ? widget.showLabel : widget.hideLabel,
      onPressed: () => setState(() => _hidden = !_hidden),
      icon: Icon(
        _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      ),
    ),
  );
}
