import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../model/participant_model.dart';
import '../../provider/provider.dart';
import '../widgets/widgets.dart';

class ParticipantWidget extends StatefulWidget {
  const ParticipantWidget({super.key});

  @override
  State<ParticipantWidget> createState() => _ParticipantWidgetState();
}

class _ParticipantWidgetState extends State<ParticipantWidget> {
  // Search inside the "Select Person" dialog
  final TextEditingController _searchController = TextEditingController();
  // Search for the participant list
  final TextEditingController _listSearchController = TextEditingController();
  String _query = '';
  int _currentPage = 0;
  int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<ParticipantProvider>().fetchAllParticipants();
    });

    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _listSearchController.dispose();
    super.dispose();
  }

  // Debounce search input in the person-selection dialog
  Timer? _debounce;
  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<PersonProvider>().searchPersons(_searchController.text);
      }
    });
  }

  List<Participant> _filter(List<Participant> participants) {
    if (_query.isEmpty) return participants;
    return participants.where((p) {
      final person = p.person;
      final name =
          '${person?.firstName ?? ''} ${person?.lastName ?? ''}'.toLowerCase();
      return name.contains(_query) ||
          (person?.email ?? '').toLowerCase().contains(_query) ||
          '${p.id ?? ''}'.contains(_query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16).copyWith(bottom: 8),
          child: Row(
            children: [
              const Flexible(
                child: Text(
                  "Participants",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Consumer<ParticipantProvider>(
                builder: (context, provider, _) {
                  final total = provider.allParticipantsResponse.data?.length;
                  if (total == null) return const SizedBox.shrink();
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('$total',
                        style: TextStyle(
                            fontSize: 12, color: colors.onPrimaryContainer)),
                  );
                },
              ),
              const Spacer(),
              Builder(builder: (context) {
                final compact = MediaQuery.sizeOf(context).width < 1300;
                final style = IconButton.styleFrom(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                );
                void onAdd() => _showPersonSelectionDialog(context);
                return compact
                    ? IconButton(
                        tooltip: 'Add Participant',
                        onPressed: onAdd,
                        icon: const Icon(Icons.add),
                        style: style,
                      )
                    : TextButton.icon(
                        onPressed: onAdd,
                        label: const Text('Add Participant'),
                        icon: const Icon(Icons.add),
                        style: style,
                      );
              }),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SearchFieldWidget(
            controller: _listSearchController,
            hintText: 'Search name, email or ID',
            onChanged: (value) => setState(() {
              _query = value.trim().toLowerCase();
              _currentPage = 0;
            }),
          ),
        ),
        Expanded(
          child: Consumer<ParticipantProvider>(
            builder: (context, provider, child) {
              final response = provider.allParticipantsResponse;
              if (response.isLoading || response.isIdle) {
                return const Center(child: CircularProgressIndicator());
              } else if (response.isError) {
                return Center(
                    child:
                        Text(response.error ?? 'Error loading participants'));
              }

              final filtered = _filter(response.data ?? []);
              final totalPages =
                  math.max(1, (filtered.length / _pageSize).ceil());
              final page = math.min(_currentPage, totalPages - 1);
              final start = page * _pageSize;
              final participants = filtered.sublist(
                  start, math.min(start + _pageSize, filtered.length));

              return Column(
                children: [
                  Expanded(
                    child: participants.isEmpty
                        ? Center(
                            child: Text(_query.isEmpty
                                ? 'No participants found'
                                : 'No participants match "$_query"'))
                        : RefreshIndicator(
                            onRefresh: () =>
                                provider.fetchAllParticipants(isRefresh: true),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: participants.length,
                              itemBuilder: (context, index) =>
                                  _buildParticipantCard(
                                      context, provider, participants[index]),
                            ),
                          ),
                  ),
                  PaginationWidget(
                    currentPage: page,
                    totalPages: totalPages,
                    totalItems: filtered.length,
                    pageSize: _pageSize,
                    loadPage: (p) => setState(() => _currentPage = p),
                    onPageSizeChanged: (size) => setState(() {
                      _pageSize = size;
                      _currentPage = 0;
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildParticipantCard(BuildContext context,
      ParticipantProvider provider, Participant participant) {
    final colors = Theme.of(context).colorScheme;
    final selected = provider.selectedParticipantId == participant.id;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? colors.primary : colors.primaryContainer,
        ),
      ),
      color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () {
          provider.selecteParticipant(participant.id!);
          context.read<ResponseProvider>().fetchResponsesByParticipant(
              participant.id.toString(),
              isRefresh: true);
        },
        title: Text(
          '${participant.person?.firstName ?? ''} ${participant.person?.lastName ?? ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('ID: ${participant.id}'),
        trailing: IconButton(
          icon: const Icon(Icons.delete),
          tooltip: 'Delete',
          onPressed: () => _showDeleteConfirmation(context, participant),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Participant participant) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Participant'),
        content: Text(
            'Are you sure you want to delete participant \n ${participant.person?.firstName ?? ''} ${participant.person?.lastName ?? ''}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context
                  .read<ParticipantProvider>()
                  .deleteParticipant(participant.id.toString());
              Navigator.pop(context);

              // Show success message
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Participant deleted successfully'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showPersonSelectionDialog(BuildContext context) {
    // Reset search field and clear provider's search
    _searchController.clear();
    context.read<PersonProvider>().searchPersons('');

    // Fetch all persons
    Future.microtask(() {
      context.read<PersonProvider>().fetchAllPersons(isRefresh: true);
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Consumer<PersonProvider>(
          builder: (context, personProvider, child) {
            return Center(
              child: Container(
                width: 600,
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Theme.of(context).colorScheme.surface,
                ),
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Select Person',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by name or email',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        filled: true,
                        fillColor:
                            Theme.of(context).colorScheme.surfaceContainerLow,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          if (personProvider.allPersonsResponse.isLoading) {
                            return const Center(
                                child: CircularProgressIndicator());
                          } else if (personProvider
                              .allPersonsResponse.isError) {
                            return Center(
                              child: Text(
                                  personProvider.allPersonsResponse.error ??
                                      'Error loading persons'),
                            );
                          } else if (personProvider
                                  .filteredPersonsResponse.data?.isEmpty ??
                              true) {
                            return const Center(
                                child: Text('No persons found'));
                          }

                          final filteredPersons =
                              personProvider.filteredPersonsResponse.data ?? [];

                          return ListView.builder(
                            shrinkWrap: true,
                            itemCount: filteredPersons.length,
                            itemBuilder: (context, index) {
                              final person = filteredPersons[index];
                              return Card(
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primaryContainer,
                                  ),
                                ),
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerLow,
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  title: Text(
                                      '${person.firstName ?? ''} ${person.lastName ?? ''}'),
                                  subtitle: Text(person.email ?? ''),
                                  onTap: () {
                                    if (person.id != null) {
                                      final participantProvider =
                                          Provider.of<ParticipantProvider>(
                                              context,
                                              listen: false);
                                      participantProvider
                                          .createParticipant(person.id!);
                                      Navigator.of(context).pop();

                                      // Show success message
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Creating participant for ${person.firstName} ${person.lastName}'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
