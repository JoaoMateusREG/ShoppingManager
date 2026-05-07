import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/category_model.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

const _uuid = Uuid();

const _categoryEmojis = [
  '🍽️', '🚗', '🏠', '💊', '📚', '🎮', '👗', '📦',
  '✈️', '🎵', '💄', '🐾', '🏋️', '🎬', '💻', '🛒',
  '🍺', '☕', '📱', '🎁', '💡', '🔧', '💰', '🏦',
];
const _categoryColors = [
  '#FF6B35', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFEAA7',
  '#DDA0DD', '#F0A500', '#95A5A6', '#6C63FF', '#00D4AA',
  '#FF6B6B', '#FFB347', '#48CFAD', '#AC92EC', '#4FC3F7',
];

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final categories = provider.categories;

    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Nova categoria'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 100),
        itemCount: categories.length,
        itemBuilder: (_, i) {
          final cat = categories[i];
          return GlassCard(
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.hexToColor(cat.color).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(cat.icon, style: const TextStyle(fontSize: 24))),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(cat.name,
                    style: Theme.of(context).textTheme.titleMedium)),
                ColorDot(hexColor: cat.color, size: 10),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppTheme.textSecondary),
                  onPressed: () => _showForm(context, cat),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppTheme.surface,
                        title: const Text('Excluir categoria?'),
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
                      await context.read<AppProvider>().deleteCategory(cat.id);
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

  Future<void> _showForm(BuildContext context, CategoryModel? cat) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _CategoryForm(cat: cat),
    );
  }
}

class _CategoryForm extends StatefulWidget {
  final CategoryModel? cat;
  const _CategoryForm({this.cat});

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  late TextEditingController _nameController;
  late String _selectedEmoji;
  late String _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.cat?.name ?? '');
    _selectedEmoji = widget.cat?.icon ?? _categoryEmojis.first;
    _selectedColor = widget.cat?.color ?? _categoryColors.first;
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
          const SizedBox(height: 16),
          Text(widget.cat == null ? 'Nova categoria' : 'Editar categoria',
            style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),

          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nome da categoria',
              prefixIcon: Icon(Icons.label_outline, color: AppTheme.textSecondary),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),

          const Text('Ícone', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _categoryEmojis.map((e) => GestureDetector(
                onTap: () => setState(() => _selectedEmoji = e),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 8),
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
          ),
          const SizedBox(height: 16),

          const Text('Cor', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _categoryColors.map((c) => GestureDetector(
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
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final name = _nameController.text.trim();
                if (name.isEmpty) return;
                final provider = context.read<AppProvider>();

                if (widget.cat == null) {
                  await provider.addCategory(CategoryModel(
                    id: _uuid.v4(), name: name,
                    icon: _selectedEmoji, color: _selectedColor,
                    createdAt: DateTime.now(),
                  ));
                } else {
                  widget.cat!.name = name;
                  widget.cat!.icon = _selectedEmoji;
                  widget.cat!.color = _selectedColor;
                  await provider.updateCategory(widget.cat!);
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(widget.cat == null ? 'Criar' : 'Salvar'),
            ),
          ),
        ],
      ),
    );
  }
}
