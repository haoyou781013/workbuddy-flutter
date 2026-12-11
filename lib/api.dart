import 'dart:convert';
import 'dart:io';

/// 网关 HTTP 客户端：默认直连本机 127.0.0.1:8888。
/// 面板接口需要 X-Panel-Token（/panel/login 换到）。
class WbApi {
  WbApi._();
  static final WbApi instance = WbApi._();

  String host = '127.0.0.1';
  int port = 8888;
  String? panelToken;

  String get baseUrl => 'http://$host:$port';

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool panel = false,
    int timeout = 15,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.openUrl(method, Uri.parse('$baseUrl$path'))
          .timeout(Duration(seconds: timeout));
      req.headers.set('Content-Type', 'application/json');
      if (panel && panelToken != null) {
        req.headers.set('X-Panel-Token', panelToken!);
      }
      if (body != null) req.add(utf8.encode(jsonEncode(body)));
      final resp = await req.close().timeout(Duration(seconds: timeout));
      final text = await resp.transform(utf8.decoder).join();
      if (resp.statusCode >= 400) {
        throw HttpException('HTTP ${resp.statusCode}: $text');
      }
      if (text.isEmpty) return const {};
      final decoded = jsonDecode(text);
      return decoded is Map<String, dynamic> ? decoded : {'data': decoded};
    } finally {
      client.close(force: true);
    }
  }

  /// 无认证的健康信息（账号数、模型就绪情况）
  Future<Map<String, dynamic>> health() => _request('GET', '/health');

  Future<Map<String, dynamic>> models() => _request('GET', '/v1/models');

  Future<Map<String, dynamic>> panelStatus() =>
      _request('GET', '/panel/status', panel: true);

  /// 面板密码登录，成功后缓存 token
  Future<Map<String, dynamic>> login(String password) async {
    final r = await _request('POST', '/panel/login', body: {'password': password});
    final token = r['token']?.toString();
    if (token != null && token.isNotEmpty) panelToken = token;
    return r;
  }

  Future<Map<String, dynamic>> accounts({String? realm}) => _request(
        'GET',
        '/accounts${realm == null ? '' : '?realm=$realm'}',
        panel: true,
      );

  /// 用量快照；[range] 取 today/3d/week/month/30d/all
  Future<Map<String, dynamic>> usage(String range) =>
      _request('GET', '/usage?range=$range', panel: true);
}
