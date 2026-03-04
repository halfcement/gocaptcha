import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'click_captcha_scope.dart';
import 'click_config.dart';
import 'click_data.dart';

// ──────────────────────────────────────────────────────────────────────────────
// 辅助：图片解码
// ──────────────────────────────────────────────────────────────────────────────

Uint8List? _decodeBase64Image(String src) {
  if (!src.startsWith('data:')) return null;
  final base64Str = src.contains(',') ? src.split(',').last : src;
  try {
    return base64Decode(base64Str);
  } catch (_) {
    return null;
  }
}

Widget _buildImageWidget(
  String src, {
  required double width,
  required double height,
  BoxFit fit = BoxFit.fill,
}) {
  final bytes = _decodeBase64Image(src);
  if (bytes != null) {
    return Image.memory(bytes, width: width, height: height, fit: fit,
        gaplessPlayback: true);
  }
  return Image.network(src, width: width, height: height, fit: fit);
}

// ──────────────────────────────────────────────────────────────────────────────
// ClickThumbImage - 提示图（thumb）
// ──────────────────────────────────────────────────────────────────────────────

/// 提示图：展示用户需要找到并点击的目标图案。
///
/// 尺寸优先使用传入的 [width]/[height]，否则从 [ClickConfig] 读取默认值。
class ClickThumbImage extends StatelessWidget {
  const ClickThumbImage({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 4,
    this.fit = BoxFit.fill,
  });

  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final notifier = ClickCaptchaScope.of(context);
    final config = notifier.config;
    final data = notifier.data;

    if (data?.thumb == null || data!.thumb!.isEmpty) {
      return const SizedBox.shrink();
    }

    final w = width ?? config.thumbWidth;
    final h = height ?? config.thumbHeight;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: _buildImageWidget(data.thumb!, width: w, height: h, fit: fit),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// ClickMainImage - 主验证图（带点击与点位叠加）
// ──────────────────────────────────────────────────────────────────────────────

/// 主验证图：渲染验证码图片，处理用户点击，并叠加点位标记。
///
/// 尺寸优先使用传入的 [width]/[height]，否则从 [ClickConfig] 读取默认值。
/// 坐标缩放基于实际显示尺寸与 [ClickConfig.originalWidth]/[ClickConfig.originalHeight]。
class ClickMainImage extends StatelessWidget {
  const ClickMainImage({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final notifier = ClickCaptchaScope.of(context);
    final config = notifier.config;
    final w = width ?? config.width;
    final h = height ?? config.height;

    if (notifier.loading) {
      return SizedBox(
        width: w,
        height: h,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final data = notifier.data;
    if (data?.image == null || data!.image!.isEmpty) {
      return SizedBox(
        width: w,
        height: h,
        child: Center(
          child: Text(
            config.noVerifyCodeText,
            style: TextStyle(color: Colors.grey.withOpacity(0.6)),
          ),
        ),
      );
    }

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTapDown: (details) {
                final scaleX = config.originalWidth / w;
                final scaleY = config.originalHeight / h;
                final x = (details.localPosition.dx * scaleX).toInt();
                final y = (details.localPosition.dy * scaleY).toInt();
                notifier.addDot(x, y);
              },
              child: _buildImageWidget(
                data.image!,
                width: w,
                height: h,
                fit: config.imageFit,
              ),
            ),
          ),
          ...notifier.dots.map((dot) => _buildDot(dot, config, w, h)),
        ],
      ),
    );
  }

  Widget _buildDot(
      ClickDot dot, ClickConfig config, double displayW, double displayH) {
    final size = config.dotSize;
    final half = size / 2;
    final scaleX = displayW / config.originalWidth;
    final scaleY = displayH / config.originalHeight;

    return Positioned(
      left: dot.x * scaleX - half,
      top: dot.y * scaleY - half,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: config.themeColor.withOpacity(0.9),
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
}

// ──────────────────────────────────────────────────────────────────────────────
// ClickRefreshButton - 刷新按钮
// ──────────────────────────────────────────────────────────────────────────────

/// 刷新按钮：点击后重新加载验证码。
///
/// 不传 [child] 时使用 [ClickConfig.refreshWidget]，最终回退到 [Icons.refresh]。
class ClickRefreshButton extends StatelessWidget {
  const ClickRefreshButton({super.key, this.child});

  /// 自定义图标/组件，为 null 时使用配置中的默认值
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final notifier = ClickCaptchaScope.of(context);
    final config = notifier.config;
    final icon = child ??
        config.refreshWidget ??
        Icon(Icons.refresh, size: config.iconSize, color: config.iconColor);

    return GestureDetector(
      onTap: notifier.refresh,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: icon,
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// ClickCloseButton - 关闭/取消按钮
// ──────────────────────────────────────────────────────────────────────────────

/// 关闭/取消按钮：点击后调用 [ClickCaptchaScope.onClose]。
///
/// 不传 [child] 时使用 [ClickConfig.closeWidget]，最终回退到 [Icons.close]。
class ClickCloseButton extends StatelessWidget {
  const ClickCloseButton({super.key, this.child});

  /// 自定义图标/组件，为 null 时使用配置中的默认值
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final notifier = ClickCaptchaScope.of(context);
    final config = notifier.config;
    final icon = child ??
        config.closeWidget ??
        Icon(Icons.close, size: config.iconSize, color: config.iconColor);

    return GestureDetector(
      onTap: notifier.close,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: icon,
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// ClickConfirmButton - 确认提交按钮
// ──────────────────────────────────────────────────────────────────────────────

/// 确认提交按钮：点击序列不为空时才可用。
///
/// 传入 [builder] 可完全自定义按钮样式，参数 `onPressed` 在未选点时为 null（禁用态）。
/// 不传 [builder] 则使用内置 [ElevatedButton]。
class ClickConfirmButton extends StatelessWidget {
  const ClickConfirmButton({super.key, this.builder});

  /// 自定义构建，`onPressed` 为 null 表示禁用（用户还未点任何位置）
  final Widget Function(VoidCallback? onPressed)? builder;

  @override
  Widget build(BuildContext context) {
    final notifier = ClickCaptchaScope.of(context);
    final config = notifier.config;
    final VoidCallback? onPressed = notifier.hasEnoughDots ? notifier.confirm : null;

    if (builder != null) return builder!(onPressed);

    return ElevatedButton(
      onPressed: onPressed,
      child: Text(config.buttonText),
    );
  }
}
