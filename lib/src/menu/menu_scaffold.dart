import 'package:material_ui/material_ui.dart';

import '../app/app_update_controller.dart';
import '../theme/index.dart';
import 'app_update_banner.dart';

class MenuScaffold extends StatelessWidget {
  const MenuScaffold({
    super.key,
    this.leading,
    required this.title,
    required this.selectionBar,
    this.extraActions = const [],
    required this.themeController,
    this.updateController,
    required this.onUploadPuzzle,
    required this.onCreatePuzzle,
    required this.onShowHelp,
    required this.body,
  });

  final Widget? leading;

  final Widget title;

  final Widget selectionBar;

  final List<Widget> extraActions;

  final ThemeController themeController;

  final AppUpdateController? updateController;

  final VoidCallback onUploadPuzzle;

  final VoidCallback onCreatePuzzle;

  final VoidCallback onShowHelp;

  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: leading,
      title: title,
      actions: [
        selectionBar,
        ...extraActions,
        IconButton(
          onPressed: onUploadPuzzle,
          tooltip: 'Rätsel hochladen',
          icon: const Icon(Icons.upload),
        ),
        ColorSchemePickerButton(controller: themeController),
        IconButton(
          onPressed: onShowHelp,
          tooltip: 'Hilfe',
          icon: const Icon(Icons.help_outline),
        ),
      ],
    ),
    body: Column(
      children: [
        if (updateController case final updateController?)
          ListenableBuilder(
            listenable: updateController,
            builder: (context, _) => updateController.bannerVisible
                ? AppUpdateBanner(
                    onApplyUpdate: updateController.applyUpdate,
                    onDismiss: updateController.dismiss,
                  )
                : const SizedBox.shrink(),
          ),
        Expanded(child: body),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: onCreatePuzzle,
      icon: const Icon(Icons.add),
      label: const Text('Neues Rätsel'),
    ),
  );
}
