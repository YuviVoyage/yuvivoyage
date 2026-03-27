// lib/core/constants/app_constants.dart

class AppConstants {
  static const String appName = 'YuviVoyage';
  static const String appVersion = '7.0.0';
  static const String pinKey = 'yv_pin_hash';
  static const String themeKey = 'yv_theme';
  static const String onboardingKey = 'yv_onboarded';

  // Firestore collections
  static const String usersCol = 'users';
  static const String tripsCol = 'trips';
  static const String countriesCol = 'countries';
  static const String diaryCol = 'diary';
  static const String adventuresCol = 'adventures';
  static const String peopleCol = 'people';
  static const String documentsCol = 'documents';
  static const String expensesCol = 'expenses';
  static const String plannerCol = 'planner';
  static const String vaultCol = 'vault';
  static const String emergencyCol = 'emergency';
  static const String wondersCol = 'wonders';

  // Storage paths
  static const String avatarPath = 'avatars';
  static const String diaryMediaPath = 'diary_media';
  static const String docFilesPath = 'documents';
  static const String vaultFilesPath = 'vault';
  static const String gearPhotosPath = 'gear_photos';
  static const String peoplePhotosPath = 'people_photos';
}

class RegionConstants {
  static const Map<String, String> regionToContinent = {
    'North America': 'Americas',
    'Central America': 'Americas',
    'Caribbean': 'Americas',
    'Latin America': 'Americas',
    'South America': 'Americas',
    'Europe': 'Europe',
    'Africa': 'Africa',
    'Middle East': 'Asia',
    'Asia': 'Asia',
    'Indian Subcontinent': 'Asia',
    'Southeast Asia': 'Asia',
    'East Asia': 'Asia',
    'Central Asia': 'Asia',
    'Oceania': 'Oceania',
    'Polynesia': 'Oceania',
    'Antarctica': 'Antarctica',
  };

  static const List<String> allRegions = [
    'North America',
    'Central America',
    'Caribbean',
    'South America',
    'Latin America',
    'Europe',
    'Africa',
    'Middle East',
    'Indian Subcontinent',
    'Southeast Asia',
    'East Asia',
    'Central Asia',
    'Asia',
    'Oceania',
    'Polynesia',
    'Antarctica',
  ];
}

class PersonCategories {
  static const List<String> all = [
    'Friend', 'Best Friend', 'Girlfriend', 'Boyfriend', 'Partner',
    'Guide', 'Fellow Traveler', 'Local', 'Stranger', 'Colleague',
    'Family', 'Other',
  ];
}

class ExpenseCategories {
  static const List<Map<String, String>> all = [
    {'id': 'food', 'label': 'Food', 'icon': '🍽️'},
    {'id': 'stay', 'label': 'Stay', 'icon': '🏨'},
    {'id': 'travel', 'label': 'Travel', 'icon': '✈️'},
    {'id': 'shopping', 'label': 'Shopping', 'icon': '🛍️'},
    {'id': 'activities', 'label': 'Activities', 'icon': '⛰️'},
    {'id': 'misc', 'label': 'Misc', 'icon': '💸'},
  ];
}

class AdventureTypes {
  static const List<Map<String, String>> all = [
    {'id': 'train', 'label': 'Train', 'icon': '🚂'},
    {'id': 'bus', 'label': 'Bus', 'icon': '🚌'},
    {'id': 'car', 'label': 'Car', 'icon': '🚗'},
    {'id': 'bike', 'label': 'Bike', 'icon': '🏍️'},
    {'id': 'hike', 'label': 'Hike', 'icon': '⛰️'},
    {'id': 'cruise', 'label': 'Cruise', 'icon': '🚢'},
    {'id': 'flight', 'label': 'Flight', 'icon': '✈️'},
    {'id': 'other', 'label': 'Other', 'icon': '⚡'},
  ];
}

