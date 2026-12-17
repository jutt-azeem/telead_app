/// A mentor. On Home only [name] is shown; the Top Mentors screen also shows [field].
class Mentor {
  final String name;
  final String field;
  final String? imageAsset; // TODO: add real avatar assets from UI Kit

  const Mentor({required this.name, this.field = '', this.imageAsset});
}