import 'community_models.dart';

enum TechnologyCategory {
  web({'web', 'react'}),
  mobile({'flutter'}),
  ai({'ai'}),
  iot({'arduino', 'esp32'}),
  robotics({'robotics'}),
  games({'game-development'}),
  openSource({'open-source'}),
  design(
    {'ui-ux'},
    examplePostIds: {'keyboard-map', 'flutter-focus', 'web-link-labels'},
  );

  const TechnologyCategory(this.tagIds, {this.examplePostIds = const {}});

  final Set<String> tagIds;
  final Set<String> examplePostIds;

  bool matchesPost(Post post) =>
      examplePostIds.contains(post.id) || post.tagIds.any(tagIds.contains);

  bool matchesProject(Project project, Iterable<Post> posts) =>
      project.category == this ||
      (project.category == null &&
          (project.tagIds.any(tagIds.contains) ||
              posts.any(
                (post) => post.projectId == project.id && matchesPost(post),
              )));
}
