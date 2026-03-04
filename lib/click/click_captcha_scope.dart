import 'package:flutter/widgets.dart';

import 'click_captcha_end_model.dart';
import 'click_captcha_notifier.dart';
import 'click_config.dart';
import 'click_data.dart';

class _ScopeInherited extends InheritedNotifier<ClickCaptchaNotifier> {
  const _ScopeInherited({
    required super.notifier,
    required super.child,
  });
}

/// 点击验证码 Scope，将状态注入子组件树。
///
/// 配合 [ClickThumbImage]、[ClickMainImage]、[ClickRefreshButton]、
/// [ClickCloseButton]、[ClickConfirmButton] 等子组件自由布局，
/// 完全由调用方决定 UI 结构。
///
/// 示例：
/// ```dart
/// ClickCaptchaScope(
///   getCaptcha: ...,
///   checkCaptcha: ...,
///   onSuccess: () => Navigator.pop(context, true),
///   onClose: () => Navigator.pop(context),
///   child: Column(
///     children: [
///       Row(children: [
///         Expanded(child: Text('请按顺序点击图中文字')),
///         ClickThumbImage(),
///       ]),
///       ClickMainImage(width: 320, height: 240),
///       Row(children: [
///         ClickCloseButton(),
///         ClickRefreshButton(),
///         Spacer(),
///         ClickConfirmButton(),
///       ]),
///     ],
///   ),
/// )
/// ```
class ClickCaptchaScope extends StatefulWidget {
  const ClickCaptchaScope({
    super.key,
    required this.getCaptcha,
    required this.checkCaptcha,
    required this.onSuccess,
    this.onClose,
    this.config,
    required this.child,
  });

  final Future<ClickData?> Function() getCaptcha;
  final Future<bool> Function(ClickCaptchaEndModel) checkCaptcha;

  /// 验证通过时回调，通常在此处关闭对话框并返回结果
  final VoidCallback onSuccess;

  /// 用户请求关闭时回调（关闭按钮/取消），为 null 则无操作
  final VoidCallback? onClose;

  final ClickConfig? config;
  final Widget child;

  /// 从 context 获取 [ClickCaptchaNotifier]，必须在 [ClickCaptchaScope] 子树内调用
  static ClickCaptchaNotifier of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<_ScopeInherited>();
    assert(
      inherited != null,
      'ClickCaptchaScope.of() called outside of a ClickCaptchaScope',
    );
    return inherited!.notifier!;
  }

  @override
  State<ClickCaptchaScope> createState() => _ClickCaptchaScopeState();
}

class _ClickCaptchaScopeState extends State<ClickCaptchaScope> {
  late ClickCaptchaNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = ClickCaptchaNotifier(
      getCaptcha: widget.getCaptcha,
      checkCaptcha: widget.checkCaptcha,
      onSuccess: widget.onSuccess,
      onClose: widget.onClose,
      config: widget.config,
    );
    _notifier.load();
  }

  @override
  void didUpdateWidget(ClickCaptchaScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    _notifier.updateCallbacks(
      onSuccess: widget.onSuccess,
      onClose: widget.onClose,
    );
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ScopeInherited(
      notifier: _notifier,
      child: widget.child,
    );
  }
}
