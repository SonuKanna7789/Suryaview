class AppConstants {
  static const appName = 'SuryaView India';
  static const baseUrl = 'https://suryaview-api-1.onrender.com/api/v1';

  // WARNING: Embedding an API key in a Flutter APK is insecure — the key can
  // be extracted from the compiled binary with apktool or similar. Before
  // shipping to production, proxy this call through your .NET API so the key
  // stays server-side only (add POST /api/v1/roof/visualize on the backend).
  static const openAiApiKey = 'OPENAI_API_KEY';
}

class ApiEndpoints {
  static const _base = AppConstants.baseUrl;

  // Auth
  static const register        = '$_base/auth/register';
  static const login           = '$_base/auth/login';
  static const adminLogin      = '$_base/auth/admin/login';
  static const me              = '$_base/auth/me';

  // Roof
  static const roofScan        = '$_base/roof/scan';
  static const roofScans       = '$_base/roof/scans';
  static String roofEstimate(String scanId) => '$_base/roof/estimate/$scanId';

  // Installers
  static const installers      = '$_base/installers';
  static String installer(String id) => '$_base/installers/$id';

  // Leads
  static const leads           = '$_base/leads';

  // Admin
  static const adminStats      = '$_base/admin/stats';
  static const adminUsers      = '$_base/admin/users';
  static const adminInstallers = '$_base/admin/installers';
  static const adminLeads      = '$_base/admin/leads';
  static const adminLoginLogs  = '$_base/admin/analytics/logins';
}
