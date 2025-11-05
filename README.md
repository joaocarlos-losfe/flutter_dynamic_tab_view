# Documentação — Componente `TabViewWidget`

Este documento descreve o funcionamento e uso do **componente de abas dinâmicas (`TabViewWidget`)** desenvolvido em Flutter.
O componente permite **abrir, alternar e fechar abas dinamicamente** em uma única tela, mantendo o estado de cada página.

---

## Sumário

1. [Visão geral](#visão-geral)
2. [Principais classes](#principais-classes)
3. [Exemplo básico](#exemplo-básico)
4. [Abrindo abas dinamicamente](#abrindo-abas-dinamicamente)
5. [Configuração visual](#configuração-visual)
6. [Comportamento das abas](#comportamento-das-abas)
7. [Boas práticas](#boas-práticas)

---

![Alt text](demo.gif "Optional title")

## Visão geral

O `TabViewWidget` é um **container de múltiplas páginas** com suporte a:

* Criação e remoção dinâmica de abas.
* Animações suaves de entrada/saída (via `flutter_animate`).
* Ícones personalizados e títulos configuráveis.
* Preservação de estado por aba (ideal para dashboards).
* Fechamento condicional de abas (configurável por flag).
* Navegação entre tabs usando o teclado (alt ou option + setas (esquerda ou direita)).

---

## Principais classes

### `TabViewWidget`

O componente principal que gerencia:

* A lista de abas abertas.
* A barra superior de navegação.
* O conteúdo visível em cada aba.

**Parâmetros principais:**

| Parâmetro         | Tipo                                            | Descrição                                                                    |
| ----------------- | ----------------------------------------------- | ---------------------------------------------------------------------------- |
| `initialPage`     | `Widget`                                        | Página exibida na aba inicial (fixa, não pode ser fechada).                  |
| `onNewTab`        | `Widget Function(String title, IconData icon)?` | Função chamada ao abrir uma nova aba. Deve retornar o widget da nova página. |
| `backgroundColor` | `Color?`                                        | Cor de fundo do container principal.                                         |
| `tabColor`        | `Color?`                                        | Cor principal das abas.                                                      |
| `activeTabColor`  | `Color?`                                        | Cor de destaque da aba ativa.                                                |
| `hoverColor`      | `Color?`                                        | Cor aplicada quando o mouse passa sobre uma aba.                             |
| `tabTextStyle`    | `TextStyle?`                                    | Estilo do texto das abas.                                                    |
| `tabHeight`       | `double`                                        | Altura da barra de abas. Padrão: `42`.                                       |

---

### `TabViewWidgetProvider`

Provider auxiliar que permite **abrir novas abas de qualquer lugar da aplicação**, sem depender de contexto direto.

```dart
context.read<TabViewWidgetProvider>().openNewTab(
  "Configurações",
  Icons.settings,
  isClosable: true,
);
```

---

## Exemplo básico

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'tab_view_widget.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: TabViewWidget(
        initialPage: const HomePage(),
        onNewTab: (title, icon) {
          switch (title) {
            case "Dashboard":
              return const DashboardPage();
            case "Configurações":
              return const SettingsPage();
            default:
              return const Center(child: Text("Página não encontrada"));
          }
        },
      ),
    );
  }
}
```

---

## Abrindo abas dinamicamente

Qualquer widget descendente pode abrir uma nova aba usando o `TabViewWidgetProvider`.

### Exemplo:

```dart
ElevatedButton(
  onPressed: () {
    context.read<TabViewWidgetProvider>().openNewTab(
      "Relatórios",
      Icons.analytics,
    );
  },
  child: const Text("Abrir Relatórios"),
)
```

### Parâmetros:

| Nome         | Tipo       | Descrição                                         |
| ------------ | ---------- | ------------------------------------------------- |
| `title`      | `String`   | Nome da aba que será criada.                      |
| `icon`       | `IconData` | Ícone exibido na aba.                             |
| `isClosable` | `bool`     | Define se a aba pode ser fechada. Padrão: `true`. |

> Se uma aba com o mesmo título já existir, o componente **não cria uma nova**, apenas **foca na existente**.

---

## Configuração visual

O estilo das abas pode ser facilmente personalizado pelos parâmetros do `TabViewWidget`.

```dart
TabViewWidget(
  initialPage: const HomePage(),
  tabColor: Colors.blue,
  activeTabColor: Colors.white,
  backgroundColor: Colors.grey.shade100,
  tabTextStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
)
```

## Comportamento das abas

| Função                   | Descrição                                     |
| ------------------------ | --------------------------------------------- |
| `openNewTab`             | Cria e ativa uma nova aba.                    |
| `animateTo(index)`       | Troca para uma aba existente com animação.    |
| `_closeTab(index)`       | Fecha uma aba, se `isClosable` for `true`.    |
| `_recreateTabController` | Reconstrói o `TabController` após alterações. |

### Animações

* **Entrada:** `MoveEffect` + `FadeEffect`
* **Saída:** `SlideEffect` + `FadeEffect`

Essas animações são controladas pelo pacote [`flutter_animate`](https://pub.dev/packages/flutter_animate).

---

## Boas práticas

1. **Evite títulos repetidos** nas abas — eles são usados como chave de identificação.
2. **Use `isClosable: false`** para páginas principais (como “HomePage”).
3. **Use `maxTotalTab`** para definir o número total de abas máxima que podem ser aberto.
3. **Aplique `Provider` globalmente** apenas no widget raiz que contém o `TabViewWidget`.

---

## Estrutura recomendada

```
lib/
 ├── main.dart
 ├── widgets/
 │    └── tab_view_widget.dart
 ├── pages/
 │    ├── home_page.dart
 │    ├── dashboard_page.dart
 │    ├── settings_page.dart
 │    ├── reports_page.dart
 │    └── users_page.dart
```

## Pacotes utilizados
1. **flutter_animate: ^4.5.2**  para animações.
2. **provider: ^6.1.5+1** para para gerenciar a criação das abas.
3. **keyboard_service.dart** para manipulação via teclado das abas. certifique de ter o widget em `package:tab_view/services/keyboard_service.dart` ou no seu pacote de widgets.
---

## Exemplo de fluxo

1. O usuário abre o app → “Página Principal” é exibida.
2. Ele clica em “Abrir Dashboard” → nova aba “Dashboard” é criada.
3. No Dashboard, clica em “Relatórios” → nova aba “Relatórios” é aberta.
4. Cada aba mantém seu estado até ser fechada.
