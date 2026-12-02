import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/design/tokens.g.dart';

/// 시안(12-02): "사용자가 많이 본 피드"를 색별로 모아 두는 기기 안 기록.
///
/// 무엇을 모으나
/// - **머문 시간**: 피드·팔레트 피드의 한 장이 화면에 절반 넘게 보인 시간(초). 한 번 볼 때
///   [maxViewSeconds]까지만 센다(화면을 켜 둔 채 자리를 비운 것을 많이 본 것으로 치지 않게).
///   [minViewSeconds]보다 짧게 스쳐 간 것은 세지 않는다.
/// - **열어 봄**: 사진을 눌러 자세히 보거나 그 스케치북으로 간 것. 한 번에 [openSeconds]초로 친다.
///
/// 어떻게 쓰나: 날짜별 색 → 초로 쌓고, 오래된 기록은 반감기 [halfLifeDays]일로 가볍게 해
/// [weights]로 돌려준다. [keepDays]일이 지난 기록은 버린다.
///
/// 지키는 것
/// - 서버로 보내지 않는다. 사진·사인·사람 ID는 저장하지 않고 **색과 초만** 남긴다.
/// - 다른 사람에게 보이는 숫자·순위가 아니다(P18). 내 오늘의 색 고르기를 돕는 데만 쓴다.
class ColorTaste extends ChangeNotifier {
  static ColorTaste instance = ColorTaste();

  static const double maxViewSeconds = 20;
  static const double minViewSeconds = 0.6;
  static const double openSeconds = 6;
  static const double halfLifeDays = 3;
  static const int keepDays = 14;

  final DateTime Function() _now;
  ColorTaste({DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// 'yyyy-MM-dd' → 색 → 초.
  final Map<String, Map<EselPaint, double>> _days = {};

  /// 지금 화면에 보이는 장들(보이기 시작한 시각).
  final Map<Object, ({EselPaint color, DateTime since})> _active = {};

  TasteVault? _vault;

  /// 저장된 기록을 읽고, 이후 바뀔 때마다 저장한다. 읽기·쓰기 실패는 조용히 넘긴다
  /// (기록이 없어도 앱은 그대로 쓸 수 있어야 한다).
  Future<void> attach(TasteVault vault) async {
    _vault = vault;
    try {
      final raw = await vault.read();
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      for (final MapEntry(key: day, value: colors) in json.entries) {
        final map = _days.putIfAbsent(day, () => {});
        for (final MapEntry(key: name, value: seconds)
            in (colors as Map<String, dynamic>).entries) {
          final paint = EselPaint.values.asNameMap()[name];
          if (paint == null) continue;
          map[paint] = (map[paint] ?? 0) + (seconds as num).toDouble();
        }
      }
      _prune();
      notifyListeners();
    } catch (_) {
      // 깨졌거나 읽을 수 없는 기록은 버리고 새로 쌓는다.
    }
  }

  void startView(Object token, EselPaint color) {
    _active[token] ??= (color: color, since: _now());
  }

  void endView(Object token) {
    final view = _active.remove(token);
    if (view == null) return;
    final seconds = _seconds(view.since);
    if (seconds < minViewSeconds) return;
    _add(view.color, math.min(seconds, maxViewSeconds));
  }

  void recordOpen(EselPaint color) => _add(color, openSeconds);

  /// 색별 무게(초). 오래된 날은 반감기로 줄이고, 지금 보고 있는 장도 넣는다.
  Map<EselPaint, double> weights() {
    final today = _dayOf(_now());
    final result = <EselPaint, double>{};
    for (final MapEntry(key: day, value: colors) in _days.entries) {
      final age = today.difference(DateTime.parse(day)).inDays;
      final factor = math.pow(0.5, age / halfLifeDays).toDouble();
      for (final MapEntry(key: paint, value: seconds) in colors.entries) {
        result[paint] = (result[paint] ?? 0) + seconds * factor;
      }
    }
    for (final view in _active.values) {
      final seconds = _seconds(view.since);
      if (seconds < minViewSeconds) continue;
      result[view.color] =
          (result[view.color] ?? 0) + math.min(seconds, maxViewSeconds);
    }
    return result;
  }

  double _seconds(DateTime since) =>
      _now().difference(since).inMilliseconds / 1000;

  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  static String _key(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.year}-${two(t.month)}-${two(t.day)}';
  }

  void _add(EselPaint color, double seconds) {
    final map = _days.putIfAbsent(_key(_now()), () => {});
    map[color] = (map[color] ?? 0) + seconds;
    _prune();
    notifyListeners();
    _save();
  }

  void _prune() {
    final today = _dayOf(_now());
    _days.removeWhere(
      (day, _) => today.difference(DateTime.parse(day)).inDays >= keepDays,
    );
  }

  void _save() {
    final vault = _vault;
    if (vault == null) return;
    final json = {
      for (final MapEntry(key: day, value: colors) in _days.entries)
        day: {
          for (final MapEntry(key: paint, value: seconds) in colors.entries)
            paint.name: double.parse(seconds.toStringAsFixed(1)),
        },
    };
    vault.write(jsonEncode(json)).catchError((_) {});
  }

  @visibleForTesting
  void reset() {
    _days.clear();
    _active.clear();
    _vault = null;
  }
}

/// 색 기록을 두는 곳. 기기에서는 보안 저장소, 웹·테스트는 메모리.
abstract class TasteVault {
  Future<String?> read();
  Future<void> write(String value);
}

class SecureTasteVault implements TasteVault {
  static const _key = 'esel_color_taste';
  final FlutterSecureStorage _storage;
  const SecureTasteVault([this._storage = const FlutterSecureStorage()]);

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);
}

class InMemoryTasteVault implements TasteVault {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async => this.value = value;
}
