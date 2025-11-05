import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:tab_view/services/keyboard_service.dart';

/// TabProvider
/// ----------------------------------------------------------------------------
/// Permite que qualquer widget da aplicação abra novas abas dinamicamente.
/// Exemplo de uso em uma página:
///
///   context.read<TabProvider>().openNewTab(
///     "Configurações",
///     Icons.settings,
///     isClosable: true,
///   );
///
///  Eescuta mudanças de qual pagina abrir pelo titulo. O provider fica responsavel por ouvir essas mudanças (exemplo no arquivo main)
///   onNewTab: (title, icon) {
///          switch (title) {
///            case "Dashboard":
///              return const DashboardPage();
///            case "Configurações":
///              return const SettingsPage();
///            case "Relatórios":
///              return const ReportsPage();
///            case "Usuários":
///              return const UsersPage();
///            default:
///              return const Center(child: Text("Default"));
///          }
///        },
///
///
class TabViewWidgetProvider extends ChangeNotifier {
  final Function(String, IconData, {bool isClosable}) openNewTab;
  TabViewWidgetProvider(this.openNewTab);
}

class _TabViewWidgetData {
  final String title;
  final IconData icon;
  final Widget page;
  final bool isClosable;

  _TabViewWidgetData({
    required this.title,
    required this.icon,
    required this.page,
    required this.isClosable,
  });
}

/// CustomTabView
/// ----------------------------------------------------------------------------
/// Componente base do sistema de abas.
/// - Exibe a barra superior com as abas abertas.
/// - Permite fechar ou abrir novas abas dinamicamente.

class TabViewWidget extends StatefulWidget {
  final Widget initialPage;
  final String initialPageTitle;
  final IconData initialPageIcon;
  final Widget Function(String title, IconData icon)? onNewTab;
  final Icon Function(String title)? tabIconBuilder;
  final Color? backgroundColor;
  final Color? tabColor;
  final Color? activeTabColor;
  final Color? hoverColor;
  final TextStyle? tabTextStyle;
  final int maxTotalTabs;
  final double tabHeight;

  const TabViewWidget({
    super.key,
    required this.initialPage,
    required this.initialPageTitle,
    required this.initialPageIcon,
    this.onNewTab,
    this.tabIconBuilder,
    this.backgroundColor,
    this.tabColor,
    this.activeTabColor,
    this.hoverColor,
    this.tabTextStyle,
    this.tabHeight = 45,
    required this.maxTotalTabs,
  });

  @override
  State<TabViewWidget> createState() => _TabViewWidgetState();
}

