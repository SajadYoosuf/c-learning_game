class Level {
  final String id;
  final String title;
  final String description;
  final String topic;
  final bool isLocked;
  final int rewardXp;

  const Level({
    required this.id,
    required this.title,
    required this.description,
    required this.topic,
    this.isLocked = true,
    this.rewardXp = 100,
  });

  Level copyWith({bool? isLocked}) {
    return Level(
      id: id,
      title: title,
      description: description,
      topic: topic,
      isLocked: isLocked ?? this.isLocked,
      rewardXp: rewardXp,
    );
  }
}
