import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/theme/app_theme.dart';
import 'package:ruscfit_super_admin/widgets/admin_table_view.dart';

void main() {
  testWidgets('AdminTableCard renders folder tabs, search, status pill, checkboxes, and overflow menu', (tester) async {
    String selectedTab = 'all';
    bool rowSelected = false;
    String? lastMenuAction;
    final searchController = TextEditingController();
    addTearDown(searchController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildTheme(),
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: AdminTableCard(
                  tabs: const [
                    AdminFolderTabItem(
                      key: 'all',
                      label: 'All orders',
                      icon: Icons.format_list_bulleted_rounded,
                      count: 73,
                    ),
                    AdminFolderTabItem(
                      key: 'active',
                      label: 'Active',
                      icon: Icons.timeline_rounded,
                      count: 21,
                    ),
                  ],
                  selectedTabKey: selectedTab,
                  onTabSelected: (key) => setState(() => selectedTab = key),
                  searchController: searchController,
                  searchHint: 'Filter sales orders',
                  hasActiveFilters: searchController.text.isNotEmpty,
                  onClearFilters: () => setState(() => searchController.clear()),
                  actions: [
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('New sales order'),
                      style: AppTheme.pillPrimaryButtonStyle(),
                    ),
                  ],
                  child: buildAdminStyledDataTable(
                    context: context,
                    showCheckboxColumn: true,
                    columns: const [
                      DataColumn(
                        label: AdminTableHeaderText('Order #', showSortArrow: true),
                      ),
                      DataColumn(label: AdminTableHeaderText('Status')),
                      DataColumn(label: Text('')),
                    ],
                    rows: [
                      DataRow(
                        selected: rowSelected,
                        onSelectChanged: (val) =>
                            setState(() => rowSelected = val ?? false),
                        cells: [
                          const DataCell(Text('#SO-00003')),
                          const DataCell(
                            AdminStatusPill(
                              label: 'FULFILLED',
                              color: AppTheme.success,
                            ),
                          ),
                          DataCell(
                            AdminRowOverflowMenu(
                              onSelected: (v) =>
                                  setState(() => lastMenuAction = v),
                              items: const [
                                AdminRowActionItem(
                                  value: 'view',
                                  label: 'View Details',
                                  icon: Icons.visibility_outlined,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All orders'), findsOneWidget);
    expect(find.text('73'), findsOneWidget);
    expect(find.text('21'), findsOneWidget);
    expect(find.text('FULFILLED'), findsOneWidget);
    expect(find.text('New sales order'), findsOneWidget);

    // Switch folder tab
    await tester.tap(find.text('Active'));
    await tester.pumpAndSettle();
    expect(selectedTab, 'active');

    // Toggle row checkbox
    await tester.tap(find.byType(Checkbox).last);
    await tester.pumpAndSettle();
    expect(rowSelected, isTrue);

    // Trigger overflow menu action
    await tester.tap(find.byTooltip('Row actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Details'));
    await tester.pumpAndSettle();
    expect(lastMenuAction, 'view');
    expect(tester.takeException(), isNull);
  });
}
