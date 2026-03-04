import 'dart:convert';
import 'dart:typed_data';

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
    this.confirmBuilder,
    this.controller,
  });

  /// 获取验证码数据
  final Future<ClickData?> Function() getCaptcha;

  /// 提交点击序列进行校验
  final Future<bool> Function(ClickCaptchaEndModel) checkCaptcha;

  /// 验证通过时回调
  final VoidCallback onSuccess;

  final String? title;
  final ClickConfig? config;
  final ClickEvents? events;

  /// 自定义确认按钮构建器
  final Widget Function(VoidCallback? onConfirm)? confirmBuilder;

  /// 外部控制器
  final ClickCaptchaController? controller;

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
    widget.controller?.bind(
      onConfirm: _onConfirm,
      onRefresh: _onRefresh,
      onClose: _onClose,
    );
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

    // 获取相对于显示的 UI 的坐标
    final double uiX = details.localPosition.dx;
    final double uiY = details.localPosition.dy;

    // 缩放坐标到原始图片尺寸（后端验证通常是基于原始尺寸的绝对坐标）
    final double scaleX = _config.originalWidth / _config.width;
    final double scaleY = _config.originalHeight / _config.height;

    final int x = (uiX * scaleX).toInt();
    final int y = (uiY * scaleY).toInt();

    final key = DateTime.now().millisecondsSinceEpoch;
    final index = _dots.length + 1;
    setState(() {
      // 记录缩放后的坐标以便发送给后端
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
      if (mounted && Navigator.canPop(context)) Navigator.of(context).pop();
    });
    final ok = await widget.checkCaptcha(endModel);
    if (!mounted) return;
    if (ok) {
      widget.onSuccess();
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop(true);
      }
    } else {
      _loadCaptcha();
    }
  }

  void _onClose() {
    widget.events?.onClose?.call();
    if (Navigator.canPop(context)) Navigator.of(context).pop();
  }

  void _onRefresh() {
    widget.events?.onRefresh?.call();
    _loadCaptcha();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = _config.backgroundColor ?? theme.cardColor;
    final titleColor = _config.titleColor ?? theme.textTheme.bodyLarge?.color;
    final iconColor = _config.iconColor ?? theme.iconTheme.color;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_data == null ||
        (_data!.image == null || _data!.image!.isEmpty) ||
        (_data!.thumb == null || _data!.thumb!.isEmpty)) {
      return Center(
        child: Text(
          _config.noVerifyCodeText,
          style: TextStyle(color: titleColor?.withOpacity(0.5)),
        ),
      );
    }

    final title = widget.title ?? _config.title;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      // 移除原有的固定 margin 和 Center，由调用方决定布局
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_config.showTheme)
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: _config.themeColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _config.horizontalPadding,
              vertical: _config.verticalPadding,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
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
                const SizedBox(height: 12),
                // 主图区域
                SizedBox(
                  width: _config.width,
                  height: _config.height,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          onTapDown: _onTapImage,
                          child: _buildImage(
                            _data!.image!,
                            width: _config.width,
                            height: _config.height,
                            fit: _config.imageFit,
                          ),
                        ),
                      ),
                      // 渲染点位时，需要将原始坐标反向缩放回 UI 坐标
                      ..._dots.map((dot) => _buildDot(dot)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildIconButton(
                        _config.closeWidget ?? const Icon(Icons.close),
                        _onClose,
                        iconColor),
                    const SizedBox(width: 8),
                    _buildIconButton(
                        _config.refreshWidget ?? const Icon(Icons.refresh),
                        _onRefresh,
                        iconColor),
                    const Spacer(),
                    _buildConfirmButton(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(Widget icon, VoidCallback onTap, Color? color) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        child: IconTheme(
          data: IconThemeData(
            size: _config.iconSize,
            color: color,
          ),
          child: icon,
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    final onConfirm = _dots.isEmpty ? null : _onConfirm;
    if (widget.confirmBuilder != null) {
      return widget.confirmBuilder!(onConfirm);
    }
    return ElevatedButton(
      onPressed: onConfirm,
      child: Text(_config.buttonText),
    );
  }

  Widget _buildDot(ClickDot dot) {
    final size = _config.dotSize;
    final half = size / 2;

    // 将存储的原始坐标缩放回当前 UI 坐标进行显示
    final double scaleX = _config.width / _config.originalWidth;
    final double scaleY = _config.height / _config.originalHeight;
    final double uiX = dot.x * scaleX;
    final double uiY = dot.y * scaleY;

    return Positioned(
      left: uiX - half,
      top: uiY - half,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _config.themeColor.withOpacity(0.9),
            border: Border.all(color: const Color(0xfff7f9fb), width: 3),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '${dot.index}',
            style: const TextStyle(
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
