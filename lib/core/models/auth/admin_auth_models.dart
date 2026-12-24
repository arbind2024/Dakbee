class AdminLoginResult {
  final bool requiresOtp;
  final String email;
  final String? sessionId;
  final String? accessToken;
  final String? refreshToken;
  final String? userId;
  final String? userName;

  const AdminLoginResult({
    required this.requiresOtp,
    required this.email,
    this.sessionId,
    this.accessToken,
    this.refreshToken,
    this.userId,
    this.userName,
  });

  factory AdminLoginResult.fromResponse(
    Map<String, dynamic> response, {
    required String email,
  }) {
    final data = _nestedMap(response);
    final token = _firstString(data, const [
      'accessToken',
      'access_token',
      'token',
    ]);
    final refresh = _firstString(data, const [
      'refreshToken',
      'refresh_token',
    ]);
    final requiresOtp =
        data['requiresOtp'] == true ||
        data['otpRequired'] == true ||
        data['isOtpRequired'] == true ||
        (token == null || token.isEmpty);

    final user = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : data;

    return AdminLoginResult(
      requiresOtp: requiresOtp,
      email: _firstString(data, const ['email']) ?? email,
      sessionId: _firstString(data, const [
        'sessionId',
        'session_id',
        'otpSessionId',
        'tempToken',
      ]),
      accessToken: token,
      refreshToken: refresh,
      userId: _firstString(user, const ['_id', 'id', 'userId']),
      userName: _firstString(user, const [
        'fullName',
        'name',
        'userName',
      ]),
    );
  }
}

class AdminOtpResult {
  final String? accessToken;
  final String? refreshToken;
  final String? userId;
  final String? userName;
  final String? email;

  const AdminOtpResult({
    this.accessToken,
    this.refreshToken,
    this.userId,
    this.userName,
    this.email,
  });

  factory AdminOtpResult.fromResponse(Map<String, dynamic> response) {
    final data = _nestedMap(response);
    final user = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : data;

    return AdminOtpResult(
      accessToken: _firstString(data, const [
        'accessToken',
        'access_token',
        'token',
      ]),
      refreshToken: _firstString(data, const [
        'refreshToken',
        'refresh_token',
      ]),
      userId: _firstString(user, const ['_id', 'id', 'userId']),
      userName: _firstString(user, const ['fullName', 'name', 'userName']),
      email: _firstString(user, const ['email']),
    );
  }
}

Map<String, dynamic> _nestedMap(Map<String, dynamic> response) {
  final data = response['data'];
  if (data is Map) {
    return Map<String, dynamic>.from(data);
  }
  return response;
}

String? _firstString(Map<String, dynamic> source, List<String> keys) {
  for (final key in keys) {
    final value = source[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
  }
  return null;
}
