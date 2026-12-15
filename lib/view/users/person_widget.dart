import 'dart:math' as math;

import 'package:ccbt_survey/model/model.dart';
import 'package:ccbt_survey/provider/participant_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../model/person_model.dart';
import '../../provider/person_provider.dart';
import '../widgets/widgets.dart';

class PersonWidget extends StatefulWidget {
  const PersonWidget({super.key});

  @override
  State<PersonWidget> createState() => _PersonWidgetState();
}

class _PersonWidgetState extends State<PersonWidget> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _currentPage = 0;
  int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<PersonProvider>().fetchAllPersons();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Person> _filter(List<Person> persons) {
    if (_query.isEmpty) return persons;
    return persons.where((p) {
      final name = '${p.firstName ?? ''} ${p.lastName ?? ''}'.toLowerCase();
      return name.contains(_query) ||
          (p.email ?? '').toLowerCase().contains(_query) ||
          (p.phone ?? '').toLowerCase().contains(_query) ||
          '${p.id ?? ''}' == _query;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16).copyWith(bottom: 8),
          child: Row(
            children: [
              const Text(
                "People",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Consumer<PersonProvider>(
                builder: (context, provider, _) {
                  final total = provider.allPersonsResponse.data?.length;
                  if (total == null) return const SizedBox.shrink();
                  return _CountBadge(count: total);
                },
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: () => context
                    .read<PersonProvider>()
                    .fetchAllPersons(isRefresh: true),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SearchFieldWidget(
            controller: _searchController,
            hintText: 'Search name, email or phone',
            onChanged: (value) => setState(() {
              _query = value.trim().toLowerCase();
              _currentPage = 0;
            }),
          ),
        ),
        Expanded(
          child: Consumer<PersonProvider>(
            builder: (context, provider, child) {
              final response = provider.allPersonsResponse;
              if (response.isLoading || response.isIdle) {
                return const Center(child: CircularProgressIndicator());
              } else if (response.isError) {
                return Center(
                    child: Text(response.error ?? 'Error loading people'));
              }

              final filtered = _filter(response.data ?? []);
              final totalPages =
                  math.max(1, (filtered.length / _pageSize).ceil());
              final page = math.min(_currentPage, totalPages - 1);
              final start = page * _pageSize;
              final persons = filtered.sublist(
                  start, math.min(start + _pageSize, filtered.length));

              return Column(
                children: [
                  Expanded(
                    child: persons.isEmpty
                        ? Center(
                            child: Text(_query.isEmpty
                                ? 'No people found'
                                : 'No people match "$_query"'))
                        : RefreshIndicator(
                            onRefresh: () =>
                                provider.fetchAllPersons(isRefresh: true),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: persons.length,
                              itemBuilder: (context, index) => _buildPersonCard(
                                  context, provider, persons[index]),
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

  Widget _buildPersonCard(
      BuildContext context, PersonProvider provider, Person person) {
    final colors = Theme.of(context).colorScheme;
    final selected = provider.selectedPersonId == person.id;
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
          provider.selectPerson(person.id!);
          context
              .read<ParticipantProvider>()
              .fetchParticipantsByPerson(person.id!, isRefresh: true);
        },
        title: Text(
          '${person.firstName ?? ''} ${person.lastName ?? ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          person.email ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          tooltip: 'Edit',
          onPressed: () => _showPersonBottomSheet(context, person: person),
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmation(
      BuildContext context, int personId, int page) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Person'),
        content: const Text('Are you sure you want to delete this person?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context
                  .read<PersonProvider>()
                  .deletePerson(personId.toString(), page);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showPersonBottomSheet(BuildContext context, {Person? person}) {
    final firstNameController = TextEditingController(text: person?.firstName);
    final lastNameController = TextEditingController(text: person?.lastName);
    final emailController = TextEditingController(text: person?.email);
    final phoneController = TextEditingController(text: person?.phone);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Center(
          child: Container(
            width: 400,

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Theme.of(context).colorScheme.surface,
            ),
            margin: EdgeInsets.all(20),
            // height: double.maxFinite,
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    person == null ? 'Add Person' : 'Edit Person',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextFieldWidget(
                    controller: firstNameController,
                    hintText: 'First Name',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter first name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFieldWidget(
                    controller: lastNameController,
                    hintText: 'Last Name',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter last name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFieldWidget(
                    controller: emailController,
                    hintText: 'Email',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFieldWidget(
                    controller: phoneController,
                    hintText: 'Phone',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: ButtonWidget(
                            isSecondary: true,
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            text: 'Cancel',
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ButtonWidget(
                          text: person == null ? 'Add' : 'Update',
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final updatedPerson = Person(
                                id: person?.id,
                                firstName: firstNameController.text,
                                lastName: lastNameController.text,
                                email: emailController.text,
                                phone: phoneController.text,
                              );

                              if (person == null) {
                                context
                                    .read<PersonProvider>()
                                    .createPerson(updatedPerson);
                              } else {
                                context
                                    .read<PersonProvider>()
                                    .updatePerson(updatedPerson);
                              }

                              Navigator.pop(context);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;
  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text('$count',
          style: TextStyle(fontSize: 12, color: colors.onPrimaryContainer)),
    );
  }
}
