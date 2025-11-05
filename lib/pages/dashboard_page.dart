import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tab_view/widgets/tab_view_widget.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  double progress = 0.6;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Dashboard", style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 10),
          const Text("Resumo de desempenho do sistema:"),
          const SizedBox(height: 20),
          LinearProgressIndicator(value: progress),
          const SizedBox(height: 10),
          Text("Progresso: ${(progress * 100).toStringAsFixed(1)}%"),
          const SizedBox(height: 20),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  context.read<TabViewWidgetProvider>().openNewTab(
                    "Relatórios",
                    Icons.analytics,
                  );
                },
                icon: const Icon(Icons.analytics),
                label: const Text("Ver Relatórios"),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<TabViewWidgetProvider>().openNewTab(
                    "Usuários",
                    Icons.people,
                  );
                },
                icon: const Icon(Icons.people),
                label: const Text("Gerenciar Usuários"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
