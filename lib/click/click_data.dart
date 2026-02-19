/// 点击验证码数据模型
class ClickData {
  ClickData({
    this.image,
    this.thumb,
    this.captchaId,
    this.captchaKey,
  });

  final String? image;
  final String? thumb;
  /// 验证码唯一标识，提交校验时需带上
  final String? captchaId;
  /// 验证码 key，提交校验时需带上
  final String? captchaKey;
}

/// 用户点击的坐标点
class ClickDot {
  ClickDot({
    required this.key,
    required this.index,
    required this.x,
    required this.y,
  });

  final int key;
  final int index;
  final int x;
  final int y;
}
