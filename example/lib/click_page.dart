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
      debugPrint('[ClickCaptcha] response status=${res.statusCode} bodyLength=${res.body.length}');
      if (res.statusCode != 200) {
        debugPrint('[ClickCaptcha] 非 200 直接返回 null，body 前 200 字: ${res.body.length > 200 ? res.body.substring(0, 200) : res.body}');
        return null;
      }
      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        debugPrint('[ClickCaptcha] 返回不是 Map，类型: ${decoded.runtimeType}');
        return null;
      }
      final map = decoded;
      debugPrint('[ClickCaptcha] 返回字段: ${map.keys.toList()}');

      // 兼容 data 包裹：{ "data": { ... } }
      final Map<String, dynamic> dataMap = map['data'] is Map<String, dynamic>
          ? map['data'] as Map<String, dynamic>
          : map;

      // 兼容后端 snake_case：image_base64 / thumb_base64 / captcha_key / captcha_id
      final image = (dataMap['image_base64'] ?? dataMap['image']) as String?;
      final thumb = (dataMap['thumb_base64'] ?? dataMap['thumb']) as String?;
      final captchaId = dataMap['captcha_id']?.toString() ?? dataMap['captchaId']?.toString();
      final captchaKey = dataMap['captcha_key']?.toString() ?? dataMap['captchaKey']?.toString();

      debugPrint('[ClickCaptcha] image=${image != null ? "${image.length} 字符" : "null"} thumb=${thumb != null ? "${thumb.length} 字符" : "null"} id=$captchaId key=$captchaKey');

      if (image == null || image.isEmpty || thumb == null || thumb.isEmpty) {
        debugPrint('[ClickCaptcha] image 或 thumb 为空，视为无验证码');
      }

      return ClickData(
        image: image,
        thumb: thumb,
        captchaId: captchaId,
        captchaKey: captchaKey,
      );
    } catch (e, st) {
      debugPrint('[ClickCaptcha] getCaptcha 异常: $e');
      debugPrint('[ClickCaptcha] $st');
      return null;
    }
  }

  Future<bool> checkCaptcha(ClickCaptchaEndModel model) async {
    final url = widget.captchaVerifyUrl;
    debugPrint('[ClickCaptcha] POST $url body=${model.toJson()}');
    try {
      final res = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(model.toJson()),
      );
      debugPrint('[ClickCaptcha] verify status=${res.statusCode} body=${res.body}');
      if (res.statusCode != 200) return false;
      final map = jsonDecode(res.body) as Map<String, dynamic>?;
      if (map == null) return false;
      // 常见返回：code == 0 或 success == true 表示通过
      final code = map['code'];
      final success = map['success'];
      if (code != null && code is num) return code == 0;
      if (success == true) return true;
      return false;
    } catch (e, st) {
      debugPrint('[ClickCaptcha] checkCaptcha 异常: $e');
      debugPrint('[ClickCaptcha] $st');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Click Captcha')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => ClickCaptcha(
                    getCaptcha: getCaptcha,
                    checkCaptcha: checkCaptcha,
                    onSuccess: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Verify Pass')),
                      );
                    },
                    config: const ClickConfig(
                      title: 'Please click the text in the image in order',
                      buttonText: 'Confirm',
                      noVerifyCodeText: "No Verify Code"
                    ),
                  ),
                );
              },
              child: const Text('Open Click Captcha'),
            ),
          ],
        ),
      ),
    );
  }
}
