import 'package:flutter/widgets.dart';

import '../domain/entry.dart' show Entry, EntryKind;
import '../domain/local_date.dart';
import '../domain/manual_entry_form.dart';
import '../usecase/delete_entry.dart';
import '../usecase/edit_entry.dart';
import '../usecase/save_manual_entry.dart';
import 'palette.dart';

const double _wideBreakpoint = 900;

/// 手入力の画面を開く。保存したら `true`、閉じただけなら `false` を返す（YOH-084 の日の詳細の「追加」も呼ぶ）。
/// [date] を渡すとその日から、渡さないと今日から始める（FR-004・FR-031）。画面の移りは 0 秒 `[assumed]`。
Future<bool> openManualEntry(BuildContext context, SaveManualEntry save, {LocalDate? date}) async {
  final initial = initialEntryDate(today: save.today(), from: date);
  final saved = await Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: true,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, animation, secondary) => EntryScreen(save: save, initialDate: initial),
    ),
  );
  return saved ?? false;
}

/// 保存したエントリの編集の画面を開く（日の詳細・今日の一覧の行から）。
/// 保存・削除したら `true`、閉じただけなら `false` を返す。
Future<bool> openEntryEdit(BuildContext context, EditEntry edit, DeleteEntry delete, Entry entry) async {
  final changed = await Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: true,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, animation, secondary) => EntryScreen.edit(edit: edit, delete: delete, entry: entry),
    ),
  );
  return changed ?? false;
}

