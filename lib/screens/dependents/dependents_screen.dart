import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/dependent_model.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

const _uuid = Uuid();

const _emojis = ['👤', '👨', '👩', '👦', '👧', '👴', '👵', '🧑', '👨‍💼', '👩‍💼', '🧒', '👶'];
const _colors = [
  '#6C63FF', '#00D4AA', '#FF6B6B', '#FFB347',
  '#48CFAD', '#AC92EC', '#4FC3F7', '#FF8A65',
];

class DependentsScreen extends StatelessWidget {
  const DependentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final dependents = provider.dependents;

    return Scaffold(
      appBar: AppBar(title: const Text('Dependentes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(context, null),
        icon: const Icon(Icons.person_add),
        label: const Text('Adicionar'),
      ),
      body: dependents.isEmpty
        ? EmptyState(
            emoji: '👥',
            title: 'Nenhum dependente',
            subtitle: 'Adicione dependentes para atribuir compras a eles.',
            actionLabel: 'Adicionar dependente',
            onAction: () => _showForm(context, null),
          )
        : ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: dependents.length,
            itemBuilder: (_, i) {
              final dep = dependents[i];
              return GlassCard(
                child: Row(
                  children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: AppTheme.hexToColor(dep.color).withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(dep.emoji ?? '👤',
                          style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(dep.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: AppTheme.textSecondary),
                      onPressed: () => _showForm(context, dep),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AppTheme.surface,
                            title: const Text('Excluir dependente?'),
                            content: Text('As compras de "${dep.name}" perderão o responsável.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancelar')),
                              TextButton(onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Excluir',
                                  style: TextStyle(color: AppTheme.error))),
                            ],
                          ),
                        );
                        if (confirm == true && context.mounted) {
                          await context.read<AppProvider>().deleteDependent(dep.id);
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Future<void> _showForm(BuildContext context, DependentModel? dep) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _DependentForm(dep: dep),
    );
  }
}

class _DependentForm extends StatefulWidget {
  final DependentModel? dep;
  const _DependentForm({this.dep});

  @override
  State<_DependentForm> createState() => _DependentFormState();
}

class _DependentFormState extends State<_DependentForm> {
  late TextEditingController _nameController;
  late String _selectedEmoji;
  late String _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.dep?.name ?? '');
    _selectedEmoji = widget.dep?.emoji ?? '👤';
    _selectedColor = widget.dep?.color ?? _colors.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20,
        MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppTheme.divider,
                borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text(widget.dep == null ? 'Novo dependente' : 'Editar dependente',
            style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),

          // Emoji picker
          const Text('Avatar', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: _emojis.map((e) => GestureDetector(
              onTap: () => setState(() => _selectedEmoji = e),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: _selectedEmoji == e
                    ? AppTheme.accent.withOpacity(0.2)
                    : AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                  border: _selectedEmoji == e
                    ? Border.all(color: AppTheme.accent, width: 2)
                    : null,
                ),
                child: Center(child: Text(e, style: const TextStyle(fontSize: 24))),
              ),
            )).toList(),
          ),
          const SizedBox(height: 16),

          // Color picker
          const Text('Cor', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _colors.map((c) => GestureDetector(
              onTap: () => setState(() => _selectedColor = c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.hexToColor(c),
                  shape: BoxShape.circle,
                  border: _selectedColor == c
                    ? Border.all(color: Colors.white, width: 2.5)
                    : null,
                ),
                child: _selectedColor == c
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
              ),
            )).toList(),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nome',
              prefixIcon: Icon(Icons.person_outline, color: AppTheme.textSecondary),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final name = _nameController.text.trim();
                if (name.isEmpty) return;
                final provider = context.read<AppProvider>();

                if (widget.dep == null) {
                  await provider.addDependent(DependentModel(
                    id: _uuid.v4(), name: name,
                    emoji: _selectedEmoji, color: _selectedColor,
                    createdAt: DateTime.now(),
                  ));
                } else {
                  widget.dep!.name = name;
                  widget.dep!.emoji = _selectedEmoji;
                  widget.dep!.color = _selectedColor;
                  await provider.updateDependent(widget.dep!);
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(widget.dep == null ? 'Adicionar' : 'Salvar'),
            ),
          ),
        ],
      ),
    );
  }
}
