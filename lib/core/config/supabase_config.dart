/// Параметри Supabase Storage (Project Settings → API).
/// Значення можна передати під час збирання, без зміни коду:
///   --dart-define=SUPABASE_URL=https://xxxx.supabase.co
///   --dart-define=SUPABASE_ANON_KEY=...
/// Якщо параметри не передано, використовуються значення за замовчуванням нижче.
/// Anon-ключ публічний за задумом; права обмежують Storage Policies
/// (див. supabase_storage_policies.sql).
class SupabaseConfig {
  SupabaseConfig._();

  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  // Впишіть свої значення за замовчуванням (для локального запуску без define).
  static const _defaultUrl = 'https://wudpdhpcvpxysxghenpf.supabase.co';
  static const _defaultAnonKey = 'sb_publishable_mPrF9msjgUdCC1Q7hWzDiA_LAp-eeN9';

  static String get url => _url.isEmpty ? _defaultUrl : _url;
  static String get anonKey => _anonKey.isEmpty ? _defaultAnonKey : _anonKey;

  /// Публічний bucket для фото речей і аватарів.
  static const bucket = 'wardrobe-photos';
}
