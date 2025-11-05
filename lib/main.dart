import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tab_view/widgets/custom_tab_view.dart';

///  Exemplo completo de uso do componente CustomTabView
///  Autor: João Carlos de Sousa Fé
///  Data: 05/nov/2025
///
///  Demonstração prática de um layout com abas dinâmicas:
///  - A aba inicial (HomePage)
///  - Abertura de novas abas dinamicamente (Dashboard, Configurações, etc.)
///  - Preservação de estado entre as abas (usando AutomaticKeepAliveClientMixin)
///  - Criação automática de páginas com base no título recebido

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Custom TabView',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey.shade100,
      ),
      home: TabViewWidget(
        initialPage: const HomePage(),
        initialPageIcon: Icons.draw_outlined,
        initialPageTitle: "Pagina principal",
        maxTotalTabs: 4, // numero maximo de tabs permitido
        /// Define qual página abrir quando uma nova aba é solicitada
        onNewTab: (title, icon) {
          switch (title) {
            case "Dashboard":
              return const DashboardPage();
            case "Configurações":
              return const SettingsPage();
            case "Relatórios":
              return const ReportsPage();
            case "Usuários":
              return const UsersPage();
            default:
              return const Center(child: Text("Default"));
          }
        },
        backgroundColor: Colors.grey.shade100,
        tabColor: Colors.blue,
      ),
    );
  }
}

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

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool darkMode = false;
  String language = "pt";

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ListView(
        children: [
          Text(
            "Configurações",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            title: const Text("Modo escuro"),
            value: darkMode,
            onChanged: (val) => setState(() => darkMode = val),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: language,
            decoration: const InputDecoration(labelText: "Idioma"),
            items: const [
              DropdownMenuItem(value: "pt", child: Text("Português")),
              DropdownMenuItem(value: "en", child: Text("Inglês")),
              DropdownMenuItem(value: "es", child: Text("Espanhol")),
            ],
            onChanged: (val) => setState(() => language = val ?? "pt"),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Configurações salvas!")),
            ),
            icon: const Icon(Icons.save),
            label: const Text("Salvar Alterações"),
          ),
        ],
      ),
    );
  }
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  int _selectedMonth = 1;

  final months = const [
    "Janeiro",
    "Fevereiro",
    "Março",
    "Abril",
    "Maio",
    "Junho",
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Relatórios", style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 20),
          DropdownButton<int>(
            value: _selectedMonth,
            onChanged: (v) => setState(() => _selectedMonth = v ?? 1),
            items: List.generate(
              months.length,
              (i) => DropdownMenuItem(value: i + 1, child: Text(months[i])),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: 10,
              itemBuilder: (context, i) => ListTile(
                leading: const Icon(Icons.insert_drive_file),
                title: Text("Relatório $_selectedMonth-${i + 1}"),
                subtitle: Text("Resumo do relatório ${i + 1}"),
                trailing: IconButton(
                  icon: const Icon(Icons.open_in_new),
                  onPressed: () {
                    context.read<TabViewWidgetProvider>().openNewTab(
                      "Detalhe Relatório ${i + 1}",
                      Icons.description,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final List<String> users = ["Ana", "Bruno", "Carlos", "Daniela"];
  final TextEditingController controller = TextEditingController();

  void _addUser() {
    if (controller.text.trim().isEmpty) return;
    setState(() {
      users.add(controller.text.trim());
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Usuários", style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(labelText: "Novo usuário"),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _addUser,
                child: const Text("Adicionar"),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, i) => ListTile(
                leading: const Icon(Icons.person),
                title: Text(users[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
