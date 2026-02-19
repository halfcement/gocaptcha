import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'click_config.dart';
import 'click_data.dart';
import 'click_captcha_end_model.dart';
import 'click_events.dart';

/// 点击图形验证码：用户按顺序在图上点击若干点后提交验证。
class ClickCaptcha extends StatefulWidget {
  const ClickCaptcha({
    super.key,
    required this.getCaptcha,
    required this.checkCaptcha,
    required this.onSuccess,
    this.title,
    this.config,
    this.events,
  });

  /// 获取验证码数据（主图、缩略图等）
  final Future<ClickData?> Function() getCaptcha;

  /// 提交点击序列进行校验，返回是否通过
  final Future<bool> Function(ClickCaptchaEndModel) checkCaptcha;

  /// 验证通过时回调
  final VoidCallback onSuccess;

  /// 标题，覆盖 config.title
  final String? title;

  /// 样式与文案配置
  final ClickConfig? config;

  /// 事件回调（可选）
  final ClickEvents? events;

  @override
  State<ClickCaptcha> createState() => _ClickCaptchaState();
}

class _ClickCaptchaState extends State<ClickCaptcha> {
  ClickData? _data;
  bool _loading = true;
  final List<ClickDot> _dots = [];
  late ClickConfig _config;
  String? _captchaId;
  String? _captchaKey;

  @override
  void initState() {
    super.initState();
    _config = widget.config ?? ClickConfig.defaultConfig;
    _loadCaptcha();
  }

  Future<void> _loadCaptcha() async {
    setState(() {
      _loading = true;
      _data = null;
      _dots.clear();
    });
    final data = await widget.getCaptcha();
    if (!mounted) return;
    setState(() {
      _data = data;
      _loading = false;
      _captchaId = data?.captchaId;
      _captchaKey = data?.captchaKey;
    });
  }

  void _resetDots() {
    setState(() => _dots.clear());
  }

  void _onTapImage(TapDownDetails details) {
    if (_data?.image == null) return;
    final x = details.localPosition.dx.toInt();
    final y = details.localPosition.dy.toInt();
    final key = DateTime.now().millisecondsSinceEpoch;
    final index = _dots.length + 1;
    setState(() {
      _dots.add(ClickDot(key: key, index: index, x: x, y: y));
    });
    widget.events?.onClick?.call(x, y);
  }

  Future<void> _onConfirm() async {
    if (_dots.isEmpty || _data == null) return;
    final endModel = ClickCaptchaEndModel(
      captchaId: _captchaId,
      captchaKey: _captchaKey,
      captchaValue: ClickCaptchaEndModel.dotsToValue(_dots),
      dots: List.from(_dots),
    );
    widget.events?.onConfirm?.call(_dots, () {
      _resetDots();
      if (mounted) Navigator.of(context).pop();
    });
    final ok = await widget.checkCaptcha(endModel);
    if (!mounted) return;
    if (ok) {
      widget.onSuccess();
      Navigator.of(context).pop(context);
    } else {
      _loadCaptcha();
    }
  }

  void _onClose() {
    widget.events?.onClose?.call();
    Navigator.of(context).pop();
  }

  void _onRefresh() {
    widget.events?.onRefresh?.call();
    _loadCaptcha();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Material(
        type: MaterialType.transparency,
        child: Center(child: CupertinoActivityIndicator()),
      );
    }
    if (_data == null ||
        (_data!.image == null || _data!.image!.isEmpty) ||
        (_data!.thumb == null || _data!.thumb!.isEmpty)) {
      return Material(
        type: MaterialType.transparency,
        child: Center(
          child: Text(_config.noVerifyCodeText, style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    final title = widget.title ?? _config.title;
    final w = _config.width;
    final h = _config.height;
    final hPad = _config.horizontalPadding;
    final vPad = _config.verticalPadding;

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          margin: EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_config.showTheme)
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: hPad,
                  vertical: vPad,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Spacer(),
                        if (_data!.thumb != null && _data!.thumb!.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: _buildImage(
                              _data!.thumb!,
                              width: _config.thumbWidth,
                              height: _config.thumbHeight,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 12),
                    SizedBox(
                      width: w,
                      height: h,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: GestureDetector(
                              onTapDown: _onTapImage,
                              child: _buildImage(
                                _data!.image!,
                                width: w,
                                height: h,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          ..._dots.map((dot) => _buildDot(dot)),
                        ],
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: _onClose,
                              child: Icon(
                                CupertinoIcons.clear_circled,
                                size: _config.iconSize,
                              ),
                            ),
                            SizedBox(width: 12),
                            GestureDetector(
                              onTap: _onRefresh,
                              child: Icon(
                                CupertinoIcons.refresh_circled,
                                size: _config.iconSize,
                              ),
                            ),
                          ],
                        ),
                        Spacer(),
                        ElevatedButton(
                          onPressed: _dots.isEmpty ? null : _onConfirm,
                          child: Text(_config.buttonText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDot(ClickDot dot) {
    final size = _config.dotSize;
    final half = size / 2;
    return Positioned(
      left: dot.x - half - 1,
      top: dot.y - half - 1,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.9),
            border: Border.all(color: Color(0xfff7f9fb), width: 3),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '${dot.index}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(
    String src, {
    required double width,
    required double height,
    BoxFit fit = BoxFit.contain,
  }) {
    final bytes = _decodeImage(src);
    if (bytes != null) {
      return Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
        gaplessPlayback: true,
      );
    }
    return Image.network(
      src,
      width: width,
      height: height,
      fit: fit,
    );
  }

  Uint8List? _decodeImage(String src) {
    if (src.startsWith('data:')) {
      final base64 = src.contains(',') ? src.split(',').last : src;
      try {
        return base64Decode(base64);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
