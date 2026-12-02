import 'player_profiles.dart';
import 'profile_overrides.dart';

PlayerProfile? lookupProfile(String id, {List<String> tags = const []}) {
  return profileOverrides[id] ?? profileFor(id) ?? profileFromTags(tags);
}

/// Fallback when a name has no generated profile yet.
PlayerProfile? profileFromTags(List<String> tags) {
  for (final tag in tags) {
    if (!tag.startsWith('lg:')) continue;
    final profile = _leagueProfiles[tag.substring(3)];
    if (profile != null) return profile;
  }
  if (tags.contains('arab')) return _arabProfile;
  if (tags.contains('europe')) return _europeProfile;
  if (tags.contains('world')) return _worldProfile;
  return null;
}

const PlayerProfile _arabProfile =
    PlayerProfile(countryCode: 'SA', countryName: 'عربي', clubs: ['أندية عربية']);
const PlayerProfile _europeProfile =
    PlayerProfile(countryCode: 'EU', countryName: 'أوروبا', clubs: ['أندية أوروبية']);
const PlayerProfile _worldProfile =
    PlayerProfile(countryCode: 'EU', countryName: 'عالمي', clubs: ['أندية عالمية']);

const Map<String, PlayerProfile> _leagueProfiles = {
  'jor': PlayerProfile(countryCode: 'JO', countryName: 'الأردن', clubs: ['الدوري الأردني']),
  'spl': PlayerProfile(countryCode: 'SA', countryName: 'السعودية', clubs: ['الدوري السعودي']),
  'egy': PlayerProfile(countryCode: 'EG', countryName: 'مصر', clubs: ['الدوري المصري']),
  'botola': PlayerProfile(countryCode: 'MA', countryName: 'المغرب', clubs: ['الدوري المغربي']),
  'tun': PlayerProfile(countryCode: 'TN', countryName: 'تونس', clubs: ['الدوري التونسي']),
  'alg': PlayerProfile(countryCode: 'DZ', countryName: 'الجزائر', clubs: ['الدوري الجزائري']),
  'uae': PlayerProfile(countryCode: 'AE', countryName: 'الإمارات', clubs: ['دوري الإمارات']),
  'qsl': PlayerProfile(countryCode: 'QA', countryName: 'قطر', clubs: ['دوري قطر']),
  'irq': PlayerProfile(countryCode: 'IQ', countryName: 'العراق', clubs: ['الدوري العراقي']),
  'kwt': PlayerProfile(countryCode: 'KW', countryName: 'الكويت', clubs: ['الدوري الكويتي']),
  'leb': PlayerProfile(countryCode: 'LB', countryName: 'لبنان', clubs: ['الدوري اللبناني']),
  'syr': PlayerProfile(countryCode: 'SY', countryName: 'سوريا', clubs: ['الدوري السوري']),
  'omn': PlayerProfile(countryCode: 'OM', countryName: 'عُمان', clubs: ['الدوري العُماني']),
  'epl': PlayerProfile(countryCode: 'GB', countryName: 'إنجلترا', clubs: ['الدوري الإنجليزي']),
  'laliga': PlayerProfile(countryCode: 'ES', countryName: 'إسبانيا', clubs: ['الدوري الإسباني']),
  'seriea': PlayerProfile(countryCode: 'IT', countryName: 'إيطاليا', clubs: ['الدوري الإيطالي']),
  'bund': PlayerProfile(countryCode: 'DE', countryName: 'ألمانيا', clubs: ['الدوري الألماني']),
  'ligue1': PlayerProfile(countryCode: 'FR', countryName: 'فرنسا', clubs: ['الدوري الفرنسي']),
  'ered': PlayerProfile(countryCode: 'NL', countryName: 'هولندا', clubs: ['الدوري الهولندي']),
  'ligapt': PlayerProfile(countryCode: 'PT', countryName: 'البرتغال', clubs: ['الدوري البرتغالي']),
  'superlig': PlayerProfile(countryCode: 'TR', countryName: 'تركيا', clubs: ['الدوري التركي']),
  'bel': PlayerProfile(countryCode: 'BE', countryName: 'بلجيكا', clubs: ['الدوري البلجيكي']),
  'sco': PlayerProfile(countryCode: 'GB', countryName: 'اسكتلندا', clubs: ['الدوري الإسكتلندي']),
  'bra': PlayerProfile(countryCode: 'BR', countryName: 'البرازيل', clubs: ['الدوري البرازيلي']),
  'arg': PlayerProfile(countryCode: 'AR', countryName: 'الأرجنتين', clubs: ['الدوري الأرجنتيني']),
  'ligamx': PlayerProfile(countryCode: 'MX', countryName: 'المكسيك', clubs: ['الدوري المكسيكي']),
  'mls': PlayerProfile(countryCode: 'US', countryName: 'أمريكا', clubs: ['الدوري الأمريكي']),
  'jleague': PlayerProfile(countryCode: 'JP', countryName: 'اليابان', clubs: ['الدوري الياباني']),
  'kleague': PlayerProfile(countryCode: 'KR', countryName: 'كوريا الجنوبية', clubs: ['الدوري الكوري']),
  'csl': PlayerProfile(countryCode: 'CN', countryName: 'الصين', clubs: ['الدوري الصيني']),
  'psl': PlayerProfile(countryCode: 'ZA', countryName: 'جنوب أفريقيا', clubs: ['الدوري الجنوب أفريقي']),
  'npfl': PlayerProfile(countryCode: 'NG', countryName: 'نيجيريا', clubs: ['الدوري النيجيري']),
  'aleague': PlayerProfile(countryCode: 'AU', countryName: 'أستراليا', clubs: ['الدوري الأسترالي']),
};
