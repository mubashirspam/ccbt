import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../model/answer_option_template_model.dart';
import '../../provider/option_template_provider.dart';
import '../widgets/button_widget.dart';
import '../widgets/textfield_widget.dart';

class TemplateScreen extends StatelessWidget {
  const TemplateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const TemplateContent(),
    );
  }
}

class TemplateContent extends StatelessWidget {
  const TemplateContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: Container(
          margin: const EdgeInsets.all(16).copyWith(right: 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: Theme.of(context).colorScheme.primaryContainer),
          ),
          child: const OptionTemplateWidget(),
        ),
      ),
      const SizedBox(width: 16)
    ]);
  }
}

class OptionTemplateWidget extends StatefulWidget {
  const OptionTemplateWidget({super.key});

  @override
  State<OptionTemplateWidget> createState() => _OptionTemplateWidgetState();
}

class _OptionTemplateWidgetState extends State<OptionTemplateWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.microtask(
          () => context.read<OptionTemplateProvider>().fetchAllTemplatesItem());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16).copyWith(bottom: 0),
          child: SizedBox(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Option Templates",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: () {
                    _showTemplateBottomSheet(context);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Create Template'),
                  style: TextButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    foregroundColor:
                        Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            child: Consumer<OptionTemplateProvider>(
              builder: (context, provider, child) {
                if (provider.allTemplatesResponse.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.allTemplatesResponse.isError) {
                  return Center(
                    child: Text(
                      provider.allTemplatesResponse.error ??
                          'An error occurred',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                final templates = provider.allTemplatesResponse.data ?? [];

                if (templates.isEmpty) {
                  return const Center(
                    child: Text('No templates available'),
                  );
                }

                // Group template items by template ID
                final Map<int?, List<AnswerOptionTemplateItem>>
                    groupedTemplates = {};
                for (var item in templates) {
                  if (item.answerOptionTemplate?.id != null) {
                    final templateId = item.answerOptionTemplate!.id!;
                    if (!groupedTemplates.containsKey(templateId)) {
                      groupedTemplates[templateId] = [];
                    }
                    groupedTemplates[templateId]!.add(item);
                  }
                }

                // Determine if this is a large screen
                final isLargeScreen = MediaQuery.of(context).size.width > 600;
                
                return ListView.builder(
                  itemCount: isLargeScreen
                      ? (groupedTemplates.length / 2).ceil()
                      : groupedTemplates.length,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, rowIndex) {
                    // For small screens, return a single item
                    if (!isLargeScreen) {
                      final templateId = groupedTemplates.keys.elementAt(rowIndex);
                      final templateItems = groupedTemplates[templateId]!;
                      final templateName = templateItems
                              .first.answerOptionTemplate?.answerOptionTemplate ??
                          'Unknown Template';
                      
                      return _buildTemplateCard(context, templateId, templateItems, templateName);
                    }
                    
                    // For large screens, return a row with two items side by side
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // First item
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: _buildTemplateCard(
                              context,
                              groupedTemplates.keys.elementAt(rowIndex * 2),
                              groupedTemplates[groupedTemplates.keys.elementAt(rowIndex * 2)]!,
                              groupedTemplates[groupedTemplates.keys.elementAt(rowIndex * 2)]!
                                      .first.answerOptionTemplate?.answerOptionTemplate ??
                                  'Unknown Template',
                            ),
                          ),
                        ),
                        // Second item (if available)
                        if (rowIndex * 2 + 1 < groupedTemplates.length)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: _buildTemplateCard(
                                context,
                                groupedTemplates.keys.elementAt(rowIndex * 2 + 1),
                                groupedTemplates[groupedTemplates.keys.elementAt(rowIndex * 2 + 1)]!,
                                groupedTemplates[groupedTemplates.keys.elementAt(rowIndex * 2 + 1)]!
                                        .first.answerOptionTemplate?.answerOptionTemplate ??
                                    'Unknown Template',
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateCard(BuildContext context, int? templateId,
      List<AnswerOptionTemplateItem> templateItems, String templateName) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        collapsedBackgroundColor:
            Theme.of(context).colorScheme.primaryContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        collapsedShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        title: Text(templateName,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${templateItems.length} options'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showTemplateBottomSheet(
                context,
                templateItems.first.answerOptionTemplate,
                templateItems,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () =>
                  _showDeleteConfirmation(context, templateId!),
            ),
          ],
        ),
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: templateItems.length,
            itemBuilder: (context, i) {
              final item = templateItems[i];
              return ListTile(
                title: Text(item.answerOption ?? 'Unnamed Option'),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showTemplateBottomSheet(
    BuildContext context, [
    AnswerOptionTemplate? existingTemplate,
    List<AnswerOptionTemplateItem>? existingItems,
  ]) async {
    final isEditing = existingTemplate != null;
    final templateNameController = TextEditingController(
        text: existingTemplate?.answerOptionTemplate ?? '');
    final List<TextEditingController> optionControllers = [];

    // If editing, populate option controllers with existing items
    if (existingItems != null && existingItems.isNotEmpty) {
      for (var item in existingItems) {
        optionControllers
            .add(TextEditingController(text: item.answerOption ?? ''));
      }
    } else {
      // Start with 3 empty options by default for new templates
      optionControllers.addAll([
        TextEditingController(),
        TextEditingController(),
        TextEditingController(),
      ]);
    }

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: Container(
                width: 600,
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Theme.of(context).colorScheme.surface,
                ),
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEditing ? 'Edit Template' : 'Create New Template',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFieldWidget(
                      controller: templateNameController,
                      labelText: 'Template Name',
                      hintText: 'Enter template name',
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Options',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              optionControllers.add(TextEditingController());
                            });
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Option'),
                          style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.primaryContainer,
                            foregroundColor: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: optionControllers.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextFieldWidget(
                                    controller: optionControllers[index],
                                    labelText: 'Option ${index + 1}',
                                    hintText: 'Enter option value',
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () {
                                    if (optionControllers.length > 1) {
                                      setState(() {
                                        optionControllers.removeAt(index);
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    ButtonWidget(
                      text: isEditing ? 'Update Template' : 'Create Template',
                      onPressed: () => _saveTemplate(
                        context,
                        templateNameController.text,
                        optionControllers
                            .map((controller) => controller.text)
                            .toList(),
                        existingTemplate,
                        existingItems,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveTemplate(
    BuildContext context,
    String templateName,
    List<String> optionValues,
    AnswerOptionTemplate? existingTemplate,
    List<AnswerOptionTemplateItem>? existingItems,
  ) async {
    if (templateName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Template name is required')),
      );
      return;
    }

    // Filter out empty option values
    final validOptionValues =
        optionValues.where((option) => option.isNotEmpty).toList();

    if (validOptionValues.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one option is required')),
      );
      return;
    }

    final provider =
        Provider.of<OptionTemplateProvider>(context, listen: false);
    bool success = false;
    int? templateId;

    if (existingTemplate != null) {
      // Update existing template
      final updatedTemplate = AnswerOptionTemplate(
        id: existingTemplate.id,
        answerOptionTemplate: templateName,
      );

      success = await provider.updateTemplate(updatedTemplate);

      if (success && existingItems != null) {
        // Handle updating options - this is simplified and might need more logic
        // for proper syncing of existing items with new ones
        for (int i = 0; i < validOptionValues.length; i++) {
          if (i < existingItems.length) {
            // Update existing option
            final updatedItem = AnswerOptionTemplateItem(
              id: existingItems[i].id,
              answerOption: validOptionValues[i],
              answerOptionTemplate: updatedTemplate,
            );
            await provider.updateTemplateItem(updatedItem);
          } else {
            // Create new option
            final newItem = AnswerOptionTemplateItem(
              answerOption: validOptionValues[i],
              answerOptionTemplate: updatedTemplate,
            );
            await provider.createTemplateItem(newItem);
          }
        }

        // Delete any extra options that are no longer needed
        for (int i = validOptionValues.length; i < existingItems.length; i++) {
          await provider.deleteTemplateItem(existingItems[i].id.toString());
        }
      }
    } else {
      // Create new template
      final newTemplate = AnswerOptionTemplate(
        answerOptionTemplate: templateName,
      );

      templateId = await provider.createTemplate(newTemplate);
      success = templateId != null;
      newTemplate.id = templateId;
      if (success) {
        // Create options for the new template
        for (final optionValue in validOptionValues) {
          final newItem = AnswerOptionTemplateItem(
            answerOption: optionValue,
            answerOptionTemplate: newTemplate,
          );
          await provider.createTemplateItem(newItem);
        }
      }
    }

    if (context.mounted) {
      if (success) {
        Navigator.pop(context);
        // Refresh the template list
        provider.fetchAllTemplatesItem();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(existingTemplate != null
                ? 'Template updated'
                : 'Template created'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(existingTemplate != null
                ? 'Failed to update template'
                : 'Failed to create template'),
          ),
        );
      }
    }
  }

  void _showDeleteConfirmation(BuildContext context, int templateId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Template'),
        content: const Text(
            'Are you sure you want to delete this template? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider =
                  Provider.of<OptionTemplateProvider>(context, listen: false);
              final success =
                  await provider.deleteTemplate(templateId.toString());

              if (context.mounted) {
                if (success) {
                  // Refresh the template list
                  provider.fetchAllTemplatesItem();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Template deleted')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to delete template')),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
