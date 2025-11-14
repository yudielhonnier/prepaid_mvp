import 'package:flutter/material.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:responsive_builder/responsive_builder.dart';

class LoadingTableWidget extends StatelessWidget {
  const LoadingTableWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PlutoLoading(
      backgroundColor: Colors.transparent,
      indicatorColor: Colors.blue,
      text: l10n.loading,
    );
  }
}

class TableWidget extends StatelessWidget {
  const TableWidget({
    super.key,
    required this.columns,
    required this.rows,
    this.createHeader,
    this.createFooter,
    this.onChanged,
    this.onLoaded,
  });

  final List<MyPlutoColumn> columns;
  final List<PlutoRow> rows;
  final Widget Function(PlutoGridStateManager)? createHeader;
  final Widget Function(PlutoGridStateManager)? createFooter;
  final void Function(PlutoGridOnChangedEvent)? onChanged;
  final void Function(PlutoGridOnLoadedEvent)? onLoaded;

  @override
  Widget build(BuildContext context) {
    final lightTheme = Theme.of(context).brightness == Brightness.light;
    final l10n = context.l10n;
    return PlutoGrid(
      columns: columns,
      rows: rows,
      noRowsWidget: Center(
        child: Text(l10n.noItemsToDisplay),
      ),
      createHeader: createHeader,
      createFooter: createFooter,
      onChanged: onChanged,
      onLoaded: onLoaded,
      configuration: PlutoGridConfiguration(
        style: lightTheme
            ? const PlutoGridStyleConfig()
            : const PlutoGridStyleConfig.dark(),
        columnSize: PlutoGridColumnSizeConfig(
          autoSizeMode: getValueForScreenType(
            context: context,
            mobile: PlutoAutoSizeMode.none,
            tablet: PlutoAutoSizeMode.none,
            desktop: PlutoAutoSizeMode.scale,
          ),
        ),
      ),
    );
  }
}

class MyPlutoColumn extends PlutoColumn {
  MyPlutoColumn({
    required super.title,
    required super.field,
    required super.type,
    super.enableSorting = false,
    super.width,
    super.renderer,
    super.sort,
  }) : super(
          enableColumnDrag: false,
          enableEditingMode: false,
          enableFilterMenuItem: false,
          enableContextMenu: false,
          enableDropToResize: false,
          enableHideColumnMenuItem: false,
          enableSetColumnsMenuItem: false,
          // enableSorting: false,
        );
}
