import 'player_profiles.dart';
import 'profile_overrides.dart';

PlayerProfile? lookupProfile(String id, {List<String> tags = const []}) {
  return profileOverrides[id] ?? profileFor(id) ?? profileFromTags(tags);
}
