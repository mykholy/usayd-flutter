/// Interface modes defined by Usayd Adaptive UI specification (AGE_ADAPTIVE_UI.md).
/// Two styles: Kids (6–12) and Professional (everyone else).
enum InterfaceMode {
  kids,
  pro;

  /// Recommend the default interface mode based on user age band.
  static InterfaceMode recommendForAge(int age) =>
      age >= 6 && age <= 12 ? InterfaceMode.kids : InterfaceMode.pro;

  String get displayNameArabic => switch (this) {
    InterfaceMode.kids => 'نمط البراعم (الأطفال)',
    InterfaceMode.pro => 'النمط المتقدم',
  };

  String get displayNameEnglish => switch (this) {
    InterfaceMode.kids => 'Kids Mode',
    InterfaceMode.pro => 'Professional Mode',
  };

  String get recommendedAgeLabel => switch (this) {
    InterfaceMode.kids => 'الأطفال والناشئة (6–12 سنة)',
    InterfaceMode.pro => 'البالغون والحُفّاظ (13+ سنة)',
  };
}
