import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maker_hub/features/code_library/presentation/code_library_screen.dart';
import 'package:maker_hub/features/projects/domain/models/board_type.dart';
import 'package:maker_hub/features/projects/domain/models/code_snippet.dart';
import 'package:maker_hub/features/projects/providers/project_providers.dart';

void main() {
  testWidgets('Code Library lists and opens saved sketches', (tester) async {
    const snippet = CodeSnippet(
      id: 'template-code',
      title: 'RC Car — rc_car_template.ino',
      language: 'Arduino C++',
      content: '// Pinout: ESP32 DevKit\nvoid setup() {}\n',
      board: BoardType.esp32,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          codeSnippetsProvider.overrideWith(
            (ref) => Future.value(const [snippet]),
          ),
          codeLibraryProjectsProvider.overrideWith((ref) => Future.value([])),
        ],
        child: const MaterialApp(home: CodeLibraryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(snippet.title), findsOneWidget);
    await tester.tap(find.text(snippet.title));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('sketch-source-editor')),
      240,
      scrollable: find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Scrollable),
      ).first,
    );
    final sourceEditor = tester.widget<TextField>(
      find.byKey(const Key('sketch-source-editor')),
    );
    expect(sourceEditor.controller!.text, contains('Pinout:'));
    expect(find.byKey(const Key('sketch-wiring-notes')), findsOneWidget);
  });
}
