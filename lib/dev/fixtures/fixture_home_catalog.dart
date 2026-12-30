import '../../core/contracts/api_contract.dart';
import '../../features/today/domain/entities/today_entities.dart';
import 'fixture_time.dart';

/// Sample signed-in learner (fictional).
const sampleLearnerName = 'يوسف عبد الله';

/// Sample Kids-mode learner (fictional).
const sampleKidName = 'سلمى';

/// Sample teacher of the learner's next lesson (also featured first).
const sampleTeacherName = 'عبد الرحمن السيد';

/// SAMPLE plan catalogue (UX-MOBILE-015/018 copy) with demo prices from a
/// Saudi price book (SAR, tax included). Dev flavor only — production shows
/// “Prices coming soon” until the approved price book is integrated.
List<PlanOffer> samplePlans(FixtureTime time) => [
  const PlanOffer(
    id: 'plan-essential',
    name: LocalizedText(ar: 'أساسي', en: 'Essential'),
    lessonsPerMonth: 4,
    minutesPerLesson: 30,
    price: PlanPrice(amountMinor: 19900, currency: 'SAR'),
  ),
  PlanOffer(
    id: 'plan-steady',
    name: const LocalizedText(ar: 'منتظم', en: 'Steady'),
    lessonsPerMonth: 8,
    minutesPerLesson: 30,
    price: const PlanPrice(amountMinor: 34900, currency: 'SAR'),
    isCurrent: true,
    lessonsUsed: 3,
    renewsOn: time.dayUtc(12, 9),
  ),
  const PlanOffer(
    id: 'plan-intensive',
    name: LocalizedText(ar: 'مكثّف', en: 'Intensive'),
    lessonsPerMonth: 12,
    minutesPerLesson: 30,
    price: PlanPrice(amountMinor: 47900, currency: 'SAR'),
  ),
];

const _hafs = LocalizedText(ar: 'حفص عن عاصم', en: 'Hafs ʿan ʿĀṣim');
const _tajweedTag = LocalizedText(ar: 'تجويد', en: 'Tajweed');
const _hifzTag = LocalizedText(ar: 'حفظ', en: 'Memorization');
const _revisionTag = LocalizedText(ar: 'مراجعة', en: 'Revision');
const _correctionTag = LocalizedText(
  ar: 'تصحيح التلاوة',
  en: 'Recitation correction',
);
const _foundationsTag = LocalizedText(ar: 'تأسيس', en: 'Foundations');
const _ijazahTag = LocalizedText(ar: 'مسار الإجازة', en: 'Ijazah track');

