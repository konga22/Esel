import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'app/app.dart';
import 'app/bootstrap/app_bootstrap.dart';
import 'features/today/domain/taste/color_taste.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppBootstrap.setup();
  // 시안(12-02): 많이 본 피드의 색 기록을 기기 안에서 이어 쓴다(서버로 보내지 않음).
  await ColorTaste.instance.attach(
    kIsWeb ? InMemoryTasteVault() : const SecureTasteVault(),
  );
  runApp(const EselApp());
}
