/// 点击验证码配置
class ClickConfig {
  const ClickConfig({
    this.width = 300,
    this.height = 220,
    this.thumbWidth = 150,
    this.thumbHeight = 40,
    this.verticalPadding = 16,
    this.horizontalPadding = 12,
    this.showTheme = true,
    this.title = '请在下图依次点击',
    this.noVerifyCodeText = '暂无验证码',
    this.buttonText = '确认',
    this.iconSize = 22,
    this.dotSize = 24,
  });

  final double width;
  final double height;
  final double thumbWidth;
  final double thumbHeight;
  final double verticalPadding;
  final double horizontalPadding;
  final bool showTheme;
  final String title;
  final String buttonText;
  final String noVerifyCodeText;
  final double iconSize;
  final double dotSize;

  static ClickConfig get defaultConfig => const ClickConfig();
}
