# 💳 Gerenciador de Dívidas

Aplicativo Flutter para gerenciar cartões de crédito, compras parceladas e gastos por pessoa/dependente.

## Funcionalidades

- **Múltiplos cartões de crédito** com visual personalizado (cor, banco, últimos dígitos)
- **Dia de fechamento por mês** (configurável individualmente por mês e por cartão)
- **Dia de vencimento** fixo por cartão
- **Compras parceladas** com cálculo automático de qual fatura cada parcela entra
- **Navegação por mês** para visualizar faturas futuras e passadas
- **Responsável por compra** (Titular ou dependente cadastrado)
- **Categorias** personalizáveis (alimentação, transporte, moradia, etc.)
- **Dependentes** com avatar emoji e cor
- **Relatório por pessoa** com breakdown por cartão
- **Relatório por categoria** com gráfico de pizza
- **Exportar backup** (JSON) via WhatsApp, e-mail, etc.
- **Importar backup** (substitui todos os dados)
- **Dados salvos localmente** usando Hive

## Como rodar

### Pré-requisitos
- Flutter SDK 3.x instalado
- Android Studio / VS Code com extensão Flutter

### Setup

```bash
cd dividas_app
flutter pub get
flutter run
```

### Build APK

```bash
flutter build apk --release
```

O APK estará em `build/app/outputs/flutter-apk/app-release.apk`

## Estrutura do projeto

```
lib/
├── main.dart                    # Entry point + navegação principal
├── models/
│   ├── category_model.dart      # Modelo de categoria
│   ├── credit_card_model.dart   # Modelo de cartão de crédito
│   ├── dependent_model.dart     # Modelo de dependente
│   └── purchase_model.dart      # Modelo de compra
├── providers/
│   └── app_provider.dart        # State management (ChangeNotifier)
├── screens/
│   ├── cards/
│   │   ├── cards_screen.dart    # Lista de cartões
│   │   ├── card_detail_screen.dart  # Detalhe + compras por mês
│   │   └── card_form_screen.dart    # Criar/editar cartão
│   ├── purchases/
│   │   └── purchase_form_screen.dart # Criar/editar compra
│   ├── reports/
│   │   └── reports_screen.dart  # Relatórios por pessoa e categoria
│   ├── dependents/
│   │   └── dependents_screen.dart   # Gerenciar dependentes
│   ├── categories/
│   │   └── categories_screen.dart   # Gerenciar categorias
│   └── settings/
│       └── settings_screen.dart     # Configurações + export/import
├── theme/
│   └── app_theme.dart           # Tema escuro personalizado
└── widgets/
    ├── common_widgets.dart      # Widgets reutilizáveis
    └── credit_card_widget.dart  # Visual do cartão de crédito
```

## Lógica de fechamento de fatura

- Se a compra foi feita **antes ou no dia de fechamento** → entra na fatura do **mês atual**
- Se foi feita **depois do fechamento** → entra na fatura do **mês seguinte**
- Para compras parceladas, a lógica se aplica à **primeira parcela**, e as seguintes entram nos meses subsequentes
- O dia de fechamento pode ser alterado **mês a mês** (para casos em que o banco muda o fechamento)
- O dia de vencimento é **fixo** para todos os meses do cartão

## Dependências principais

| Pacote | Uso |
|--------|-----|
| `hive` + `hive_flutter` | Banco de dados local |
| `provider` | Gerenciamento de estado |
| `fl_chart` | Gráfico de pizza no relatório |
| `google_fonts` | Fonte Poppins |
| `share_plus` | Compartilhamento de arquivo de backup |
| `file_picker` | Seleção de arquivo para importação |
| `flutter_slidable` | Swipe para editar/excluir compras |
| `intl` | Formatação de moeda e data em pt_BR |