/// SAMPLE featured teachers. Fictional names and bios for demos — not real
/// people. Photos stay unset until approved photos exist.
const sampleFeaturedTeachers = [
  FeaturedTeacher(
    id: 'teacher-1',
    gender: TeacherGender.male,
    specialtyKeys: {
      TeacherSpecialty.tajweed,
      TeacherSpecialty.hifz,
      TeacherSpecialty.ijazah,
    },
    languageCodes: ['ar', 'en'],
    headline: LocalizedText(
      ar: 'معلّم قرآن · تجويد وحفظ',
      en: 'Quran teacher · Tajweed and memorization',
    ),
    riwayah: _hafs,
    lessonMinutes: 30,
    specialtyTags: [_tajweedTag, _hifzTag, _revisionTag, _correctionTag],
    approach: LocalizedText(
      ar: 'يبدأ كل حصة بتسميع قصير، ثم تصحيح المخارج والصفات بهدوء، ويختم بخطة مراجعة واضحة لليوم التالي.',
      en: 'Opens each lesson with a short recitation, corrects articulation calmly, and closes with a clear revision plan for the next day.',
    ),
    ijazahDetail: LocalizedText(
      ar: 'إجازة برواية حفص عن عاصم بسند متصل · ٢٠١٤',
      en: 'Ijazah in Hafs ʿan ʿĀṣim with a connected chain · 2014',
    ),
    name: sampleTeacherName,
    specialties: LocalizedText(ar: 'تجويد · حفظ', en: 'Tajweed · Memorization'),
    languages: LocalizedText(ar: 'العربية · English', en: 'Arabic · English'),
    audience: TeacherAudience.all,
    ijazahTrack: true,
    bio: LocalizedText(
      ar: 'مُجاز برواية حفص عن عاصم، يدرّس التجويد منذ ١٢ عامًا.',
      en: 'Ijazah in Hafs ʿan ʿAsim; teaching tajweed for 12 years.',
    ),
  ),
  FeaturedTeacher(
    id: 'teacher-2',
    gender: TeacherGender.female,
    specialtyKeys: {TeacherSpecialty.tajweed},
    languageCodes: ['ar'],
    headline: LocalizedText(
      ar: 'معلّمة قرآن للأطفال · تأسيس وقراءة',
      en: 'Quran teacher for children · Foundations and reading',
    ),
    riwayah: _hafs,
    lessonMinutes: 30,
    specialtyTags: [_foundationsTag, _tajweedTag, _correctionTag],
    approach: LocalizedText(
      ar: 'حصص قصيرة مرحة بالحروف والألوان، مع تشجيع دائم ونجمة لكل خطوة.',
      en: 'Short, playful lessons with letters and colours, steady encouragement and a star for every step.',
    ),
    name: 'مريم الشافعي',
    specialties: LocalizedText(ar: 'تأسيس وقراءة', en: 'Foundations & reading'),
    languages: LocalizedText(ar: 'العربية', en: 'Arabic'),
    audience: TeacherAudience.children,
    bio: LocalizedText(
      ar: 'متخصصة في تأسيس الأطفال بالقاعدة النورانية.',
      en: 'Builds children’s reading with Al-Qaʿida An-Nuraniyya.',
    ),
  ),
  FeaturedTeacher(
    id: 'teacher-3',
    gender: TeacherGender.male,
    specialtyKeys: {TeacherSpecialty.hifz},
    languageCodes: ['ar'],
    headline: LocalizedText(
      ar: 'معلّم قرآن للكبار · حفظ ومراجعة',
      en: 'Quran teacher for adults · Memorization and revision',
    ),
    riwayah: _hafs,
    lessonMinutes: 30,
    specialtyTags: [_hifzTag, _revisionTag],
    approach: LocalizedText(
      ar: 'خطة ثابتة تناسب وقتك: وِرد يومي قصير، ومراجعة أسبوعية لما حفظت.',
      en: 'A steady plan that fits your time: a short daily wird and a weekly review of what you memorized.',
    ),
    name: 'خالد عبد العزيز',
    specialties: LocalizedText(
      ar: 'حفظ · مراجعة',
      en: 'Memorization · Revision',
    ),
    languages: LocalizedText(ar: 'العربية', en: 'Arabic'),
    audience: TeacherAudience.adults,
    bio: LocalizedText(
      ar: 'يرافق الكبار في خطط حفظ ومراجعة ثابتة.',
      en: 'Guides adults through steady memorization and revision.',
    ),
  ),
  FeaturedTeacher(
    id: 'teacher-4',
    gender: TeacherGender.female,
    specialtyKeys: {TeacherSpecialty.tajweed, TeacherSpecialty.ijazah},
    languageCodes: ['ar', 'en'],
    headline: LocalizedText(
      ar: 'معلّمة قرآن · تجويد وقراءات',
      en: 'Quran teacher · Tajweed and qiraʾat',
    ),
    riwayah: _hafs,
    lessonMinutes: 45,
    specialtyTags: [_tajweedTag, _correctionTag, _ijazahTag],
    approach: LocalizedText(
      ar: 'تُتقن معك الأحكام بالتطبيق المباشر، وتُعدّك خطوة بخطوة لمسار الإجازة.',
      en: 'Masters the rules with you through direct practice and prepares you step by step for the ijazah track.',
    ),
    ijazahDetail: LocalizedText(
      ar: 'إجازة برواية حفص عن عاصم بسند متصل · ٢٠١٧',
      en: 'Ijazah in Hafs ʿan ʿĀṣim with a connected chain · 2017',
    ),
    name: 'فاطمة يوسف',
    specialties: LocalizedText(ar: 'تجويد · قراءات', en: 'Tajweed · Qiraʾat'),
    languages: LocalizedText(ar: 'العربية · English', en: 'Arabic · English'),
    audience: TeacherAudience.all,
    ijazahTrack: true,
    bio: LocalizedText(
      ar: 'تُدرّس التلاوة المجوّدة وتُعدّ لمسار الإجازة.',
      en: 'Teaches measured recitation and prepares ijazah candidates.',
    ),
  ),
];
