import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class KeyboardService {
  final FocusNode focusNode = FocusNode();
  final Map<LogicalKeySet, VoidCallback> _shortcuts = {};
  final bool _isMacOS = Platform.isMacOS;

  void log(String message) {
    final timestamp = DateTime.now().toString().substring(11, 23);
    final platform = _isMacOS ? 'macOS' : 'Windows';

    debugPrint('[$timestamp] [$platform] $message');
  }

  void registerShortcut(
    LogicalKeyboardKey key,
    LogicalKeyboardKey? modifier,
    VoidCallback callback,
  ) {
    final mod =
        modifier ??
        (_isMacOS ? LogicalKeyboardKey.meta : LogicalKeyboardKey.control);
    final keys = modifier == null
        ? LogicalKeySet(key)
        : LogicalKeySet(mod, key);
    final shortcut = _formatKeySet(keys);

    _shortcuts[keys] = () {
      log('Atalho ATIVADO: $shortcut');
      callback();
    };

    log('Atalho REGISTRADO: $shortcut');
  }

  void unregisterShortcut(
    LogicalKeyboardKey key, [
    LogicalKeyboardKey? modifier,
  ]) {
    final mod =
        modifier ??
        (_isMacOS ? LogicalKeyboardKey.meta : LogicalKeyboardKey.control);
    final keys = modifier == null
        ? LogicalKeySet(key)
        : LogicalKeySet(mod, key);
    final shortcut = _formatKeySet(keys);
    _shortcuts.remove(keys);
    log('Atalho REMOVIDO: $shortcut');
  }

  void handleTabNavigation(BuildContext context, KeyEvent event) {
    if (event is! KeyDownEvent) return;

    final isTab = event.logicalKey == LogicalKeyboardKey.tab;
    final shift = HardwareKeyboard.instance.isShiftPressed;

    if (isTab) {
      final direction = shift ? 'REVERSE (Shift+Tab)' : 'FORWARD (Tab)';
      log('Navegação: $direction');
    }

    if (isTab) {
      final direction = shift ? TraversalDirection.up : TraversalDirection.down;
      final moved = FocusScope.of(context).focusInDirection(direction);
      log(moved ? 'Foco movido com sucesso' : 'Foco não pôde ser movido');
    }
  }

  Widget wrapWithShortcuts({required Widget child}) {
    return _KeyboardWrapper(keyboardService: this, child: child);
  }

  void dispose() {
    log('KeyboardService DISPOSED');
    focusNode.dispose();
  }

  void requestFocus() {
    focusNode.requestFocus();
    log('Foco solicitado manualmente');
  }
}

class _KeyboardWrapper extends StatelessWidget {
  final KeyboardService keyboardService;
  final Widget child;
  const _KeyboardWrapper({required this.keyboardService, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: keyboardService._shortcuts.map(
        (k, v) => MapEntry(k, _CallbackIntent(v)),
      ),
      child: Actions(
        actions: {
          _CallbackIntent: CallbackAction<_CallbackIntent>(
            onInvoke: (i) => i.callback(),
          ),
        },
        child: Focus(
          autofocus: true,
          child: KeyboardListener(
            focusNode: keyboardService.focusNode,
            autofocus: true,
            onKeyEvent: (event) {
              if (event is KeyDownEvent) {
                final modifiers = <String>[];
                if (HardwareKeyboard.instance.isShiftPressed) {
                  modifiers.add('Shift');
                }
                if (HardwareKeyboard.instance.isControlPressed) {
                  modifiers.add('Ctrl');
                }
                if (HardwareKeyboard.instance.isAltPressed) {
                  modifiers.add('Alt');
                }
                if (HardwareKeyboard.instance.isMetaPressed) {
                  modifiers.add('Cmd');
                }

                final modStr = modifiers.isEmpty
                    ? ''
                    : '${modifiers.join('+')}+';
                final keyLabel = event.logicalKey.debugName ?? 'Unknown';
                keyboardService.log('Tecla: $modStr$keyLabel');
              }

              keyboardService.handleTabNavigation(context, event);
            },
            child: child,
          ),
        ),
      ),
    );
  }
}

class _CallbackIntent extends Intent {
  final VoidCallback callback;
  const _CallbackIntent(this.callback);
}

extension on KeyboardService {
  String _formatKeySet(LogicalKeySet keys) {
    final parts = keys.keys.map((k) {
      final name = k.debugName ?? '';
      if (name.contains('control')) return _isMacOS ? 'Cmd' : 'Ctrl';
      if (name.contains('meta')) return 'Cmd';
      if (name.contains('alt')) return _isMacOS ? 'Option' : 'Alt';
      if (name.contains('shift')) return 'Shift';
      return name.replaceFirst('key', '').replaceFirst('digit', '');
    });
    return parts.join('+');
  }
}
