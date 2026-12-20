import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Descriptor for a folder-style tab above [AdminTableCard].
class AdminFolderTabItem {
  final String key;
  final String label;
  final IconData icon;
  final int? count;

  const AdminFolderTabItem({
    required this.key,
    required this.label,
    required this.icon,
    this.count,
  });
}

/// Connected folder-tab strip matching the rounded top sheet tab design.
class AdminFolderTabStrip extends StatelessWidget {
  final List<AdminFolderTabItem> tabs;
  final String selectedKey;
  final ValueChanged<String> onSelected;

  const AdminFolderTabStrip({
    super.key,
    required this.tabs,
    required this.selectedKey,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: tabs.map((tab) {
          final isSelected = tab.key == selectedKey;
          return Padding(
            padding: const EdgeInsets.only(right: 4),
            child: InkWell(
              onTap: () => onSelected(tab.key),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: isSelected ? 12 : 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.surface
                      : AppTheme.tabInactiveBg,
                  border: Border(
                    top: const BorderSide(color: AppTheme.border),
                    left: const BorderSide(color: AppTheme.border),
                    right: const BorderSide(color: AppTheme.border),
                    bottom: isSelected
                        ? BorderSide.none
                        : const BorderSide(color: AppTheme.border),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab.icon,
                      size: 16,
                      color: isSelected
                          ? AppTheme.primary
                          : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                      ),
                    ),
                    if (tab.count != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.border,
                          borderRadius:
                              BorderRadius.circular(AppTheme.pillRadius),
                        ),
                        child: Text(
                          '${tab.count}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Unified folder-tabbed table card with pill filter bar, pill action buttons,
/// and consistent `DataTable` / responsive card body container.
class AdminTableCard extends StatelessWidget {
  final List<AdminFolderTabItem> tabs;
  final String? selectedTabKey;
  final ValueChanged<String>? onTabSelected;

  final TextEditingController? searchController;
  final String searchHint;
  final String searchQuery;
  final List<Widget> extraFilterControls;
  final List<Widget> actions;
  final VoidCallback? onClearFilters;
  final bool hasActiveFilters;
  final Widget child;

  const AdminTableCard({
    super.key,
    this.tabs = const [],
    this.selectedTabKey,
    this.onTabSelected,
    this.searchController,
    this.searchHint = 'Filter records...',
    this.searchQuery = '',
    this.extraFilterControls = const [],
    this.actions = const [],
    this.onClearFilters,
    this.hasActiveFilters = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final hasTabs = tabs.isNotEmpty && selectedTabKey != null;
    final firstSelected = hasTabs && tabs.first.key == selectedTabKey;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasTabs)
          AdminFolderTabStrip(
            tabs: tabs,
            selectedKey: selectedTabKey!,
            onSelected: onTabSelected ?? (_) {},
          ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(firstSelected ? 0 : AppTheme.cardRadius),
              topRight: const Radius.circular(AppTheme.cardRadius),
              bottomLeft: const Radius.circular(AppTheme.cardRadius),
              bottomRight: const Radius.circular(AppTheme.cardRadius),
            ),
            border: Border.all(color: AppTheme.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (searchController != null ||
                  extraFilterControls.isNotEmpty ||
                  actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: _buildToolbar(),
                ),
              child,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToolbar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 760;
        final searchField = searchController != null
            ? Container(
                width: isCompact ? constraints.maxWidth : 280,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.pillRadius),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.filter_alt_outlined,
                      size: 16,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: searchHint,
                          hintStyle: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textMuted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    if (hasActiveFilters && onClearFilters != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: IconButton(
                          tooltip: 'Reset filters',
                          onPressed: onClearFilters,
                          icon: const Icon(Icons.close_rounded, size: 15),
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.tabInactiveBg,
                            foregroundColor: AppTheme.textPrimary,
                            minimumSize: const Size(28, 28),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 10),
                  ],
                ),
              )
            : null;

        final leftGroup = Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ?searchField,
            ...extraFilterControls,
          ],
        );

        final rightGroup = Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: actions,
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (searchField != null || extraFilterControls.isNotEmpty) ...[
                leftGroup,
                if (actions.isNotEmpty) const SizedBox(height: 10),
              ],
              if (actions.isNotEmpty) rightGroup,
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: leftGroup),
            if (actions.isNotEmpty) ...[
              const SizedBox(width: 12),
              rightGroup,
            ],
          ],
        );
      },
    );
  }
}

/// Header label for `DataColumn` matching the compact tinted table header strip.
class AdminTableHeaderText extends StatelessWidget {
  final String label;
  final bool showSortArrow;
  final bool ascending;

  const AdminTableHeaderText(
    this.label, {
    super.key,
    this.showSortArrow = false,
    this.ascending = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        if (showSortArrow) ...[
          const SizedBox(width: 4),
          Icon(
            ascending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 13,
            color: AppTheme.primary,
          ),
        ],
      ],
    );
  }
}

/// Shared clean styling helper for Flutter `DataTable` inside [AdminTableCard].
Widget buildAdminStyledDataTable({
  required BuildContext context,
  required List<DataColumn> columns,
  required List<DataRow> rows,
  bool showCheckboxColumn = false,
  double minWidth = 0,
  double horizontalMargin = 16,
  double columnSpacing = 18,
  double rowHeight = 56,
}) {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth),
      child: Theme(
        data: Theme.of(context).copyWith(
          checkboxTheme: CheckboxThemeData(
            fillColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppTheme.primary;
              }
              return Colors.transparent;
            }),
            side: const BorderSide(color: AppTheme.border, width: 1.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          dividerTheme: const DividerThemeData(
            color: AppTheme.divider,
            thickness: 1,
          ),
        ),
        child: DataTable(
          showCheckboxColumn: showCheckboxColumn,
          checkboxHorizontalMargin: 12,
          headingRowHeight: 44,
          dataRowMinHeight: rowHeight,
          dataRowMaxHeight: rowHeight + 6,
          horizontalMargin: horizontalMargin,
          columnSpacing: columnSpacing,
          dividerThickness: 0.8,
          headingRowColor: WidgetStateProperty.all(AppTheme.tableHeaderBg),
          dataRowColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppTheme.primary.withValues(alpha: 0.04);
            }
            return null;
          }),
          columns: columns,
          rows: rows,
        ),
      ),
    ),
  );
}

/// Capsule status pill with leading colored dot (`• LABEL`).
class AdminStatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const AdminStatusPill({
    super.key,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.pillRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Entry for [AdminRowOverflowMenu].
class AdminRowActionItem {
  final String value;
  final String label;
  final IconData icon;
  final Color? color;

  const AdminRowActionItem({
    required this.value,
    required this.label,
    required this.icon,
    this.color,
  });
}

/// Trailing `...` overflow menu button for clean, uncluttered table rows.
class AdminRowOverflowMenu extends StatelessWidget {
  final List<AdminRowActionItem> items;
  final ValueChanged<String> onSelected;
  final String tooltip;

  const AdminRowOverflowMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.tooltip = 'Row actions',
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: tooltip,
      onSelected: onSelected,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        side: const BorderSide(color: AppTheme.border),
      ),
      color: AppTheme.surface,
      elevation: 4,
      icon: const Icon(
        Icons.more_horiz_rounded,
        size: 20,
        color: AppTheme.textSecondary,
      ),
      itemBuilder: (context) {
        return items.map((item) {
          final color = item.color ?? AppTheme.textPrimary;
          return PopupMenuItem<String>(
            value: item.value,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, size: 17, color: color),
                const SizedBox(width: 10),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}
