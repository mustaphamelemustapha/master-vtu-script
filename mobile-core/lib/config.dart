class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'AXISVTU_API_BASE',
    defaultValue: 'https://vtu-backend-8gsi.onrender.com/api/v1',
  );
  
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'KULLOMA DATA',
  );
  
  static const String primaryHex = String.fromEnvironment(
    'PRIMARY_COLOR',
    defaultValue: '0xFF0B4FD2',
  );
}
