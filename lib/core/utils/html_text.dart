/// Энгийн HTML-ийг уншигдахуйц текст болгон хувиргана.
/// Аппын дотоод хуудсанд (`contents.body`) зориулсан хөнгөн хувиргагч:
/// - `<h1>`–`<h5>` → гарчиг мөр
/// - `<p>`, `<br>`, `<li>` → шинэ мөр
/// - бусад таг арилгана, HTML entity-г тайлна.
library;

/// HTML текстийг блок болгон задалсан үр дүн: гарчиг эсвэл энгийн текст.
class HtmlBlock {
  final String text;
  final bool heading;
  const HtmlBlock(this.text, {this.heading = false});
}

String _decodeEntities(String s) => s
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&')
    .replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
      final code = int.tryParse(m.group(1) ?? '');
      return code == null ? m.group(0)! : String.fromCharCode(code);
    });

/// HTML-ийг блок жагсаалт болгоно. Хоосон мөрүүдийг алгасна.
List<HtmlBlock> htmlToBlocks(String html) {
  if (html.trim().isEmpty) return const [];

  var s = html.replaceAll(
    RegExp(r'<SCRIPT[\s\S]*?</SCRIPT>', caseSensitive: false),
    ' ',
  );
  s = s.replaceAll(
    RegExp(r'<STYLE[\s\S]*?</STYLE>', caseSensitive: false),
    ' ',
  );

  final blocks = <HtmlBlock>[];

  void push(String raw, {bool heading = false}) {
    var t = _decodeEntities(raw.replaceAll(RegExp(r'<[^>]*>'), ''));
    t = t.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    if (t.isEmpty) return;
    blocks.add(HtmlBlock(t, heading: heading));
  }

  // Гарчиг, параграф, жагсаалтын зүйлсийг нэг нэгээр нь салгана.
  final pattern = RegExp(
    r'<(h[1-5]|p|li|div|tr)[^>]*>(.*?)</\1>|<br\s*/?>',
    caseSensitive: false,
    dotAll: true,
  );
  var last = 0;
  for (final m in pattern.allMatches(s)) {
    if (m.start > last) push(s.substring(last, m.start));
    final tag = m.group(1)?.toLowerCase();
    if (tag != null) {
      push(m.group(2) ?? '', heading: tag.startsWith('h'));
    }
    last = m.end;
  }
  if (last < s.length) push(s.substring(last));

  return blocks;
}
