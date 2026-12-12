import 'package:material_ui/material_ui.dart';

/// The original user-supplied SolidRecord mark, shared by the app and splash.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/branding/solidrecord.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    semanticLabel: 'SolidRecord logo',
  );
}
