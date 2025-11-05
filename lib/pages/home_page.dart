import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tab_view/widgets/tab_view_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _clickCount = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Página Principal",
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Image.asset("assets/key.gif", scale: 2),
                  const SizedBox(height: 20),
                  Text(
                    "Precione as setas esquerda e direita juntamente com a tecla option ou alt para alternar entre as tabs < >",
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Você clicou $_clickCount vezes.",
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => setState(() => _clickCount++),
                    icon: const Icon(Icons.add),
                    label: const Text("Incrementar contador"),
                  ),
                  const Divider(height: 32),
                  ElevatedButton.icon(
                    onPressed: () =>
                        //dispara o provider para adicionar a nova pagina com base no titulo onde o componente TabViewWidget foi invocado (main.dart)
                        /**
                          *  onNewTab: (title, icon) {
                                switch (title) {
                                  case "Dashboard":
                                    return const DashboardPage();
                                }
                              },
                          */
                        context.read<TabViewWidgetProvider>().openNewTab(
                          "Dashboard",
                          Icons.dashboard,
                          isClosable: false, // travar para nao  permitir fechar
                        ),
                    icon: const Icon(Icons.dashboard),
                    label: const Text("Abrir Dashboard"),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () => context
                        .read<TabViewWidgetProvider>()
                        .openNewTab("Configurações", Icons.settings),
                    icon: const Icon(Icons.settings),
                    label: const Text("Abrir Configurações"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
