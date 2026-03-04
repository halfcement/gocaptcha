import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gocaptcha/click/click.dart';
import 'package:http/http.dart' as http;

/// 点击验证示例页（数据与校验使用 main 传入的 URL）
class ClickPage extends StatefulWidget {
  const ClickPage({
    super.key,
    required this.captchaDataUrl,
    required this.captchaVerifyUrl,
  });

  final String captchaDataUrl;
  final String captchaVerifyUrl;

  @override
  State<ClickPage> createState() => _ClickPageState();
}

class _ClickPageState extends State<ClickPage> {
  Future<ClickData?> getCaptcha() async {
    final url = widget.captchaDataUrl;
    debugPrint('[ClickCaptcha] GET $url');
    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) return null;

      final Map<String, dynamic> dataMap =
          decoded['data'] is Map<String, dynamic>
              ? decoded['data'] as Map<String, dynamic>
              : decoded;

      final image = (dataMap['image_base64'] ?? dataMap['image']) as String?;
      final thumb = (dataMap['thumb_base64'] ?? dataMap['thumb']) as String?;
      final captchaId =
          dataMap['captcha_id']?.toString() ?? dataMap['captchaId']?.toString();
      final captchaKey = dataMap['captcha_key']?.toString() ??
          dataMap['captchaKey']?.toString();

      return ClickData(
        image: image,
        thumb: thumb,
        captchaId: captchaId,
        captchaKey: captchaKey,
      );
    } catch (e) {
      debugPrint('[ClickCaptcha] getCaptcha error: $e');
      return null;
    }
  }

  Future<bool> checkCaptcha(ClickCaptchaEndModel model) async {
    final url = widget.captchaVerifyUrl;
    try {
      final res = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(model.toJson()),
      );
      if (res.statusCode != 200) return false;
      final map = jsonDecode(res.body) as Map<String, dynamic>?;
      if (map == null) return false;
      final code = map['code'];
      if (code is num) return code == 0;
      if (map['success'] == true) return true;
      return false;
    } catch (e) {
      debugPrint('[ClickCaptcha] checkCaptcha error: $e');
      return false;
    }
  }

  void _openCaptcha(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return ClickCaptcha(
          getCaptcha: getCaptcha,
          checkCaptcha: checkCaptcha,
          onSuccess: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Verify Pass ✓')),
            );
          },
          config: ClickConfig(
            title: 'Please click the characters in order',
            noVerifyCodeText: 'No Verify Code',
            // 颜色自动适配暗黑/亮色模式
            backgroundColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
            titleColor: isDark ? Colors.white : Colors.black87,
            iconColor: isDark ? Colors.white70 : Colors.black54,
          ),
          // [可选] 自定义 Confirm 按钮，替代默认 ElevatedButton
          // 若不传则使用内置按钮
          confirmBuilder: (onConfirm) => ElevatedButton(
            onPressed: onConfirm,
            child: const Text('Confirm'),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Click Captcha')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _openCaptcha(context),
          child: const Text('Open Click Captcha'),
        ),
      ),
    );
  }
}
