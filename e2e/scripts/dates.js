// 日のマスの目印（day-YYYY-MM-DD）を作る。Maestro の runScript で読み、output.today・output.dayId を使う。
// 端末の今日の日付で作る（日付を変える命令は Maestro にない。TC-123 は手で確かめる）。
var d = new Date();
function p(n) { return (n < 10 ? '0' : '') + n; }
output.today = d.getFullYear() + '-' + p(d.getMonth() + 1) + '-' + p(d.getDate());
output.dayId = 'day-' + output.today;
// 定期項目の「毎月の日」は明日の日にする。今日の回は実績（FR-005・ADR 0003 の G-012）なので、
// 予定として出る回は明日以後にしか出ない。
var t = new Date(d.getFullYear(), d.getMonth(), d.getDate() + 1);
output.tomorrowDayId = 'day-' + t.getFullYear() + '-' + p(t.getMonth() + 1) + '-' + p(t.getDate());
output.dayOfMonth = String(t.getDate());
// 明日が翌月なら、月表示を 1 か月先へ進める必要がある
output.tomorrowNextMonth = String(t.getMonth() !== d.getMonth());