class DiaryTags {
  static const List<Map<String, dynamic>> all = [
    {'id': 'epic', 'label': 'Epic 🔥', 'color': 0xFFFF8C00},
    {'id': 'happy', 'label': 'Happy 😊', 'color': 0xFF30D158},
    {'id': 'shocked', 'label': 'Shocked 😲', 'color': 0xFFFF453A},
    {'id': 'bad', 'label': 'Bad Day 😢', 'color': 0xFF6B6B70},
    {'id': 'milestone', 'label': 'Milestone 🏆', 'color': 0xFFBF5AF2},
    {'id': 'secret', 'label': 'Secret 🤫', 'color': 0xFF0A84FF},
  ];
}

class PlanTypes {
  static const List<Map<String, String>> all = [
    {'id': 'flight', 'label': 'Flight', 'icon': '✈️'},
    {'id': 'stay', 'label': 'Stay', 'icon': '🏨'},
    {'id': 'activity', 'label': 'Activity', 'icon': '🎯'},
    {'id': 'transport', 'label': 'Transport', 'icon': '🚕'},
    {'id': 'food', 'label': 'Food', 'icon': '🍽️'},
    {'id': 'other', 'label': 'Other', 'icon': '📌'},
  ];
}

class VisaStatuses {
  static const List<String> all = [
    'Have Visa', 'Visa on Arrival', 'Visa Free',
    'Need to Apply', 'Applied', 'Expired', 'Rejected',
  ];
}

class DocumentCategories {
  static const List<String> all = [
    'Passport', 'Visa', 'Ticket', 'ID', 'Insurance', 'Other',
  ];
}

class SocialPlatforms {
  static const List<Map<String, dynamic>> all = [
    {'key': 'whatsapp', 'label': 'WhatsApp', 'icon': '💬', 'color': 0xFF25D366, 'urlPrefix': 'https://wa.me/'},
    {'key': 'instagram', 'label': 'Instagram', 'icon': '📸', 'color': 0xFFE1306C, 'urlPrefix': 'https://instagram.com/'},
    {'key': 'twitter', 'label': 'X / Twitter', 'icon': '𝕏', 'color': 0xFF000000, 'urlPrefix': 'https://x.com/'},
    {'key': 'telegram', 'label': 'Telegram', 'icon': '✈️', 'color': 0xFF0088CC, 'urlPrefix': 'https://t.me/'},
    {'key': 'snapchat', 'label': 'Snapchat', 'icon': '👻', 'color': 0xFFFFFC00, 'urlPrefix': 'https://snapchat.com/add/'},
    {'key': 'tiktok', 'label': 'TikTok', 'icon': '🎵', 'color': 0xFF000000, 'urlPrefix': 'https://tiktok.com/@'},
    {'key': 'wechat', 'label': 'WeChat', 'icon': '💚', 'color': 0xFF07C160, 'urlPrefix': 'weixin://dl/chat?'},
    {'key': 'youtube', 'label': 'YouTube', 'icon': '▶️', 'color': 0xFFFF0000, 'urlPrefix': 'https://youtube.com/@'},
    {'key': 'email', 'label': 'Email', 'icon': '✉️', 'color': 0xFF0A84FF, 'urlPrefix': 'mailto:'},
  ];
}

class Wonders {
  static const List<Map<String, String>> all = [
    {'name': 'Great Wall of China', 'location': 'China', 'flag': '🇨🇳', 'icon': '🏯'},
    {'name': 'Petra', 'location': 'Jordan', 'flag': '🇯🇴', 'icon': '🏛️'},
    {'name': 'Christ the Redeemer', 'location': 'Brazil', 'flag': '🇧🇷', 'icon': '✝️'},
    {'name': 'Machu Picchu', 'location': 'Peru', 'flag': '🇵🇪', 'icon': '🗿'},
    {'name': 'Chichen Itza', 'location': 'Mexico', 'flag': '🇲🇽', 'icon': '🔺'},
    {'name': 'Roman Colosseum', 'location': 'Italy', 'flag': '🇮🇹', 'icon': '🏟️'},
    {'name': 'Taj Mahal', 'location': 'India', 'flag': '🇮🇳', 'icon': '🕌'},
  ];
}

