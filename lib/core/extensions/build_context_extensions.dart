import 'package:material_ui/material_ui.dart';

extension BuildContextX on BuildContext {
  ThemeData get appTheme => Theme.of(this);

  ColorScheme get appColorScheme => appTheme.colorScheme;

  TextTheme get appTextTheme => appTheme.textTheme;
}
