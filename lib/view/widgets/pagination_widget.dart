import 'package:material_ui/material_ui.dart';
import 'dart:math' as math;

/// Responsive pagination bar.
///
/// Required: [currentPage] (0-based), [totalPages], [loadPage].
/// Optional: pass [totalItems] + [pageSize] to show "1–10 of 245", and
/// [onPageSizeChanged] to show a rows-per-page selector ([pageSizeOptions]).
class PaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final Function(int) loadPage;
  final int? totalItems;
  final int? pageSize;
  final List<int> pageSizeOptions;
  final ValueChanged<int>? onPageSizeChanged;

  const PaginationWidget({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.loadPage,
    this.totalItems,
    this.pageSize,
    this.pageSizeOptions = const [10, 50, 100],
    this.onPageSizeChanged,
  });

  bool get _hasPrev => currentPage > 0;
  bool get _hasNext => currentPage < totalPages - 1;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.primaryContainer)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final info = _buildInfo(context);
          final sizeSelector = _buildPageSizeSelector(context);

          // Wide: everything on one line.
          if (width >= 640) {
            return Row(
              children: [
                if (info != null) info,
                const Spacer(),
                _buildNavigation(context, maxPageButtons: 7),
                const Spacer(),
                if (sizeSelector != null) sizeSelector,
              ],
            );
          }

          // Narrow: info + size on top, navigation below.
          final compact = width < 340;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (info != null || sizeSelector != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      if (info != null) Flexible(child: info),
                      const Spacer(),
                      if (sizeSelector != null) sizeSelector,
                    ],
                  ),
                ),
              _buildNavigation(
                context,
                maxPageButtons: compact ? 0 : (width < 460 ? 3 : 5),
                showFirstLast: !compact || totalPages > 2,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget? _buildInfo(BuildContext context) {
    if (totalItems == null || pageSize == null) return null;
    final total = totalItems!;
    final start = total == 0 ? 0 : currentPage * pageSize! + 1;
    final end = math.min((currentPage + 1) * pageSize!, total);
    return Text(
      '$start–$end of $total',
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }

  Widget? _buildPageSizeSelector(BuildContext context) {
    if (onPageSizeChanged == null || pageSize == null) return null;
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Rows',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(width: 8),
        Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.primaryContainer),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: pageSize,
              isDense: true,
              borderRadius: BorderRadius.circular(8),
              style: Theme.of(context).textTheme.bodyMedium,
              items: pageSizeOptions
                  .map((s) => DropdownMenuItem(value: s, child: Text('$s')))
                  .toList(),
              onChanged: (value) {
                if (value != null && value != pageSize) {
                  onPageSizeChanged!(value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigation(BuildContext context,
      {required int maxPageButtons, bool showFirstLast = true}) {
    final pages = totalPages <= 0 ? 1 : totalPages;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showFirstLast)
          _navButton(Icons.first_page, 'First page',
              _hasPrev ? () => loadPage(0) : null),
        _navButton(Icons.chevron_left, 'Previous page',
            _hasPrev ? () => loadPage(currentPage - 1) : null),
        if (maxPageButtons == 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('${currentPage + 1} / $pages',
                style: Theme.of(context).textTheme.bodyMedium),
          )
        else
          ..._buildPageNumbers(context, maxPageButtons),
        _navButton(Icons.chevron_right, 'Next page',
            _hasNext ? () => loadPage(currentPage + 1) : null),
        if (showFirstLast)
          _navButton(Icons.last_page, 'Last page',
              _hasNext ? () => loadPage(totalPages - 1) : null),
      ],
    );
  }

  Widget _navButton(IconData icon, String tooltip, VoidCallback? onPressed) {
    return IconButton(
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
    );
  }

  /// Builds a window of page buttons around the current page, always
  /// including first and last with ellipses for gaps.
  List<Widget> _buildPageNumbers(BuildContext context, int maxButtons) {
    if (totalPages <= 1) return [_buildPageButton(0, context)];

    final List<int?> items = []; // null = ellipsis
    if (totalPages <= maxButtons) {
      items.addAll(List.generate(totalPages, (i) => i));
    } else {
      final side = math.max(0, (maxButtons - 3) ~/ 2);
      int start = math.max(1, currentPage - side);
      int end = math.min(totalPages - 2, currentPage + side);
      // keep the window size constant near edges
      final window = math.max(0, maxButtons - 2);
      if (end - start + 1 < window) {
        if (start == 1) {
          end = math.min(totalPages - 2, start + window - 1);
        } else {
          start = math.max(1, end - window + 1);
        }
      }
      items.add(0);
      if (start > 1) items.add(null);
      for (int i = start; i <= end; i++) {
        items.add(i);
      }
      if (end < totalPages - 2) items.add(null);
      items.add(totalPages - 1);
    }

    return items
        .map((p) => p == null
            ? const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Text('…'),
              )
            : _buildPageButton(p, context))
        .toList();
  }

  Widget _buildPageButton(int pageNumber, BuildContext context) {
    final isCurrentPage = pageNumber == currentPage;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: TextButton(
        onPressed: isCurrentPage ? null : () => loadPage(pageNumber),
        style: TextButton.styleFrom(
          backgroundColor:
              isCurrentPage ? colors.primaryContainer : Colors.transparent,
          foregroundColor: colors.onSurfaceVariant,
          disabledForegroundColor: colors.onPrimaryContainer,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          minimumSize: const Size(32, 32),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: TextStyle(
            fontWeight: isCurrentPage ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        child: Text('${pageNumber + 1}'),
      ),
    );
  }
}