class BaseCountries {
  static const List<Map<String, String>> all = [
    // Caribbean
    {'name': 'Antigua & Barbuda', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇦🇬'},
    {'name': 'Bahamas', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇧🇸'},
    {'name': 'Barbados', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇧🇧'},
    {'name': 'Cuba', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇨🇺'},
    {'name': 'Dominica', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇩🇲'},
    {'name': 'Dominican Republic', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇩🇴'},
    {'name': 'Grenada', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇬🇩'},
    {'name': 'Haiti', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇭🇹'},
    {'name': 'Jamaica', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇯🇲'},
    {'name': 'Saint Kitts', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇰🇳'},
    {'name': 'Saint Lucia', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇱🇨'},
    {'name': 'Saint Vincent', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇻🇨'},
    {'name': 'Trinidad & Tobago', 'region': 'Caribbean', 'continent': 'Americas', 'flag': '🇹🇹'},
    // Central America
    {'name': 'Belize', 'region': 'Central America', 'continent': 'Americas', 'flag': '🇧🇿'},
    {'name': 'Costa Rica', 'region': 'Central America', 'continent': 'Americas', 'flag': '🇨🇷'},
    {'name': 'El Salvador', 'region': 'Central America', 'continent': 'Americas', 'flag': '🇸🇻'},
    {'name': 'Guatemala', 'region': 'Central America', 'continent': 'Americas', 'flag': '🇬🇹'},
    {'name': 'Honduras', 'region': 'Central America', 'continent': 'Americas', 'flag': '🇭🇳'},
    {'name': 'Mexico', 'region': 'Central America', 'continent': 'Americas', 'flag': '🇲🇽'},
    {'name': 'Nicaragua', 'region': 'Central America', 'continent': 'Americas', 'flag': '🇳🇮'},
    {'name': 'Panama', 'region': 'Central America', 'continent': 'Americas', 'flag': '🇵🇦'},
    // North America
    {'name': 'Canada', 'region': 'North America', 'continent': 'Americas', 'flag': '🇨🇦'},
    {'name': 'United States', 'region': 'North America', 'continent': 'Americas', 'flag': '🇺🇸'},
    // South America
    {'name': 'Argentina', 'region': 'South America', 'continent': 'Americas', 'flag': '🇦🇷'},
    {'name': 'Bolivia', 'region': 'South America', 'continent': 'Americas', 'flag': '🇧🇴'},
    {'name': 'Brazil', 'region': 'South America', 'continent': 'Americas', 'flag': '🇧🇷'},
    {'name': 'Chile', 'region': 'South America', 'continent': 'Americas', 'flag': '🇨🇱'},
    {'name': 'Colombia', 'region': 'South America', 'continent': 'Americas', 'flag': '🇨🇴'},
    {'name': 'Ecuador', 'region': 'South America', 'continent': 'Americas', 'flag': '🇪🇨'},
    {'name': 'Guyana', 'region': 'South America', 'continent': 'Americas', 'flag': '🇬🇾'},
    {'name': 'Paraguay', 'region': 'South America', 'continent': 'Americas', 'flag': '🇵🇾'},
    {'name': 'Peru', 'region': 'South America', 'continent': 'Americas', 'flag': '🇵🇪'},
    {'name': 'Suriname', 'region': 'South America', 'continent': 'Americas', 'flag': '🇸🇷'},
    {'name': 'Uruguay', 'region': 'South America', 'continent': 'Americas', 'flag': '🇺🇾'},
    {'name': 'Venezuela', 'region': 'South America', 'continent': 'Americas', 'flag': '🇻🇪'},
    // Europe
    {'name': 'Albania', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇦🇱'},
    {'name': 'Andorra', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇦🇩'},
    {'name': 'Austria', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇦🇹'},
    {'name': 'Belarus', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇧🇾'},
    {'name': 'Belgium', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇧🇪'},
    {'name': 'Bosnia', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇧🇦'},
    {'name': 'Bulgaria', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇧🇬'},
    {'name': 'Croatia', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇭🇷'},
    {'name': 'Czech Republic', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇨🇿'},
    {'name': 'Denmark', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇩🇰'},
    {'name': 'Estonia', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇪🇪'},
    {'name': 'Finland', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇫🇮'},
    {'name': 'France', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇫🇷'},
    {'name': 'Germany', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇩🇪'},
    {'name': 'Greece', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇬🇷'},
    {'name': 'Hungary', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇭🇺'},
    {'name': 'Iceland', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇮🇸'},
    {'name': 'Ireland', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇮🇪'},
    {'name': 'Italy', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇮🇹'},
    {'name': 'Kosovo', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇽🇰'},
    {'name': 'Latvia', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇱🇻'},
    {'name': 'Lithuania', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇱🇹'},
    {'name': 'Luxembourg', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇱🇺'},
    {'name': 'Malta', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇲🇹'},
    {'name': 'Moldova', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇲🇩'},
    {'name': 'Monaco', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇲🇨'},
    {'name': 'Netherlands', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇳🇱'},
    {'name': 'Norway', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇳🇴'},
    {'name': 'Poland', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇵🇱'},
    {'name': 'Portugal', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇵🇹'},
    {'name': 'Romania', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇷🇴'},
    {'name': 'Serbia', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇷🇸'},
    {'name': 'Slovakia', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇸🇰'},
    {'name': 'Slovenia', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇸🇮'},
    {'name': 'Spain', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇪🇸'},
    {'name': 'Sweden', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇸🇪'},
    {'name': 'Switzerland', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇨🇭'},
    {'name': 'Ukraine', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇺🇦'},
    {'name': 'United Kingdom', 'region': 'Europe', 'continent': 'Europe', 'flag': '🇬🇧'},
    // Africa
    {'name': 'Algeria', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇩🇿'},
    {'name': 'Angola', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇦🇴'},
    {'name': 'Egypt', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇪🇬'},
    {'name': 'Ethiopia', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇪🇹'},
    {'name': 'Ghana', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇬🇭'},
    {'name': 'Kenya', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇰🇪'},
    {'name': 'Morocco', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇲🇦'},
    {'name': 'Nigeria', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇳🇬'},
    {'name': 'South Africa', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇿🇦'},
    {'name': 'Tanzania', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇹🇿'},
    {'name': 'Tunisia', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇹🇳'},
    {'name': 'Uganda', 'region': 'Africa', 'continent': 'Africa', 'flag': '🇺🇬'},
    // Middle East
    {'name': 'Bahrain', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇧🇭'},
    {'name': 'Iran', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇮🇷'},
    {'name': 'Iraq', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇮🇶'},
    {'name': 'Israel', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇮🇱'},
    {'name': 'Jordan', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇯🇴'},
    {'name': 'Kuwait', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇰🇼'},
    {'name': 'Lebanon', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇱🇧'},
    {'name': 'Oman', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇴🇲'},
    {'name': 'Qatar', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇶🇦'},
    {'name': 'Saudi Arabia', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇸🇦'},
    {'name': 'Turkey', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇹🇷'},
    {'name': 'UAE', 'region': 'Middle East', 'continent': 'Asia', 'flag': '🇦🇪'},
    // Indian Subcontinent
    {'name': 'Bangladesh', 'region': 'Indian Subcontinent', 'continent': 'Asia', 'flag': '🇧🇩'},
    {'name': 'Bhutan', 'region': 'Indian Subcontinent', 'continent': 'Asia', 'flag': '🇧🇹'},
    {'name': 'India', 'region': 'Indian Subcontinent', 'continent': 'Asia', 'flag': '🇮🇳'},
    {'name': 'Maldives', 'region': 'Indian Subcontinent', 'continent': 'Asia', 'flag': '🇲🇻'},
    {'name': 'Nepal', 'region': 'Indian Subcontinent', 'continent': 'Asia', 'flag': '🇳🇵'},
    {'name': 'Pakistan', 'region': 'Indian Subcontinent', 'continent': 'Asia', 'flag': '🇵🇰'},
    {'name': 'Sri Lanka', 'region': 'Indian Subcontinent', 'continent': 'Asia', 'flag': '🇱🇰'},
    // Southeast Asia
    {'name': 'Brunei', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇧🇳'},
    {'name': 'Cambodia', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇰🇭'},
    {'name': 'Indonesia', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇮🇩'},
    {'name': 'Laos', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇱🇦'},
    {'name': 'Malaysia', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇲🇾'},
    {'name': 'Myanmar', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇲🇲'},
    {'name': 'Philippines', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇵🇭'},
    {'name': 'Singapore', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇸🇬'},
    {'name': 'Thailand', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇹🇭'},
    {'name': 'Vietnam', 'region': 'Southeast Asia', 'continent': 'Asia', 'flag': '🇻🇳'},
    // East Asia
    {'name': 'China', 'region': 'East Asia', 'continent': 'Asia', 'flag': '🇨🇳'},
    {'name': 'Japan', 'region': 'East Asia', 'continent': 'Asia', 'flag': '🇯🇵'},
    {'name': 'Mongolia', 'region': 'East Asia', 'continent': 'Asia', 'flag': '🇲🇳'},
    {'name': 'South Korea', 'region': 'East Asia', 'continent': 'Asia', 'flag': '🇰🇷'},
    {'name': 'Taiwan', 'region': 'East Asia', 'continent': 'Asia', 'flag': '🇹🇼'},
    // Central Asia
    {'name': 'Afghanistan', 'region': 'Central Asia', 'continent': 'Asia', 'flag': '🇦🇫'},
    {'name': 'Armenia', 'region': 'Central Asia', 'continent': 'Asia', 'flag': '🇦🇲'},
    {'name': 'Azerbaijan', 'region': 'Central Asia', 'continent': 'Asia', 'flag': '🇦🇿'},
    {'name': 'Georgia', 'region': 'Central Asia', 'continent': 'Asia', 'flag': '🇬🇪'},
    {'name': 'Kazakhstan', 'region': 'Central Asia', 'continent': 'Asia', 'flag': '🇰🇿'},
    {'name': 'Kyrgyzstan', 'region': 'Central Asia', 'continent': 'Asia', 'flag': '🇰🇬'},
    {'name': 'Russia', 'region': 'Central Asia', 'continent': 'Asia', 'flag': '🇷🇺'},
    {'name': 'Uzbekistan', 'region': 'Central Asia', 'continent': 'Asia', 'flag': '🇺🇿'},
    // Oceania
    {'name': 'Australia', 'region': 'Oceania', 'continent': 'Oceania', 'flag': '🇦🇺'},
    {'name': 'Fiji', 'region': 'Oceania', 'continent': 'Oceania', 'flag': '🇫🇯'},
    {'name': 'New Zealand', 'region': 'Oceania', 'continent': 'Oceania', 'flag': '🇳🇿'},
    {'name': 'Papua New Guinea', 'region': 'Oceania', 'continent': 'Oceania', 'flag': '🇵🇬'},
    // Polynesia
    {'name': 'Samoa', 'region': 'Polynesia', 'continent': 'Oceania', 'flag': '🇼🇸'},
    {'name': 'Tonga', 'region': 'Polynesia', 'continent': 'Oceania', 'flag': '🇹🇴'},
    {'name': 'Tuvalu', 'region': 'Polynesia', 'continent': 'Oceania', 'flag': '🇹🇻'},
  ];
}