/// 手入力の画面（モック `entry.html`・FR-004・FR-031）。直す形（[EntryScreen.edit]）もある（FR-033）。
/// 保存は操作「手入力で保存する」「エントリを直す」だけを呼ぶ。保存の前に欄の確かめ（`manual_entry_form.dart`）を必ず通す。
class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key, required SaveManualEntry this.save, required LocalDate this.initialDate})
      : edit = null,
        delete = null,
        entry = null;

  /// 保存したエントリを直す形。今の値を入れて開く。削除は定期の回でないときだけ出す。
  const EntryScreen.edit({super.key, required EditEntry this.edit, required DeleteEntry this.delete, required Entry this.entry})
      : save = null,
        initialDate = null;

  final SaveManualEntry? save;
  final LocalDate? initialDate;
  final EditEntry? edit;
  final DeleteEntry? delete;
  final Entry? entry;

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  Entry? get _entry => widget.entry;

  late final TextEditingController _amount =
      TextEditingController(text: _entry?.amountYen.toString() ?? '')..addListener(_changed);
  late final TextEditingController _date =
      TextEditingController(text: (_entry?.date ?? widget.initialDate!).toString())..addListener(_changed);
  late final TextEditingController _payee = TextEditingController(text: _entry?.payee ?? '')..addListener(_changed);
  late final TextEditingController _memo = TextEditingController(text: _entry?.memo ?? '')..addListener(_changed);
  final _amountFocus = FocusNode();
  final _dateFocus = FocusNode();
  final _payeeFocus = FocusNode();
  final _memoFocus = FocusNode();

  late EntryKind _kind = _entry?.kind ?? EntryKind.expense;
  Map<ManualEntryFormField, String> _errors = const {};
  bool _saving = false;
  bool _failed = false;
  bool _confirmingDelete = false;
  bool _deleteFailed = false;

  void _changed() => setState(() {});

  @override
  void dispose() {
    for (final c in [_amount, _date, _payee, _memo]) {
      c.dispose();
    }
    for (final f in [_amountFocus, _dateFocus, _payeeFocus, _memoFocus]) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return; // 保存の途中の 2 回目は受けない
    final check = checkManualEntryForm(
      amount: _amount.text,
      date: _date.text,
      payee: _payee.text,
      memo: _memo.text,
    );
    if (!check.isValid) {
      setState(() {
        _errors = check.errors;
        _failed = false;
      });
      return;
    }
    setState(() {
      _saving = true;
      _errors = const {};
      _failed = false;
    });
    try {
      final entry = _entry;
      if (entry != null) {
        final result = await widget.edit!(
          entry.id,
          amount: _amount.text,
          date: check.date!,
          kind: _kind,
          payee: _payee.text,
          memo: _memo.text,
        );
        if (!mounted) return;
        switch (result) {
          case EntryEdited() || EntryEditNotFound():
            Navigator.of(context).pop(true); // 見つからないときも、戻って読み直す
          case EntryEditRejected(:final errors):
            setState(() {
              _errors = formErrorsOf(errors);
              _saving = false;
            });
        }
        return;
      }
      final result = await widget.save!(
        amount: _amount.text,
        date: check.date!,
        kind: _kind,
        payee: _payee.text,
        memo: _memo.text,
      );
      if (!mounted) return;
      switch (result) {
        case ManualEntrySaved():
          Navigator.of(context).pop(true);
        case ManualEntryRejected(:final errors):
          setState(() {
            _errors = formErrorsOf(errors);
            _saving = false;
          });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true; // ログに出さない（security.md）
      });
    }
  }

  void _close() => Navigator.of(context).pop(false);

  Future<void> _delete() async {
    final entry = _entry;
    if (entry == null || _saving) return;
    setState(() {
      _saving = true;
      _deleteFailed = false;
    });
    try {
      final result = await widget.delete!(entry);
      if (!mounted) return;
      switch (result) {
        case DeleteEntryResult.deleted:
          Navigator.of(context).pop(true);
        case DeleteEntryResult.refusedRecurring:
          setState(() {
            _saving = false;
            _confirmingDelete = false;
          });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _deleteFailed = true; // ログに出さない（security.md）
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final parsed = LocalDate.tryParse(_date.text);
    return Semantics(
      identifier: 'entry-screen',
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
                    padding: EdgeInsets.fromLTRB(16, top, 16, 48),
                    child: _body(parsed),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _body(LocalDate? parsed) {
    const caption = TextStyle(fontSize: 13, color: Palette.muted, height: 1.6);
    final editing = _entry != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Tap(
            identifier: 'entry-close',
            label: '閉じる',
            onTap: _close,
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Text('‹ 閉じる', style: TextStyle(fontSize: 15, color: Palette.muted)),
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              editing ? '記録を直す' : '手で入れる',
              style: const TextStyle(
                fontFamily: Palette.serif,
                fontFamilyFallback: ['Yu Mincho', 'Noto Serif JP', 'serif'],
                fontSize: 22,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          editing ? '直せるのは金額・種別・日付・利用先・メモです。' : '入れるのは金額だけで足ります。ほかは空のままで保存できます。',
          style: caption,
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          color: Palette.sheet,
          border: Border.all(color: Palette.rule),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Field(
              label: '金額',
              required: true,
              error: _errors[ManualEntryFormField.amount],
              errorId: 'amount-error',
              child: _Input(
                identifier: 'amount-input',
                label: '金額',
                controller: _amount,
                focusNode: _amountFocus,
                big: true,
                keyboardType: TextInputType.number,
              ),
            ),
            _Field(
              label: '種別',
              child: Row(children: [
                Expanded(
                  child: _Kind(
                    identifier: 'kind-expense',
                    text: '支出',
                    selected: _kind == EntryKind.expense,
                    onTap: () => setState(() => _kind = EntryKind.expense),
                  ),
                ),
                Expanded(
                  child: _Kind(
                    identifier: 'kind-income',
                    text: '収入',
                    selected: _kind == EntryKind.income,
                    onTap: () => setState(() => _kind = EntryKind.income),
                  ),
                ),
              ]),
            ),
            _Field(
              label: '日付',
              error: _errors[ManualEntryFormField.date],
              errorId: 'date-error',
              hint: '2026-12-15 の形で入れます。月表示の日付から開くと、その日付が入ります。',
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(
                  child: _Input(
                    identifier: 'date-input',
                    label: '日付',
                    controller: _date,
                    focusNode: _dateFocus,
                    keyboardType: TextInputType.datetime,
                  ),
                ),
                if (parsed != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text('（${weekdayLabel(parsed)}）'),
                  ),
              ]),
            ),
            _Field(
              label: '利用先・内容（任意）',
              error: _errors[ManualEntryFormField.payee],
              errorId: 'payee-error',
              child: _Input(
                identifier: 'payee-input',
                label: '利用先・内容',
                controller: _payee,
                focusNode: _payeeFocus,
                placeholder: '例: 駐輪場',
              ),
            ),
            _Field(
              label: 'メモ（任意）',
              error: _errors[ManualEntryFormField.memo],
              errorId: 'memo-error',
              child: _Input(
                identifier: 'memo-input',
                label: 'メモ',
                controller: _memo,
                focusNode: _memoFocus,
                multiline: true,
                keyboardType: TextInputType.multiline,
              ),
            ),
            if (_failed)
              Semantics(
                identifier: 'entry-save-failed',
                container: true,
                child: const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text('！ 保存できませんでした。', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ),
            _Tap(
              identifier: 'save-entry',
              label: '保存',
              onTap: _save,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Palette.accent, borderRadius: BorderRadius.circular(6)),
                child: const Text('保存', style: TextStyle(color: Palette.onAccent, fontWeight: FontWeight.w600)),
              ),
            ),
            if (editing && _entry!.recurringId == null) _deleteSection(),
          ]),
        ),
      ),
    ]);
  }

  /// 削除。その場で確かめてから消す（ダイアログは使わない）。保存した定期の回には出さない。
  Widget _deleteSection() {
    const small = TextStyle(fontSize: 13, color: Palette.muted, height: 1.6);
    Widget button(String id, String text, VoidCallback onTap, {bool strong = false}) => Expanded(
          child: _Tap(
            identifier: id,
            label: text,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: strong ? Palette.ink : null,
                border: Border.all(color: Palette.ink),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(text, style: TextStyle(color: strong ? Palette.onAccent : Palette.ink, fontSize: 14)),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (_deleteFailed)
          Semantics(
            identifier: 'entry-delete-failed',
            container: true,
            child: const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('！ 消せませんでした。', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),
        if (!_confirmingDelete)
          Row(children: [
            button('delete-entry', 'この記録を消す', () => setState(() => _confirmingDelete = true)),
          ])
        else ...[
          const Padding(padding: EdgeInsets.only(bottom: 8), child: Text('この記録を消します。元には戻せません。', style: small)),
          Row(children: [
            button('delete-entry-confirm', '消す', _delete, strong: true),
            const SizedBox(width: 8),
            button('delete-entry-cancel', 'やめる', () => setState(() => _confirmingDelete = false)),
          ]),
        ],
      ]),
    );
  }
}

