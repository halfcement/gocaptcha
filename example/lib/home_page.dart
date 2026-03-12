import 'package:flutter/material.dart';

import 'click_page.dart';
import 'click_scope_page.dart';
import 'slide_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.clickCaptchaDataUrl,
    required this.clickCaptchaVerifyUrl,
  });

  final String clickCaptchaDataUrl;
  final String clickCaptchaVerifyUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SlidePage()),
                );
              },
              child: const Text('Slide Page'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ClickPage(
                      captchaDataUrl: clickCaptchaDataUrl,
                      captchaVerifyUrl: clickCaptchaVerifyUrl,
                    ),
                  ),
                );
              },
              child: const Text('Click Page (all-in-one)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ClickScopePage(
                      captchaDataUrl: clickCaptchaDataUrl,
                      captchaVerifyUrl: clickCaptchaVerifyUrl,
                    ),
                  ),
                );
              },
              child: const Text('Click Page (Scope API)'),
            ),
          ],
        ),
      ),
    );
  }
}
