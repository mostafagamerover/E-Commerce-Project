import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/show_model.dart';
import '../repositories/show_repository.dart';
import '../services/image_picker_service.dart';
import '../widgets/delete_show_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/show_card.dart';
import 'add_show_screen.dart';
import 'show_details_screen.dart';

/// Displays all shows created by the vendor with search and delete support.
class ShowListScreen extends StatefulWidget {
  const ShowListScreen({
    super.key,
    required this.showRepository,
    required this.imagePickerService,
  });

  final ShowRepository showRepository;
  final ImagePickerService imagePickerService;

  @override
  State<ShowListScreen> createState() => _ShowListScreenState();
}

class _ShowListScreenState extends State<ShowListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddShow() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddShowScreen(
          showRepository: widget.showRepository,
          imagePickerService: widget.imagePickerService,
        ),
      ),
    );
  }

  void _openShowDetails(ShowModel show) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShowDetailsScreen(
          showId: show.id,
          showRepository: widget.showRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Shows'),
        actions: [
          IconButton(
            onPressed: _openAddShow,
            tooltip: 'Add Show',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search shows by title or description...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ShowModel>>(
              stream: widget.showRepository.watchShows(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return EmptyStateView(
                    icon: Icons.error_outline_rounded,
                    title: 'Could not load shows',
                    message: snapshot.error.toString(),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allShows = snapshot.data!;
                final filteredShows = _query.isEmpty
                    ? allShows
                    : allShows.where((show) {
                        final needle = _query.toLowerCase();
                        return show.title.toLowerCase().contains(needle) ||
                            show.description.toLowerCase().contains(needle);
                      }).toList();

                if (filteredShows.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.event_busy_rounded,
                    title: _query.isEmpty
                        ? 'No shows created yet'
                        : 'No matching shows',
                    message: _query.isEmpty
                        ? 'Tap below to create a new arena show.'
                        : 'Try clearing or changing your search query.',
                    actionLabel: _query.isEmpty ? 'Add Show' : null,
                    onAction: _query.isEmpty ? _openAddShow : null,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    88,
                  ),
                  itemCount: filteredShows.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final show = filteredShows[index];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: ShowCard(
                          show: show,
                          onTap: () => _openShowDetails(show),
                          onDelete: () => confirmAndDeleteShow(
                            context: context,
                            repository: widget.showRepository,
                            show: show,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddShow,
        icon: const Icon(Icons.add),
        label: const Text('Add Show'),
      ),
    );
  }
}
