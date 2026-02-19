import 'dart:convert';

import 'click_data.dart';

/// 用于提交验证的模型，包含验证码 id、key 及用户点击坐标序列
class ClickCaptchaEndModel {
  ClickCaptchaEndModel({
    this.captchaId,
    this.captchaKey,
    this.captchaValue,
    List<ClickDot>? dots,
  }) : _dots = dots;

  final String? captchaId;
  final String? captchaKey;
  final String? captchaValue;
  final List<ClickDot>? _dots;

  List<ClickDot>? get dots => _dots;

  /// 将点击序列转为常见服务端格式，如 "x1,y1;x2,y2"
  static String dotsToValue(List<ClickDot> dots) {
    return dots.map((d) => '${d.x},${d.y}').join(';');
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['captchaId'] = captchaId;
    map['captchaKey'] = captchaKey;
    map['captchaValue'] = captchaValue;
    if (_dots != null) {
      map['dots'] = _dots!.map((d) => {'x': d.x, 'y': d.y, 'index': d.index}).toList();
    }
    return map;
  }

  static ClickCaptchaEndModel fromJson(dynamic json) {
    List<ClickDot>? dots;
    if (json['dots'] != null) {
      final list = json['dots'] as List;
      int idx = 0;
      dots = list.map((e) {
        idx++;
        return ClickDot(
          key: e['key'] ?? idx,
          index: e['index'] ?? idx,
          x: (e['x'] as num).toInt(),
          y: (e['y'] as num).toInt(),
        );
      }).toList();
    }
    return ClickCaptchaEndModel(
      captchaId: json['captchaId'],
      captchaKey: json['captchaKey'],
      captchaValue: json['captchaValue'],
      dots: dots,
    );
  }
}

String clickCaptchaEndModelToJson(ClickCaptchaEndModel data) =>
    json.encode(data.toJson());

ClickCaptchaEndModel clickCaptchaEndModelFromJson(String str) =>
    ClickCaptchaEndModel.fromJson(json.decode(str));