class _TabViewWidgetState extends State<TabViewWidget>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late PageController _pageController;
  final List<_TabViewWidgetData> _tabs = [];
  int _currentIndex = 0;
  final Set<int> _removingIndices = {};
  late KeyboardService _kb;

  @override
  void initState() {
    super.initState();

    _registerShortcuts();

    _tabs.add(
      _TabViewWidgetData(
        title: widget.initialPageTitle,
        icon: widget.initialPageIcon,
        page: widget.initialPage,
        isClosable: false,
      ),
    );

    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(_handleTabChange);
    _pageController = PageController();

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      final index = _tabController.index;
      if (_currentIndex != index) {
        setState(() => _currentIndex = index);
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _registerShortcuts() {
    _kb = KeyboardService();

    _kb.registerShortcut(
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.alt,
      _nextTab,
    );
    _kb.registerShortcut(
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.alt,
      _previousTab,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _kb.focusNode.requestFocus();
    });
  }

  void _nextTab() {
    if (_tabController.index < _tabs.length - 1) {
      final next = _tabController.index + 1;
      _tabController.animateTo(next);
      _kb.log("Mudando para aba ${_tabs[next].title}");
    }
  }

  void _previousTab() {
    if (_tabController.index > 0) {
      final prev = _tabController.index - 1;
      _tabController.animateTo(prev);
      _kb.log("Voltando para aba ${_tabs[prev].title}");
    }
  }

  /// Atualiza o índice atual quando há troca de abas
  void _handleTabChange() {
    if (_tabController.indexIsChanging ||
        _tabController.index != _tabController.previousIndex) {
      setState(() {});
    }
  }

  /// Recria o TabController quando o número de abas muda
  void _recreateTabController({int? initialIndex}) {
    _tabController.dispose();
    _tabController = TabController(
      initialIndex: initialIndex ?? 0,
      length: _tabs.length,
      vsync: this,
    );
    _tabController.addListener(_handleTabChange);
  }

  /// Cria e adiciona uma nova aba dinamicamente
  void _addNewTab(String title, IconData icon, {bool isClosable = true}) {
    if (widget.onNewTab == null) return;

    final existingIndex = _tabs.indexWhere((tab) => tab.title == title);
    if (existingIndex != -1) {
      // Se já existe, apenas ativa essa aba (sem criar nova)
      _tabController.animateTo(existingIndex);
      return;
    }

    if (_tabs.length == widget.maxTotalTabs) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Número máximo de tabs atingido")),
      );

      return;
    }

    final newPage = widget.onNewTab!(title, icon);

    setState(() {
      _tabs.add(
        _TabViewWidgetData(
          title: title,
          icon: icon,
          page: newPage,
          isClosable: isClosable,
        ),
      );

      _recreateTabController(initialIndex: _tabs.length - 1);
    });
  }

  /// Fecha uma aba (se for fechável)
  void _closeTab(int index) async {
    if (!_tabs[index].isClosable || _removingIndices.contains(index)) return;

    setState(() {
      _removingIndices.add(index);
    });

    // Aguarda a animação terminar (duração dos efeitos)
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    setState(() {
      _tabs.removeAt(index);
      _removingIndices.remove(index);

      final newLength = _tabs.length;
      final newIndex = _tabController.index >= newLength
          ? newLength - 1
          : _tabController.index;

      _recreateTabController(initialIndex: newIndex.clamp(0, newLength - 1));
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = widget.backgroundColor ?? theme.scaffoldBackgroundColor;
    final tabColor = widget.tabColor ?? theme.primaryColor;
    final activeColor = widget.activeTabColor ?? Colors.white;

    return ChangeNotifierProvider(
      create: (_) => TabViewWidgetProvider(_addNewTab),
      child: _kb.wrapWithShortcuts(
        child: Scaffold(
          backgroundColor: bgColor,
          body: Column(
            children: [
              // Barra horizonatl de abas
              Container(
                height: widget.tabHeight,
                color: tabColor.withValues(alpha: 0.08),
                child: Row(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _tabs.length,
                        itemBuilder: (context, index) {
                          final tab = _tabs[index];
                          final isActive = index == _tabController.index;
                          final isRemoving = _removingIndices.contains(index);
                          bool isHovered = false;

                          return StatefulBuilder(
                                builder: (context, setState) {
                                  return MouseRegion(
                                    onEnter: (_) =>
                                        setState(() => isHovered = true),
                                    onExit: (_) =>
                                        setState(() => isHovered = false),
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: () =>
                                          _tabController.animateTo(index),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isActive
                                              ? activeColor
                                              : isHovered
                                              ? activeColor.withValues(
                                                  alpha: 0.6,
                                                )
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(8),
                                          ),
                                          border: Border(
                                            bottom: BorderSide(
                                              width: 1.0,
                                              color: activeColor.withValues(
                                                alpha: 0.4,
                                              ),
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              tab.icon,
                                              size: 16,
                                              color: isActive
                                                  ? tabColor
                                                  : theme
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.color,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                tab.title,
                                                style:
                                                    (widget.tabTextStyle ??
                                                            const TextStyle(
                                                              fontSize: 13,
                                                            ))
                                                        .copyWith(
                                                          color: isActive
                                                              ? tabColor
                                                              : theme
                                                                    .textTheme
                                                                    .bodyMedium
                                                                    ?.color,
                                                          fontWeight: isActive
                                                              ? FontWeight.w600
                                                              : null,
                                                        ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (isActive && tab.isClosable) ...[
                                              const SizedBox(width: 8),
                                              GestureDetector(
                                                onTap: () => _closeTab(index),
                                                child: Icon(
                                                  Icons.close,
                                                  size: 14,
                                                  color: isActive
                                                      ? tabColor
                                                      : Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              )
                              .animate(
                                // Aplica animação de entrada
                                effects: isRemoving
                                    ? null
                                    : [
                                        MoveEffect(begin: Offset(-100, 0)),
                                        FadeEffect(),
                                      ],
                              )
                              .animate(
                                // Aplica animação de saída se estiver sendo removido
                                target: isRemoving ? 1 : 0,
                                effects: [
                                  SlideEffect(
                                    begin: Offset(0, 0),
                                    end: Offset(-1.5, 0),
                                    duration: 300.ms,
                                    curve: Curves.easeInOut,
                                  ),
                                  FadeEffect(
                                    begin: 1.0,
                                    end: 0.0,
                                    duration: 300.ms,
                                  ),
                                ],
                              );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 4, color: Colors.white),
              Expanded(
                child: IndexedStack(
                  index: _tabController.index,
                  children: _tabs
                      .map(
                        (tab) => tab.page.animate(
                          effects: [FadeEffect(curve: Curves.linear)],
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
