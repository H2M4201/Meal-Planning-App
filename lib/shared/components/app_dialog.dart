import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The dark card all dialogs are drawn on; scrolls when space runs out.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.child,
    this.borderColor,
    this.borderRadius = 16,
    this.padding = 16,
  });

  final Widget child;
  final Color? borderColor;
  final double borderRadius;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: borderColor == null ? BorderSide.none : BorderSide(color: borderColor!),
      ),
      child: SingleChildScrollView(padding: EdgeInsets.all(padding), child: child),
    );
  }
}

/// A field that looks like a search box and opens a search dialog when tapped.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return TextField(
      readOnly: true,
      canRequestFocus: false,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: color),
        prefixIcon: Icon(Icons.search, color: color),
        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(50))),
      ),
    );
  }
}
