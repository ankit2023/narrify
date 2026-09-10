abstract class VoiceNameHelper {
  static const List<String> _coolFemaleNames = [
    'Nova',
    'Aria',
    'Sophia',
    'Emma',
    'Isabella',
    'Elena',
    'Mia',
    'Luna',
    'Chloe',
    'Serena',
    'Harper',
    'Stella',
    'Zara',
    'Clara',
  ];

  static const List<String> _coolMaleNames = [
    'Alex',
    'Liam',
    'Ethan',
    'Oliver',
    'Lucas',
    'Leo',
    'Noah',
    'Julian',
    'Arthur',
    'Finn',
    'Caleb',
    'Mason',
    'Henry',
    'Sebastian',
  ];

  /// Returns a cool, real, and natural human name for a voice.
  static String formatVoiceName(String? rawName, String? locale, [int index = 0]) {
    if (rawName == null || rawName.trim().isEmpty) {
      return 'Nova';
    }

    final trimmed = rawName.trim();
    final lower = trimmed.toLowerCase();

    // Handle generic or default names
    if (lower.contains('default') || lower.contains('system')) {
      return 'Nova';
    }

    // Check if the raw name already contains a recognized human name (iOS, Fire OS Ivona, etc.)
    const knownNames = [
      'Samantha',
      'Daniel',
      'Karen',
      'Victoria',
      'Arthur',
      'Moira',
      'Amy',
      'Brian',
      'Emma',
      'Joey',
      'Ivy',
      'Salli',
      'Kimberly',
      'Justin',
      'Kendra',
      'Matthew',
      'Russell',
      'Nicole',
      'Giorgio',
    ];

    for (final name in knownNames) {
      if (RegExp('\\b$name\\b', caseSensitive: false).hasMatch(trimmed)) {
        return name;
      }
    }

    // Detect gender hints from technical engine strings (e.g. #male_1-local, female-network)
    final isMale = lower.contains('male') && !lower.contains('female');
    final isFemale = lower.contains('female');

    final hash = (trimmed.hashCode ^ index).abs();

    if (isMale) {
      return _coolMaleNames[hash % _coolMaleNames.length];
    } else if (isFemale) {
      return _coolFemaleNames[hash % _coolFemaleNames.length];
    }

    final allNames = [..._coolFemaleNames, ..._coolMaleNames];
    return allNames[hash % allNames.length];
  }
}