/// 押せる部品。押せる領域は 44px 以上。
class _Tap extends StatelessWidget {
  const _Tap({required this.identifier, required this.label, required this.onTap, required this.child});

  final String identifier;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: identifier,
      label: label,
      button: true,
      container: true,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44), child: child),
      ),
    );
  }
}

class _Kind extends StatelessWidget {
  const _Kind({required this.identifier, required this.text, required this.selected, required this.onTap});

  final String identifier;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: identifier,
      label: text,
      button: true,
      selected: selected,
      container: true,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Palette.accent : null,
            border: Border.all(color: Palette.ink),
          ),
          child: Text(text, style: TextStyle(color: selected ? Palette.onAccent : Palette.ink)),
        ),
      ),
    );
  }
}

/// ラベル・欄・案内・理由の組。理由は保存を押したときに欄の下に出す。
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child, this.required = false, this.error, this.errorId, this.hint});

  final String label;
  final bool required;
  final Widget child;
  final String? error;
  final String? errorId;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 13, color: Palette.muted, height: 1.6);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: label),
              if (required) const TextSpan(text: ' 必須', style: TextStyle(color: Palette.ink, fontWeight: FontWeight.w600)),
            ]),
            style: small,
          ),
        ),
        child,
        if (hint != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(hint!, style: small)),
        if (error != null)
          Semantics(
            identifier: errorId,
            container: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('！ $error', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.6)),
            ),
          ),
      ]),
    );
  }
}

/// 入力欄。`EditableText` で描く（地は soft・下の線は文字の色・高さ 44px 以上）。
class _Input extends StatelessWidget {
  const _Input({
    required this.identifier,
    required this.label,
    required this.controller,
    required this.focusNode,
    this.big = false,
    this.multiline = false,
    this.placeholder,
    this.keyboardType,
  });

  final String identifier;
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool big;
  final bool multiline;
  final String? placeholder;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: Palette.ink,
      fontSize: big ? 28 : 16,
      fontWeight: big ? FontWeight.w600 : FontWeight.w400,
      height: 1.4,
      fontFamily: Palette.sans,
      fontFamilyFallback: const ['Noto Sans JP', 'Yu Gothic', 'Meiryo', 'sans-serif'],
      decoration: TextDecoration.none,
    );
    return Semantics(
      identifier: identifier,
      label: label,
      container: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: focusNode.requestFocus,
        child: Container(
          constraints: BoxConstraints(minHeight: multiline ? 72 : 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: const BoxDecoration(
            color: Palette.soft,
            border: Border(bottom: BorderSide(color: Palette.ink)),
          ),
          child: Stack(children: [
            if (placeholder != null && controller.text.isEmpty)
              IgnorePointer(child: Text(placeholder!, style: style.copyWith(color: Palette.muted))),
            EditableText(
              controller: controller,
              focusNode: focusNode,
              style: style,
              cursorColor: Palette.ink,
              backgroundCursorColor: const Color(0xFFBDBDBD),
              keyboardType: keyboardType,
              minLines: multiline ? 3 : null,
              maxLines: multiline ? null : 1,
            ),
          ]),
        ),
      ),
    );
  }
}
