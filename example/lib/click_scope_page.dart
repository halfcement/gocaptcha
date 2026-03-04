import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gocaptcha/click/click.dart';
import 'package:http/http.dart' as http;

/// 点击验证 Scope API 示例页
///
/// 演示使用 [ClickCaptchaScope] + 独立子组件自由拼装 UI，
/// 不再受限于 [ClickCaptcha] 的固定布局。
class ClickScopePage extends StatefulWidget {
  const ClickScopePage({
    super.key,
    required this.captchaDataUrl,
    required this.captchaVerifyUrl,
  });

  final String captchaDataUrl;
  final String captchaVerifyUrl;

  @override
  State<ClickScopePage> createState() => _ClickScopePageState();
}

class _ClickScopePageState extends State<ClickScopePage> {
  // ── 网络请求 ───────────────────────────────────────────────────────────────

  Future<ClickData?> _getCaptcha() async {
    try {
      final res = await http.get(Uri.parse(widget.captchaDataUrl));
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) return null;

      final Map<String, dynamic> dataMap =
          decoded['data'] is Map<String, dynamic>
              ? decoded['data'] as Map<String, dynamic>
              : decoded;

      return ClickData(
        image: (dataMap['image_base64'] ?? dataMap['image']) as String?,
        thumb: (dataMap['thumb_base64'] ?? dataMap['thumb']) as String?,
        captchaId: dataMap['captcha_id']?.toString() ??
            dataMap['captchaId']?.toString(),
        captchaKey: dataMap['captcha_key']?.toString() ??
            dataMap['captchaKey']?.toString(),
      );
    } catch (e) {
      debugPrint('[ClickScope] getCaptcha error: $e');
      return null;
    }
  }

  Future<bool> _checkCaptcha(ClickCaptchaEndModel model) async {
    try {
      final res = await http.post(
        Uri.parse(widget.captchaVerifyUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(model.toJson()),
      );
      if (res.statusCode != 200) return false;
      final map = jsonDecode(res.body) as Map<String, dynamic>?;
      if (map == null) return false;
      final code = map['code'];
      if (code is num) return code == 0;
      return map['success'] == true;
    } catch (e) {
      debugPrint('[ClickScope] checkCaptcha error: $e');
      return false;
    }
  }

  // ── 打开对话框 ─────────────────────────────────────────────────────────────

  void _openCaptcha(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = Theme.of(context).colorScheme.primary;
    final bgColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final iconColor = isDark ? Colors.white70 : Colors.black54;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ClickCaptchaScope(
          getCaptcha: _getCaptcha,
          checkCaptcha: _checkCaptcha,
          onSuccess: () {
            Navigator.of(ctx).pop(true);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Verify Pass ✓')),
            );
          },
          onClose: () => Navigator.of(ctx).pop(false),
          config: ClickConfig(
            width: 320,
            height: 240,
            originalWidth: 300,
            originalHeight: 220,
            thumbWidth: 150,
            thumbHeight: 40,
            themeColor: accentColor,
            backgroundColor: bgColor,
            titleColor: textColor,
            iconColor: iconColor,
          ),
          // 完全自定义布局 ↓
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── 顶部：标题 + 提示图 ──────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Please click the characters in order',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 提示图，可自定义尺寸和圆角
                    const ClickThumbImage(
                      width: 120,
                      height: 36,
                      borderRadius: 6,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── 主验证图 ─────────────────────────────────────────────────
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const ClickMainImage(width: 320, height: 240),
                ),
                const SizedBox(height: 12),

                // ── 底部操作栏 ───────────────────────────────────────────────
                Row(
                  children: [
                    // 关闭按钮
                    ClickCloseButton(
                      child: Icon(Icons.close, size: 22, color: iconColor),
                    ),
                    const SizedBox(width: 8),
                    // 刷新按钮
                    ClickRefreshButton(
                      child: Icon(Icons.refresh, size: 22, color: iconColor),
                    ),
                    const Spacer(),
                    // 确认按钮，用 FilledButton 替代默认 ElevatedButton
                    ClickConfirmButton(
                      builder: (onPressed) => FilledButton(
                        onPressed: onPressed,
                        child: const Text('Confirm'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Click Captcha (Scope API)')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Uses ClickCaptchaScope + individual sub-widgets\n'
              'Layout is fully customizable by the caller.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _openCaptcha(context),
              child: const Text('Open Click Captcha (Scope)'),
            ),
          ],
        ),
      ),
    );
  }
}
