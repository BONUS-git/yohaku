import 'package:flutter/widgets.dart';

import '../domain/week_start.dart';
import '../usecase/week_start_setting.dart';
import 'palette.dart';

const double _wideBreakpoint = 900;

/// 設定（モック `settings.html`）。段 1 は「週の始まり」（FR-032）だけを出す。
/// 表示するカレンダー・画像・書き出しは、受け持つチケット（YOH-036・YOH-034・YOH-039）が足す。
/// 選ぶとすぐ保存する。保存の間の 2 回目の押下は受けず、失敗したら元の選びに戻して理由を出す。
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.weekStart});

  final WeekStartSetting weekStart;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  WeekStart _selected = WeekStart.sunday;
  bool _touched = false; // 選んだあとに、読み終えた古い値で上書きしない
  bool _saving = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    try {
      final v = await widget.weekStart.read();
      if (!mounted || _touched) return;
      setState(() => _selected = v);
    } catch (_) {
      // 読めなければ既定（日曜）のまま。ログに出さない（security.md）
    }
  }

  Future<void> _select(WeekStart v) async {
    if (_saving || v == _selected) return;
    final before = _selected;
    setState(() {
      _touched = true;
      _selected = v;
      _saving = true;
      _failed = false;
    });
    try {
      await widget.weekStart.save(v);
      if (!mounted) return;
      setState(() => _saving = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _selected = before;
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Semantics(
      identifier: 'settings-screen',
      container: true,
      child: ColoredBox(
        color: Palette.paper,
        child: DefaultTextStyle(
          style: const TextStyle(
            color: Palette.ink,
            fontSize: 16,
            height: 1.6,
            fontFamily: Palette.sans,
            fontFamilyFallback: ['Noto Sans JP', 'Yu Gothic', 'Meiryo', 'sans-serif'],
            decoration: TextDecoration.none,
          ),
          child: LayoutBuilder(builder: (context, c) {
            final wide = c.maxWidth >= _wideBreakpoint;
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 560 : 480),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, top, 16, 24),
                    child: _body(),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _body() {
    const serif = TextStyle(
      fontFamily: Palette.serif,
      fontFamilyFallback: ['Yu Mincho', 'Noto Serif JP', 'serif'],
      fontWeight: FontWeight.w600,
      height: 1.3,
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
        child: Semantics(
          header: true,
          container: true,
          child: const Text('設定', style: TextStyle(fontSize: 22, fontFamily: Palette.serif, fontFamilyFallback: ['Yu Mincho', 'Noto Serif JP', 'serif'], fontWeight: FontWeight.w600, height: 1.3)),
        ),
      ),
      Semantics(
        identifier: 'settings-week-start',
        container: true,
        child: Padding(
          padding: const EdgeInsets.only(top: 28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(header: true, child: Text('週の始まり', style: serif.copyWith(fontSize: 17))),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: Palette.ink),
                borderRadius: BorderRadius.circular(6),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Row(children: [
                  Expanded(child: _Option(identifier: 'week-start-sunday', text: '日曜', selected: _selected == WeekStart.sunday, onTap: () => _select(WeekStart.sunday))),
                  Container(width: 1, height: 44, color: Palette.ink),
                  Expanded(child: _Option(identifier: 'week-start-monday', text: '月曜', selected: _selected == WeekStart.monday, onTap: () => _select(WeekStart.monday))),
                ]),
              ),
            ),
            if (_failed)
              Semantics(
                identifier: 'settings-save-failed',
                container: true,
                child: const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('保存できませんでした。', style: TextStyle(fontSize: 13, color: Palette.muted, height: 1.6)),
                ),
              ),
          ]),
        ),
      ),
    ]);
  }
}

/// 日曜・月曜の 1 つ（モック `.seg`）。選んだ側は強調の地に白い字。押せる領域は 44px 以上。
class _Option extends StatelessWidget {
  const _Option({required this.identifier, required this.text, required this.selected, required this.onTap});

  final String identifier;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: identifier,
      label: text,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      container: true,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          alignment: Alignment.center,
          color: selected ? Palette.accent : null, // 選ばない側はモックのとおり地のまま
          child: Text(text, style: TextStyle(fontSize: 15, color: selected ? Palette.onAccent : Palette.ink)),
        ),
      ),
    );
  }
}
