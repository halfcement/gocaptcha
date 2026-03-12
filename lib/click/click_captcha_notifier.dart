import 'package:flutter/foundation.dart';

import 'click_captcha_end_model.dart';
import 'click_config.dart';
import 'click_data.dart';

/// 点击验证码状态管理，配合 [ClickCaptchaScope] 使用。
///
/// 持有加载状态、图片数据、用户点击序列，并暴露所有交互动作。
class ClickCaptchaNotifier extends ChangeNotifier {
  ClickCaptchaNotifier({
    required this.getCaptcha,
    required this.checkCaptcha,
    required VoidCallback onSuccess,
    VoidCallback? onClose,
    ClickConfig? config,
  })  : _onSuccess = onSuccess,
        _onClose = onClose,
        _config = config ?? ClickConfig.defaultConfig;

  final Future<ClickData?> Function() getCaptcha;
  final Future<bool> Function(ClickCaptchaEndModel) checkCaptcha;

  VoidCallback _onSuccess;
  VoidCallback? _onClose;
  final ClickConfig _config;

  ClickConfig get config => _config;

  ClickData? _data;
  bool _loading = true;
  final List<ClickDot> _dots = [];
  String? _captchaId;
  String? _captchaKey;
  bool _disposed = false;

  ClickData? get data => _data;
  bool get loading => _loading;
  List<ClickDot> get dots => List.unmodifiable(_dots);
  bool get hasEnoughDots => _dots.isNotEmpty;

  /// 更新成功/关闭回调（供 [ClickCaptchaScope] 在 didUpdateWidget 时调用）
  void updateCallbacks({VoidCallback? onSuccess, VoidCallback? onClose}) {
    if (onSuccess != null) _onSuccess = onSuccess;
    _onClose = onClose;
  }

  /// 加载（或重新加载）验证码数据
  Future<void> load() async {
    _loading = true;
    _data = null;
    _dots.clear();
    _safeNotify();

    final result = await getCaptcha();
    if (_disposed) return;

    _data = result;
    _captchaId = result?.captchaId;
    _captchaKey = result?.captchaKey;
    _loading = false;
    _safeNotify();
  }

  /// 记录一次点击，坐标为原始图片空间坐标
  void addDot(int x, int y) {
    if (_data?.image == null) return;
    final key = DateTime.now().millisecondsSinceEpoch;
    final index = _dots.length + 1;
    _dots.add(ClickDot(key: key, index: index, x: x, y: y));
    _safeNotify();
  }

  /// 提交验证：成功调用 onSuccess，失败自动重新加载
  Future<void> confirm() async {
    if (_dots.isEmpty || _data == null) return;
    final endModel = ClickCaptchaEndModel(
      captchaId: _captchaId,
      captchaKey: _captchaKey,
      captchaValue: ClickCaptchaEndModel.dotsToValue(_dots),
      dots: List.from(_dots),
    );
    final ok = await checkCaptcha(endModel);
    if (_disposed) return;
    if (ok) {
      _onSuccess();
    } else {
      load();
    }
  }

  /// 刷新验证码
  void refresh() => load();

  /// 触发关闭
  void close() => _onClose?.call();

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
