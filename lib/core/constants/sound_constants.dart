class SoundConstants {
  // Notification Channel Keys
  static const String channelAlarms = 'paste2plan_alarms';
  static const String channelReminders = 'paste2plan_reminders';
  static const String channelHabits = 'paste2plan_habits';
  static const String channelFocus = 'paste2plan_focus';

  // Sound Profile Names & Asset Paths
  static const String soundStudy = 'resource://raw/res_sound_study';
  static const String soundGym = 'resource://raw/res_sound_gym';
  static const String soundWakeUp = 'resource://raw/res_sound_wakeup';
  static const String soundMeeting = 'resource://raw/res_sound_meeting';
  static const String soundMeditation = 'resource://raw/res_sound_zen';
  static const String soundDefault = 'resource://raw/res_sound_default';

  // Tone Map for categories
  static String getToneForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'study':
      case 'ai & ml':
      case 'reading':
      case 'learning':
        return soundStudy;
      case 'gym':
      case 'workout':
      case 'exercise':
      case 'running':
        return soundGym;
      case 'sleep':
      case 'wake up':
      case 'morning':
        return soundWakeUp;
      case 'meeting':
      case 'call':
      case 'work':
        return soundMeeting;
      case 'meditation':
      case 'relax':
        return soundMeditation;
      default:
        return soundDefault;
    }
  }

  static String getToneDisplayName(String toneResource) {
    if (toneResource.contains('study')) return 'Deep Focus Chime';
    if (toneResource.contains('gym')) return 'Energetic Horn & Bass';
    if (toneResource.contains('wakeup')) return 'Sunrise Acoustic Melodies';
    if (toneResource.contains('meeting')) return 'Executive Pulse';
    if (toneResource.contains('zen')) return 'Tibetan Bowl Glow';
    return 'Modern Crystal Pulse';
  }
}
