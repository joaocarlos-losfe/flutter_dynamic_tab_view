import 'package:flutter/material.dart';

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
