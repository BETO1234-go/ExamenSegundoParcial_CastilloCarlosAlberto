import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/game.dart';
import 'add_game_screen.dart';
import 'edit_game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Game> games = [];
  bool isLoading = true;
  String? selectedStatus;
  int? selectedRating;

  @override
  void initState() {
    super.initState();
    loadGames();
  }

  Future<void> loadGames() async {
    setState(() => isLoading = true);
    final loadedGames = await DatabaseHelper.instance.getAllGames();
    setState(() {
      games = loadedGames;
      isLoading = false;
    });
  }

  List<Game> getFilteredGames() {
    List<Game> filtered = games;

    if (selectedStatus != null && selectedStatus!.isNotEmpty) {
      filtered = filtered
          .where((game) => game.status == selectedStatus)
          .toList();
    }

    if (selectedRating != null) {
      filtered = filtered
          .where((game) => game.rating.toInt() == selectedRating)
          .toList();
    }

    return filtered;
  }

  Future<void> deleteGame(int id) async {
    await DatabaseHelper.instance.deleteGame(id);
    loadGames();
  }

  @override
  Widget build(BuildContext context) {
    final filteredGames = getFilteredGames();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Biblioteca de Juegos'),
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildFiltersSection(),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredGames.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.games_outlined,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          selectedStatus != null || selectedRating != null
                              ? 'No hay juegos con estos filtros'
                              : 'No hay videojuegos.\nPresiona + para agregar uno.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadGames,
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: filteredGames.length,
                      itemBuilder: (context, index) {
                        final game = filteredGames[index];
                        return GameCard(
                          game: game,
                          onDelete: () => deleteGame(game.id!),
                          onEdit: () async {
                            final edited = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditGameScreen(game: game),
                              ),
                            );
                            if (edited == true) loadGames();
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0F3460),
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddGameScreen()),
          );
          if (added == true) loadGames();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Chip(
              label: const Text('Estado'),
              avatar: const Icon(Icons.filter_alt, size: 18),
              onDeleted: selectedStatus != null
                  ? () => setState(() => selectedStatus = null)
                  : null,
            ),
            const SizedBox(width: 8),
            DropdownButton<String?>(
              underline: const SizedBox(),
              value: selectedStatus,
              hint: const Text('Todos'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todos')),
                const DropdownMenuItem(
                  value: 'Pending',
                  child: Text('Pendiente'),
                ),
                const DropdownMenuItem(
                  value: 'Playing',
                  child: Text('Jugando'),
                ),
                const DropdownMenuItem(
                  value: 'Completed',
                  child: Text('Completado'),
                ),
              ],
              onChanged: (value) => setState(() => selectedStatus = value),
            ),
            const SizedBox(width: 16),
            Chip(
              label: const Text('Estrellas'),
              avatar: const Icon(Icons.star, size: 18),
              onDeleted: selectedRating != null
                  ? () => setState(() => selectedRating = null)
                  : null,
            ),
            const SizedBox(width: 8),
            DropdownButton<int?>(
              underline: const SizedBox(),
              value: selectedRating,
              hint: const Text('Todas'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas')),
                ...List.generate(
                  5,
                  (i) =>
                      DropdownMenuItem(value: i + 1, child: Text('★ ${i + 1}')),
                ),
              ],
              onChanged: (value) => setState(() => selectedRating = value),
            ),
          ],
        ),
      ),
    );
  }
}

class GameCard extends StatelessWidget {
  const GameCard({
    required this.game,
    required this.onDelete,
    required this.onEdit,
  });

  final Game game;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'playing':
        return const Color(0xFF00BCD4);
      case 'completed':
        return const Color(0xFF4CAF50);
      case 'pending':
        return const Color(0xFFFFA726);
      default:
        return Colors.grey;
    }
  }

  Color getRatingColor(double rating) {
    if (rating >= 4.5) {
      return const Color(0xFF4CAF50);
    } else if (rating >= 3.5) {
      return const Color(0xFF8BC34A);
    } else if (rating >= 2.5) {
      return const Color(0xFFFFC107);
    } else if (rating >= 1.5) {
      return const Color(0xFFFF9800);
    } else {
      return const Color(0xFFF44336);
    }
  }

  String getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'playing':
        return 'Jugando';
      case 'completed':
        return 'Completado';
      case 'pending':
        return 'Pendiente';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ratingColor = getRatingColor(game.rating);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: ratingColor.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border(left: BorderSide(color: ratingColor, width: 5)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: ratingColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            game.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              5,
                              (index) => Icon(
                                index < game.rating.toInt()
                                    ? Icons.star
                                    : Icons.star_outline,
                                color: Colors.white,
                                size: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            game.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${game.platform}${game.genre != null ? ' • ${game.genre}' : ''}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Chip(
                            label: Text(
                              getStatusLabel(game.status),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            backgroundColor: getStatusColor(game.status),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Editar'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF0F3460),
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Eliminar'),
                            content: Text(
                              '¿Eliminar "${game.title}"?\nEsta acción no se puede deshacer.',
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancelar'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  'Eliminar',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) onDelete();
                      },
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Eliminar'),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
