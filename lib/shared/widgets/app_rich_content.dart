import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../core/theme/app_colors.dart';

/// Renderer konten HTML dari CMS untuk `guide` dan `common_mistakes`.
///
/// Konten diperlakukan sebagai teks kaya, bukan halaman web:
/// - blok `<script>` dan `<style>` dibuang sebelum parsing,
/// - gambar, iframe, video/audio, dan media lain dilarang,
/// - tautan tidak dapat diaktifkan,
/// - tag tak dikenal diabaikan oleh flutter_html (fail-safe).
class AppRichContent extends StatelessWidget {
  const AppRichContent({
    required this.html,
    this.baseTextStyle,
    this.bulletColor = AppColors.primary,
    super.key,
  });

  final String html;
  final TextStyle? baseTextStyle;
  final Color bulletColor;

  static final RegExp _scriptBlock = RegExp(
    r'<script\b[^>]*>[\s\S]*?</script>',
    caseSensitive: false,
  );
  static final RegExp _styleBlock = RegExp(
    r'<style\b[^>]*>[\s\S]*?</style>',
    caseSensitive: false,
  );

  static const Set<String> _blockedTags = <String>{
    'script',
    'style',
    'iframe',
    'img',
    'video',
    'audio',
    'source',
    'track',
    'object',
    'embed',
    'svg',
    'math',
    'link',
    'meta',
  };

  String get _sanitizedHtml {
    return html.replaceAll(_scriptBlock, '').replaceAll(_styleBlock, '');
  }

  @override
  Widget build(BuildContext context) {
    final sanitized = _sanitizedHtml;
    if (sanitized.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final textTheme = Theme.of(context).textTheme;
    final bodyStyle = (baseTextStyle ?? textTheme.bodyMedium)?.copyWith(
      color: AppColors.textPrimary,
      height: 1.5,
    );
    final headingStyle = textTheme.titleMedium?.copyWith(
      color: AppColors.textPrimary,
    );
    final subheadingStyle = textTheme.titleSmall?.copyWith(
      color: AppColors.textPrimary,
    );

    final styles = <String, Style>{
      'html': Style.fromTextStyle(bodyStyle ?? const TextStyle()),
      'body': Style.fromTextStyle(bodyStyle ?? const TextStyle()),
      'p': Style(
        margin: Margins.only(bottom: 10),
      ),
      'strong': Style(fontWeight: FontWeight.w600),
      'b': Style(fontWeight: FontWeight.w600),
      'em': Style(fontStyle: FontStyle.italic),
      'i': Style(fontStyle: FontStyle.italic),
      'u': Style(textDecoration: TextDecoration.underline),
      's': Style(textDecoration: TextDecoration.lineThrough),
      'strike': Style(textDecoration: TextDecoration.lineThrough),
      'li': Style(
        margin: Margins.only(bottom: 6),
        marker: Marker(style: Style(color: bulletColor)),
      ),
      'ul': Style(
        margin: Margins.zero,
        padding: HtmlPaddings.only(left: 8),
        marker: Marker(style: Style(color: bulletColor)),
      ),
      'ol': Style(
        margin: Margins.zero,
        padding: HtmlPaddings.only(left: 8),
        marker: Marker(style: Style(color: bulletColor)),
      ),
      'a': Style(
        color: AppColors.textPrimary,
        textDecoration: TextDecoration.none,
      ),
      'h1': headingStyle == null
          ? Style()
          : Style.fromTextStyle(
              headingStyle,
            ).copyWith(margin: Margins.only(bottom: 8)),
      'h2': headingStyle == null
          ? Style()
          : Style.fromTextStyle(
              headingStyle,
            ).copyWith(margin: Margins.only(bottom: 8)),
      'h3': subheadingStyle == null
          ? Style()
          : Style.fromTextStyle(
              subheadingStyle,
            ).copyWith(margin: Margins.only(bottom: 8)),
      'blockquote': Style(
        margin: Margins.symmetric(vertical: 8),
        padding: HtmlPaddings.only(left: 12),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      'code': Style(
        backgroundColor: AppColors.surfaceAlt,
        fontFamily: 'monospace',
      ),
      'pre': Style(
        backgroundColor: AppColors.surfaceAlt,
        fontFamily: 'monospace',
        padding: HtmlPaddings.all(8),
      ),
      'hr': Style(
        margin: Margins.symmetric(vertical: 12),
        border: const Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
    };

    return Html(
      data: sanitized,
      doNotRenderTheseTags: _blockedTags,
      onLinkTap: (url, attributes, element) {
        // Tautan dari CMS sengaja tidak aktif pada Sprint 4.
      },
      style: styles,
    );
  }
}
