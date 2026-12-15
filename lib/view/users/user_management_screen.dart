import 'package:material_ui/material_ui.dart';

import 'participant_widget.dart';
import 'person_widget.dart';
import 'response_widget.dart';

class UserManagementScreen extends StatelessWidget {
  static const String routeName = '/answers';
  const UserManagementScreen({super.key});

  /// Below this width the three panels switch to a tabbed layout.
  static const double _wideBreakpoint = 1100;

  @override
  Widget build(BuildContext context) {
    const screens = <Widget>[
      PersonWidget(),
      ParticipantWidget(),
      ResponseWidget(),
    ];

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final colors = Theme.of(context).colorScheme;

          Widget panel(Widget child, EdgeInsets margin) => Container(
                margin: margin,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.primaryContainer),
                ),
                child: child,
              );

          if (constraints.maxWidth >= _wideBreakpoint) {
            return Row(
              children: [
                for (final screen in screens)
                  Expanded(
                    child: panel(
                        screen, const EdgeInsets.all(16).copyWith(right: 0)),
                  ),
                const SizedBox(width: 16),
              ],
            );
          }

          final margin = constraints.maxWidth < 600 ? 8.0 : 16.0;
          return DefaultTabController(
            length: screens.length,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(icon: Icon(Icons.people_outline), text: 'People'),
                    Tab(icon: Icon(Icons.badge_outlined), text: 'Participants'),
                    Tab(icon: Icon(Icons.assignment_outlined), text: 'Surveys'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      for (final screen in screens)
                        _KeepAlive(
                            child: panel(screen, EdgeInsets.all(margin))),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Keeps tab content (search text, current page) alive when switching tabs.
class _KeepAlive extends StatefulWidget {
  final Widget child;
  const _KeepAlive({required this.child});

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
