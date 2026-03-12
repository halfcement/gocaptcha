import 'package:flutter/foundation.dart';

import 'click_data.dart';

/// 点击验证码事件回调
class ClickEvents {
  const ClickEvents({
    this.onClick,
    this.onConfirm,
    this.onRefresh,
    this.onClose,
  });

  /// 每次在图上点击时触发 (x, y)
  final void Function(int x, int y)? onClick;

  /// 用户点击「确认」时触发，参数为当前点击序列；reset 用于清空并关闭
  final void Function(List<ClickDot> dots, VoidCallback reset)? onConfirm;

  /// 用户点击刷新时触发
  final VoidCallback? onRefresh;

  /// 用户关闭验证码时触发
  final VoidCallback? onClose;
}
