import 'package:material_ui/material_ui.dart';

class CppSyntaxTextController extends TextEditingController {
  CppSyntaxTextController({super.text});

  static final _tokens = RegExp(
    r'''//[^\n]*|/\*[\s\S]*?\*/|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\b(?:void|bool|char|short|int|long|float|double|auto|const|static|unsigned|signed|return|if|else|for|while|do|switch|case|break|continue|class|struct|enum|public|private|protected|true|false|nullptr|new|delete|include|define|using|namespace|template|typename|try|catch|throw|virtual|override|constexpr|volatile|sizeof|this)\b|\b\d+(?:\.\d+)?\b''',
  );
  static final _keywords = RegExp(
    r'\b(?:void|bool|char|short|int|long|float|double|auto|const|static|unsigned|signed|return|if|else|for|while|do|switch|case|break|continue|class|struct|enum|public|private|protected|true|false|nullptr|new|delete|include|define|using|namespace|template|typename|try|catch|throw|virtual|override|constexpr|volatile|sizeof|this)\b',
  );
  static final _number = RegExp(r'^\d+(?:\.\d+)?$');

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final baseStyle = style ?? const TextStyle(fontFamily: 'monospace');
    final children = <TextSpan>[];
    var cursor = 0;
    for (final match in _tokens.allMatches(text)) {
      if (match.start > cursor) {
        children.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final token = match.group(0)!;
      final color = token.startsWith('//') || token.startsWith('/*')
          ? Colors.green.shade600
          : token.startsWith('"') || token.startsWith("'")
          ? Colors.orange.shade700
          : _keywords.hasMatch(token)
          ? Colors.blue.shade700
          : _number.hasMatch(token)
          ? Colors.purple.shade600
          : null;
      children.add(
        TextSpan(
          text: token,
          style: color == null ? null : TextStyle(color: color),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      children.add(TextSpan(text: text.substring(cursor)));
    }
    return TextSpan(style: baseStyle, children: children);
  }
}
