class Language {
  final String code;
  final String name;
  final String flag;

  const Language({
    required this.code,
    required this.name,
    required this.flag,
  });

  static const List<Language> supported = [
    Language(code: 'en', name: 'English', flag: '🇺🇸'),
    Language(code: 'ar', name: 'Arabic', flag: '🇸🇦'),
    Language(code: 'fr', name: 'French', flag: '🇫🇷'),
    Language(code: 'it', name: 'Italian', flag: '🇮🇹'),
    Language(code: 'ko', name: 'Korean', flag: '🇰🇷'),
  ];

  static Language findByCode(String code) {
    return supported.firstWhere(
      (l) => l.code == code,
      orElse: () => const Language(code: 'en', name: 'English', flag: '🇺🇸'),
    );
  }
}
