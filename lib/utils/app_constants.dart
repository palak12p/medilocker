class AppConstants {
  static const reportsCollection = 'reports';
  static const remindersCollection = 'reminders';
  static const usersCollection = 'users';
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  static const aiProvider = String.fromEnvironment(
    'AI_PROVIDER',
    defaultValue: 'gemini',
  );
  static const aiApiKey = String.fromEnvironment(
    'AI_API_KEY',
    defaultValue: '',
  );
  static const aiModel = String.fromEnvironment(
    'AI_MODEL',
    defaultValue: 'gemini-1.5-flash',
  );
}
