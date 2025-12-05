import 'package:flutter/material.dart';
import '../../models/item_colecao_model.dart';
import '../../models/tag_model.dart';

class ItemCard extends StatelessWidget {
  final ItemColecao item;
  final List<Tag> tagsDisponiveis;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ItemCard({
    super.key,
    required this.item,
    required this.tagsDisponiveis,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tagsDoItem = tagsDisponiveis
        .where((tag) => tag.id != null && item.tags.contains(tag.id!))
        .take(3)
        .toList();
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔥 LINHA 1: Ícone + Nome + Menu
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategoryIcon(item.categoria ?? 'Outro'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.nome,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.artista != null && item.artista!.isNotEmpty)
                          Text(
                            item.artista!,
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.more_vert, size: 16),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'editar',
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit, size: 14),
                            SizedBox(width: 6),
                            Text('Editar', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'deletar',
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete, size: 14, color: Colors.red),
                            SizedBox(width: 6),
                            Text('Deletar', style: TextStyle(fontSize: 12, color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'editar') onEdit();
                      if (value == 'deletar') onDelete();
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 6),
              
              // 🔥 LINHA 2: Categoria + Tags (LADO A LADO)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(item.categoria ?? 'Outro').withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _getCategoryColor(item.categoria ?? 'Outro')),
                      ),
                      child: Text(
                        item.categoria ?? 'Outro',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: _getCategoryColor(item.categoria ?? 'Outro'),
                        ),
                      ),
                    ),
                    if (tagsDoItem.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      ...tagsDoItem.map((tag) => Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: _buildTagChip(tag),
                          )),
                    ],
                  ],
                ),
              ),
              
              // 🔥 DESCRIÇÃO (se existir)
              if (item.descricao != null && item.descricao!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  item.descricao!,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              
              // 🔥 FOTOS
              if (item.fotos.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.photo, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${item.fotos.length} foto${item.fotos.length > 1 ? 's' : ''}',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(String categoria) {
    IconData icon;
    Color color;
    
    switch (categoria) {
      case 'Álbum':
        icon = Icons.album;
        color = Colors.purple;
        break;
      case 'Photocard':
        icon = Icons.photo;
        color = Colors.pink;
        break;
      case 'Poster':
        icon = Icons.image;
        color = Colors.orange;
        break;
      case 'Lightstick':
        icon = Icons.lightbulb;
        color = Colors.amber;
        break;
      case 'Revista':
        icon = Icons.menu_book;
        color = Colors.teal;
        break;
      case 'DVD':
      case 'Pelúcia':
        icon = Icons.album;
        color = Colors.indigo;
        break;
      default:
        icon = Icons.star;
        color = Colors.blue;
    }
    
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }

  Color _getCategoryColor(String categoria) {
    switch (categoria) {
      case 'Álbum':
        return Colors.purple;
      case 'Photocard':
        return Colors.pink;
      case 'Poster':
        return Colors.orange;
      case 'Lightstick':
        return Colors.amber;
      case 'Revista':
        return Colors.teal;
      case 'DVD':
      case 'Pelúcia':
        return Colors.indigo;
      default:
        return Colors.blue;
    }
  }

  Widget _buildTagChip(Tag tag) {
    final tagColor = _parseColor(tag.cor ?? '#2196F3');
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      constraints: const BoxConstraints(maxWidth: 70),
      decoration: BoxDecoration(
        color: tagColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: tagColor.withOpacity(0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: tagColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              tag.nomeTag,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: tagColor.withOpacity(0.8),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String colorString) {
    try {
      String hexColor = colorString.replaceAll('#', '');
      if (hexColor.length == 6) {
        hexColor = 'FF$hexColor';
      }
      return Color(int.parse(hexColor, radix: 16));
    } catch (e) {
      return Colors.blue;
    }
  }
}