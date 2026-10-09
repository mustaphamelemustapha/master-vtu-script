class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'AXISVTU_API_BASE',
    defaultValue: 'https://api.kullomadata.com/api/v1',
  );
  
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'KULLOMA DATA',
  );
  
  static const String primaryHex = String.fromEnvironment(
    'PRIMARY_COLOR',
    defaultValue: '0xFF0B4FD2',
  );

  static const String logoAssetPath = String.fromEnvironment(
    'LOGO_ASSET',
    defaultValue: 'assets/brand/KullomaData.jpeg',
  );

  static const String supportDomain = String.fromEnvironment(
    'SUPPORT_DOMAIN',
    defaultValue: 'kullomadata.com',
  );

  static const String topicName = String.fromEnvironment(
    'TOPIC_NAME',
    defaultValue: 'kullomadata_users',
  );

  static const String prefixName = String.fromEnvironment(
    'PREFIX_NAME',
    defaultValue: 'kullomadata',
  );
}
