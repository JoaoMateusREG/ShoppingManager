import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../categories/categories_screen.dart';
import '../dependents/dependents_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        children: [
          SectionHeader(title: 'CADASTROS'),
          _tile(
            context,
            icon: Icons.people_outline,
            color: AppTheme.accent,
            title: 'Dependentes',
            subtitle: 'Gerenciar responsáveis por compras',
            onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const DependentsScreen())),
          ),
          _tile(
            context,
            icon: Icons.category_outlined,
            color: AppTheme.accentAlt,
            title: 'Categorias',
            subtitle: 'Tipos de gastos (alimentação, transporte...)',
            onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const CategoriesScreen())),
          ),

          SectionHeader(title: 'DADOS'),
          _tile(
            context,
            icon: Icons.upload_outlined,
            color: const Color(0xFF48CFAD),
            title: 'Exportar dados',
            subtitle: 'Compartilhar backup via WhatsApp, e-mail...',
            onTap: () => _export(context),
          ),
          _tile(
            context,
            icon: Icons.download_outlined,
            color: const Color(0xFFFFB347),
            title: 'Importar dados',
            subtitle: 'Substituir todos os dados pelo arquivo importado',
            onTap: () => _import(context),
          ),

          SectionHeader(title: 'SOBRE'),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💳 Gerenciador de Dívidas',
                  style: TextStyle(fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary, fontSize: 16)),
                const SizedBox(height: 4),
                Text('Versão 1.0.0',
                  style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text(
                  'Gerencie seus cartões de crédito, compras parceladas e gastos por pessoa em um só lugar. '
                  'Todos os dados ficam salvos localmente no seu dispositivo.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    try {
      await context.read<AppProvider>().exportData();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao exportar: $e'),
            backgroundColor: AppTheme.error));
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Importar dados?'),
        content: const Text(
          'ATENÇÃO: Todos os dados atuais serão substituídos pelos dados do arquivo importado. '
          'Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Importar',
              style: TextStyle(color: AppTheme.warning))),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final content = await file.readAsString();
        
        if (context.mounted) {
          final success = await context.read<AppProvider>().importData(content);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(success
                ? 'Dados importados com sucesso!'
                : 'Erro: arquivo inválido'),
              backgroundColor: success ? AppTheme.success : AppTheme.error,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao importar: $e'),
            backgroundColor: AppTheme.error));
      }
    }
  }
}
