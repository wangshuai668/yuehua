import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config_service.dart';

class ApiService {
  static const String _baseUrl =
      "https://api.deepseek.com/v1/chat/completions";
  static const String _model = "deepseek-chat";
  static const double _temperature = 0.6;

  Future<String> analyze(String prompt) async {
    final apiKey = ConfigService.apiKey;
    if (apiKey.isEmpty) {
      return "未配置 API Key，请在 config.json 或环境变量 YUEHUA_API_KEY 中设置";
    }

    try {
      final res = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $apiKey",
            },
            body: jsonEncode({
              "model": _model,
              "messages": [{"role": "user", "content": prompt}],
              "temperature": _temperature,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data["choices"][0]["message"]["content"] ?? "分析失败：返回内容为空";
      }
      return "分析失败（${res.statusCode}），请稍后重试";
    } catch (e) {
      return "网络请求失败：${e.toString()}";
    }
  }
}
