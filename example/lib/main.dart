import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gocaptcha_example/home_page.dart';

/// Click 验证码数据接口（仅用于 click，slide 保持原样）
const String clickCaptchaDataUrl = 'http://localhost:3000/api/v1/captcha/click_data';

/// Click 验证码校验接口（仅用于 click，slide 保持原样）
const String clickCaptchaVerifyUrl = 'http://localhost:3000/api/v1/captcha/click_check';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      //默认系统语言
      locale: PlatformDispatcher.instance.locale,
      //支持的语言
      supportedLocales: const [
        Locale('en', 'US'), // 英文
        Locale('zh', 'CN'), // 中文
      ],
      // 添加 Flutter 内置的本地化代理
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomePage(
        clickCaptchaDataUrl: clickCaptchaDataUrl,
        clickCaptchaVerifyUrl: clickCaptchaVerifyUrl,
      ),
    );
  }
}
