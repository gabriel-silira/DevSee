import 'package:flutter/foundation.dart';

import 'technology_category.dart';

@immutable
class User {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.bio,
    this.favoriteTagIds = const [],
    this.github = '',
    this.website = '',
  });

  final String id;
  final String name;
  final String username;
  final String bio;
  final List<String> favoriteTagIds;
  final String github;
  final String website;
}

@immutable
class TechnologyTag {
  const TechnologyTag({required this.id, required this.label});

  final String id;
  final String label;
}

typedef CodeSnippet = ({String filename, String language, String source});

enum PostKind { moment, code, projectUpdate, discussion }

enum PostImage {
  rover('assets/feed/tiny-rover.jpg', 1.65),
  irrigation('assets/feed/soil-signal.jpg', 1.5);

  const PostImage(this.assetPath, this.aspectRatio);

  final String assetPath;
  final double aspectRatio;
}

@immutable
class Post {
  Post({
    required this.id,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.projectId,
    this.code,
    this.image,
    this.title,
    PostKind? kind,
    this.likeCount = 0,
    Iterable<String> tagIds = const [],
  }) : kind = kind ?? (code == null ? PostKind.moment : PostKind.code),
       tagIds = List.unmodifiable(tagIds);

  final String id;
  final String authorId;
  final String body;
  final DateTime createdAt;
  final String? projectId;
  final CodeSnippet? code;
  final PostImage? image;
  final String? title;
  final PostKind kind;
  final int likeCount;
  final List<String> tagIds;
}

enum ProjectStatus { planning, inProgress, paused, completed }

@immutable
class Project {
  Project({
    required this.id,
    required this.authorId,
    required this.title,
    required this.summary,
    required this.status,
    required Iterable<String> tagIds,
    this.description,
    this.category,
    this.cover,
    Iterable<ProjectLink> links = const [],
  }) : tagIds = List.unmodifiable(tagIds),
       links = List.unmodifiable(links);

  final String id;
  final String authorId;
  final String title;
  final String summary;
  final ProjectStatus status;
  final List<String> tagIds;
  final String? description;
  final TechnologyCategory? category;
  final PostImage? cover;
  final List<ProjectLink> links;
}

enum ProjectLinkKind { demo, source }

typedef ProjectLink = ({ProjectLinkKind kind, String address});

enum DevLogStage { planning, prototyping, implementation, testing, review }

@immutable
class DevLogEntry {
  const DevLogEntry({
    required this.id,
    required this.projectId,
    required this.authorId,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.stage,
    this.image,
  });

  final String id;
  final String projectId;
  final String authorId;
  final String title;
  final String body;
  final DateTime createdAt;
  final DevLogStage stage;
  final PostImage? image;
}

@immutable
class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String postId;
  final String authorId;
  final String body;
  final DateTime createdAt;
}

enum NotificationTarget { post, project, profile }

enum NotificationKind {
  follower(NotificationTarget.profile),
  like(NotificationTarget.post),
  comment(NotificationTarget.post),
  projectUpdate(NotificationTarget.project),
  mention(NotificationTarget.post);

  const NotificationKind(this.target);

  final NotificationTarget target;
}

@immutable
class Notification {
  const Notification({
    required this.id,
    required this.recipientId,
    required this.actorId,
    required this.kind,
    required this.targetId,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final String recipientId;
  final String actorId;
  final NotificationKind kind;
  final String targetId;
  final DateTime createdAt;
  final bool isRead;

  Notification asRead() => Notification(
    id: id,
    recipientId: recipientId,
    actorId: actorId,
    kind: kind,
    targetId: targetId,
    createdAt: createdAt,
    isRead: true,
  );
}
