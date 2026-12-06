import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/core/design_system/app_colors.dart';
import 'package:gatewise/core/design_system/app_theme.dart';

void main() {
  test('theme enables Material 3 and uses GateWise palette and font', () {
    final theme = AppTheme.light;

    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, AppColors.teal);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(theme.textTheme.bodyMedium?.color, AppColors.text);
  });
}
