/// Parses the text output of `flutter doctor -v`.
library;

enum DoctorStatus { ok, partial, missing, notAvailable }

enum DetailKind { info, hint, error }

class DoctorDetail {
  DoctorDetail(this.kind, this.text);
  final DetailKind kind;
  String text;
}

class DoctorSection {
  DoctorSection(this.status, this.title);
  final DoctorStatus status;
  final String title;
  final details = <DoctorDetail>[];

  int get errorCount => details.where((d) => d.kind == DetailKind.error).length;
  int get hintCount => details.where((d) => d.kind == DetailKind.hint).length;
}

class DoctorReport {
  DoctorReport(this.sections, this.summary);
  final List<DoctorSection> sections;

  /// Last line, e.g. "No issues found!" or "Doctor found issues in 2 categories."
  final String summary;

  int get issueCount => sections.where((s) => s.status != DoctorStatus.ok).length;
  bool get allGood => sections.isNotEmpty && issueCount == 0;
}

final _header = RegExp(r'^\[(.{1,2})\]\s+(.*)$');
final _timing = RegExp(r'\s*\[[\d.,]+\s*m?s\]\s*$');
final _detail = RegExp(r'^\s+([•✗!X×])\s+(.*)$');

DoctorStatus _status(String mark) {
  switch (mark.trim()) {
    case '✓':
    case '√':
      return DoctorStatus.ok;
    case '!':
      return DoctorStatus.partial;
    case '☠':
    case '✗':
    case 'X':
    case 'x':
    case '×':
      return DoctorStatus.missing;
    default:
      return DoctorStatus.notAvailable;
  }
}

DetailKind _kind(String mark) => switch (mark) {
  '!' => DetailKind.hint,
  '•' => DetailKind.info,
  _ => DetailKind.error,
};

DoctorReport parseDoctor(String output) {
  final sections = <DoctorSection>[];
  var summary = '';
  DoctorSection? current;
  for (final raw in output.split(RegExp(r'\r?\n'))) {
    final line = raw.trimRight();
    if (line.isEmpty) continue;
    final h = _header.firstMatch(line);
    if (h != null) {
      current = DoctorSection(_status(h.group(1)!), h.group(2)!.replaceAll(_timing, ''));
      sections.add(current);
      continue;
    }
    if (!line.startsWith(' ')) {
      // Unindented: the closing summary ("• No issues found!").
      if (line.contains('issue') || line.contains('No issues')) {
        summary = line.replaceFirst(RegExp(r'^[•!]\s*'), '');
      }
      current = null;
      continue;
    }
    if (current == null) continue;
    final d = _detail.firstMatch(line);
    if (d != null) {
      current.details.add(DoctorDetail(_kind(d.group(1)!), d.group(2)!));
    } else if (current.details.isNotEmpty) {
      current.details.last.text += '\n${line.trim()}';
    } else {
      current.details.add(DoctorDetail(DetailKind.info, line.trim()));
    }
  }
  return DoctorReport(sections, summary);
}
