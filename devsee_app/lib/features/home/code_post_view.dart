import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../data/models/community_models.dart';
import '../../l10n/generated/app_localizations.dart';

class CodePostView extends StatefulWidget {
  const CodePostView({super.key, required this.code});

  final CodeSnippet code;

  @override
  State<CodePostView> createState() => _CodePostViewState();
}

class _CodePostViewState extends State<CodePostView> {
  final _vertical = ScrollController();
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  Future<void> _copyCode() async {
    final strings = AppLocalizations.of(context);
    var message = strings.codeCopied;
    try {
      await Clipboard.setData(ClipboardData(text: widget.code.source));
    } on PlatformException {
      message = strings.codeCopyError;
    } on MissingPluginException {
      message = strings.codeCopyError;
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.code;
    final theme = Theme.of(context);
    final language = switch (code.language.toLowerCase()) {
      'dart' => 'Dart',
      'python' => 'Python',
      'cpp' || 'c++' => 'C++',
      _ => code.language,
    };
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: DevSeeColors.background,
        border: Border.fromBorderSide(DevSeeShape.border),
        borderRadius: DevSeeShape.control,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DevSeeSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: DevSeeSpace.sm,
                    ),
                    child: Wrap(
                      spacing: DevSeeSpace.md,
                      children: [
                        Text(code.filename, style: theme.textTheme.labelLarge),
                        Text(
                          language,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: DevSeeColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).codeCopy,
                  onPressed: _copyCode,
                  icon: const Icon(
                    Icons.content_copy_rounded,
                    size: DevSeeIcons.small,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 216),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: Scrollbar(
                controller: _horizontal,
                thumbVisibility: true,
                notificationPredicate: (info) =>
                    info.metrics.axis == Axis.horizontal,
                child: Scrollbar(
                  controller: _vertical,
                  notificationPredicate: (info) =>
                      info.metrics.axis == Axis.vertical,
                  child: SingleChildScrollView(
                    controller: _vertical,
                    primary: false,
                    child: SingleChildScrollView(
                      controller: _horizontal,
                      primary: false,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(DevSeeSpace.md),
                      child: Text.rich(
                        _highlight(code),
                        style: DevSeeType.code.copyWith(
                          color: DevSeeColors.primaryText,
                        ),
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final _tokenPatterns = {
  'dart': _tokenPattern(
    r'//[^\n]*|/\*[\s\S]*?\*/',
    'abstract|as|async|await|bool|break|case|catch|class|const|continue|'
        'double|else|enum|extends|false|final|for|if|import|in|int|new|null|'
        'return|static|switch|this|throw|true|var|void|while',
  ),
  'python': _tokenPattern(
    r'#[^\n]*',
    'and|as|async|await|break|class|continue|def|elif|else|except|False|'
        'for|from|if|import|in|is|lambda|None|not|or|pass|return|True|try|while|with|yield',
  ),
  'cpp': _tokenPattern(
    r'//[^\n]*|/\*[\s\S]*?\*/',
    'auto|bool|break|case|char|class|const|continue|double|else|enum|false|'
        'float|for|if|int|long|namespace|nullptr|return|short|signed|static|'
        'struct|switch|true|unsigned|using|void|while',
  ),
};

RegExp _tokenPattern(String comments, String keywords) {
  const strings = r'''"(?:\\.|[^"\\\r\n])*"|'(?:\\.|[^'\\\r\n])*' ''';
  return RegExp(
    '($comments)|(${strings.trim()})|\\b($keywords)\\b|'
    r'\b(0[xX][0-9a-fA-F]+|\d+(?:\.\d+)?)\b',
  );
}

TextSpan _highlight(CodeSnippet code) {
  final language = code.language.toLowerCase();
  final pattern = _tokenPatterns[language == 'c++' ? 'cpp' : language];
  final source = code.source;
  if (pattern == null) return TextSpan(text: source);

  final spans = <TextSpan>[];
  var start = 0;
  for (final match in pattern.allMatches(source)) {
    if (match.start > start) {
      spans.add(TextSpan(text: source.substring(start, match.start)));
    }
    final color = switch (match) {
      _ when match.group(1) != null => DevSeeColors.secondaryText,
      _ when match.group(2) != null => DevSeeColors.accent,
      _ when match.group(3) != null => DevSeeColors.primary,
      _ => DevSeeColors.secondary,
    };
    spans.add(
      TextSpan(
        text: match.group(0),
        style: TextStyle(color: color),
      ),
    );
    start = match.end;
  }
  if (start < source.length) spans.add(TextSpan(text: source.substring(start)));
  return TextSpan(children: spans);
}
