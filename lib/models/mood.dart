enum Mood {
  veryHappy('mood_very_happy', '很好', '😊', 1.0),
  happy('mood_happy', '好', '😌', 0.5),
  neutral('mood_neutral', '一般', '😐', 0.0),
  sad('mood_sad', '不好', '😔', -0.5),
  verySad('mood_very_sad', '很不好', '😢', -1.0);

  const Mood(this._key, this._label, this._emoji, this.value);

  final String _key;
  final String _label;
  final String _emoji;
  final double value;

  String get key => _key;
  String get label => _label;
  String get emoji => _emoji;
}
