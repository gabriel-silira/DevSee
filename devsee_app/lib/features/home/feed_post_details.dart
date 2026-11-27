import 'package:flutter/material.dart';

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_text_field.dart';
import 'feed_post_card.dart';

class FeedPostDetails extends StatefulWidget {
  const FeedPostDetails({
    super.key,
    required this.postId,
    required this.onBack,
    this.showComments = false,
  });

  final String postId;
  final VoidCallback onBack;
  final bool showComments;

  @override
  State<FeedPostDetails> createState() => _FeedPostDetailsState();
}

class _FeedPostDetailsState extends State<FeedPostDetails> {
  final _commentsHeading = GlobalKey();
  final _form = GlobalKey<FormState>();
  final _comment = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.showComments) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openComments());
    }
  }

  void _openComments() {
    final heading = _commentsHeading.currentContext;
    if (heading != null) Scrollable.ensureVisible(heading);
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    DemoSessionScope.read(context)
        .addComment(postId: widget.postId, body: _comment.text);
    _comment.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    final post = repository.postById(widget.postId);
    final comments = repository.commentsFor(widget.postId);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: widget.onBack),
        title: Text(strings.feedPost),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: DevSeeLayout.readingWidth,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DevSeeSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (post == null)
                    Text(strings.feedMissingPost)
                  else ...[
                    FeedPostCard(
                      post: post,
                      repository: repository,
                      onOpenComments: _openComments,
                    ),
                    const SizedBox(height: DevSeeSpace.xl),
                    Semantics(
                      key: _commentsHeading,
                      header: true,
                      child: Text(
                        strings.feedComments,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: DevSeeSpace.md),
                    Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DevSeeTextField(
                            controller: _comment,
                            label: strings.feedWriteComment,
                            keyboardType: TextInputType.multiline,
                            maxLines: 3,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? strings.feedCommentRequired
                                : null,
                          ),
                          const SizedBox(height: DevSeeSpace.sm),
                          PrimaryButton(
                            label: strings.feedAddComment,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DevSeeSpace.xl),
                    if (comments.isEmpty)
                      Text(
                        strings.feedNoComments,
                        style: theme.textTheme.bodyMedium,
                      ),
                    for (final comment in comments) ...[
                      Builder(
                        builder: (context) {
                          final author = repository.userById(comment.authorId)!;
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FeedAvatar(author: author),
                              const SizedBox(width: DevSeeSpace.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      author.name,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: DevSeeSpace.xs),
                                    Text(
                                      comment.body,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: DevSeeSpace.lg),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
