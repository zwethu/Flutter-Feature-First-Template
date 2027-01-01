import 'package:flutter/material.dart';

import 'update_checker.dart';
import 'update_screen.dart';
import 'update_status.dart';

/// Checks the version once and covers the app when there is an update.
class UpdateGate extends StatefulWidget {
  const UpdateGate({required this.checker, required this.child, super.key});

  final UpdateChecker checker;
  final Widget child;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  UpdateStatus _status = UpdateStatus.none;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final status = await widget.checker.check();
    if (mounted) setState(() => _status = status);
  }

  @override
  Widget build(BuildContext context) {
    final covered = _status != UpdateStatus.none;

    return Stack(
      children: [
        ExcludeFocus(
          excluding: covered,
          child: ExcludeSemantics(excluding: covered, child: widget.child),
        ),
        if (covered)
          UpdateScreen(
            onUpdate: widget.checker.openStore,
            onLater: _status == UpdateStatus.required
                ? null
                : () => setState(() => _status = UpdateStatus.none),
          ),
      ],
    );
  }
}
