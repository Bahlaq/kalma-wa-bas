import 'player_profiles.dart';

/// Manual career fixes that win over generated placeholders.
const Map<String, PlayerProfile> profileOverrides = {
  'p375': PlayerProfile(
    countryCode: 'DE',
    countryName: 'ألمانيا',
    clubs: ['باير ليفركوزن', 'ليفربول'],
  ),
  'p374': PlayerProfile(
    countryCode: 'DE',
    countryName: 'ألمانيا',
    clubs: ['بايرن ميونخ'],
  ),
  'p112': PlayerProfile(
    countryCode: 'DE',
    countryName: 'ألمانيا',
    clubs: ['بايرن ميونخ'],
  ),
  'p113': PlayerProfile(
    countryCode: 'DE',
    countryName: 'ألمانيا',
    clubs: ['بايرن ميونخ', 'باير ليفركوزن'],
  ),
  'p116': PlayerProfile(
    countryCode: 'DE',
    countryName: 'ألمانيا',
    clubs: ['دورتموند'],
  ),
  'p005': PlayerProfile(
    countryCode: 'NO',
    countryName: 'النرويج',
    clubs: ['دورتموند', 'مانشستر سيتي'],
  ),
  'p366': PlayerProfile(
    countryCode: 'NO',
    countryName: 'النرويج',
    clubs: ['ريال سوسيداد', 'آرسنال'],
  ),
  'p369': PlayerProfile(
    countryCode: 'SE',
    countryName: 'السويد',
    clubs: ['ريال سوسيداد', 'نيوكاسل', 'ليفربول'],
  ),
  'p371': PlayerProfile(
    countryCode: 'CO',
    countryName: 'كولومبيا',
    clubs: ['بورتو', 'ليفربول'],
  ),
  'p372': PlayerProfile(
    countryCode: 'AR',
    countryName: 'الأرجنتين',
    clubs: ['أرسنال', 'أستون فيلا'],
  ),
};
