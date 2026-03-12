import 'package:flutter/material.dart';

/// 点击验证码配置
class ClickConfig {
  const ClickConfig({
    this.width = 300,
    this.height = 220,
    this.originalWidth = 300,
    this.originalHeight = 220,
    this.thumbWidth = 150,
    this.thumbHeight = 40,
    this.verticalPadding = 16,
    this.horizontalPadding = 12,
    this.showTheme = true,
    this.themeColor = Colors.blue,
    this.title = 'Please click the characters in order',
    this.noVerifyCodeText = 'No captcha available',
    this.buttonText = 'Confirm',
    this.iconSize = 22,
    this.dotSize = 24,
    this.imageFit = BoxFit.fill,
    this.backgroundColor,
    this.titleColor,
    this.iconColor,
    this.closeWidget,
    this.refreshWidget,
  });

  /// UI 显示宽度
  final double width;

  /// UI 显示高度
  final double height;

  /// 验证码图片的原始宽度（用于坐标缩放适配，默认 300）
  final double originalWidth;

  /// 验证码图片的原始高度（用于坐标缩放适配，默认 220）
  final double originalHeight;

  final double thumbWidth;
  final double thumbHeight;
  final double verticalPadding;
  final double horizontalPadding;

  /// 是否显示顶部色条
  final bool showTheme;

  /// 顶部色条颜色
  final Color themeColor;

  /// 容器背景色（null 则跟随主题）
  final Color? backgroundColor;

  /// 标题文字颜色
  final Color? titleColor;

  /// 图标颜色
  final Color? iconColor;

  final String title;
  final String buttonText;
  final String noVerifyCodeText;
  final double iconSize;
  final double dotSize;

  /// 图片填充方式，默认 BoxFit.fill 以确保完整显示并简化坐标映射
  final BoxFit imageFit;

  /// 自定义关闭图标组件
  final Widget? closeWidget;

  /// 自定义刷新图标组件
  final Widget? refreshWidget;

  static ClickConfig get defaultConfig => const ClickConfig();
}

/// 点击验证码控制器，允许外部触发操作
class ClickCaptchaController {
  VoidCallback? _onConfirm;
  VoidCallback? _onRefresh;
  VoidCallback? _onClose;

  /// 内部调用的绑定方法
  void bind({
    VoidCallback? onConfirm,
    VoidCallback? onRefresh,
    VoidCallback? onClose,
  }) {
    _onConfirm = onConfirm;
    _onRefresh = onRefresh;
    _onClose = onClose;
  }

  /// 触发确认逻辑
  void confirm() => _onConfirm?.call();

  /// 触发刷新逻辑
  void refresh() => _onRefresh?.call();

  /// 触发关闭逻辑
  void close() => _onClose?.call();
}
