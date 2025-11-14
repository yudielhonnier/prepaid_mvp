import 'package:flutter/material.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';
import 'package:prepaid/l10n/l10n.dart';

class InfoPlutoGrid<T> extends StatefulWidget {
  const InfoPlutoGrid({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowDoubleTap,
    this.bottonDescription,
    this.onLoaded,
  });
  final Function(PlutoGridOnRowDoubleTapEvent)? onRowDoubleTap;
  final List<PlutoColumn> columns;
  final List<PlutoRow> rows;
  final void Function(PlutoGridOnLoadedEvent)? onLoaded;
  final Widget? bottonDescription;

  @override
  State<InfoPlutoGrid<T>> createState() => _InfoPlutoGridState<T>();
}

class _InfoPlutoGridState<T> extends State<InfoPlutoGrid<T>> {
  late PlutoGridOnLoadedEvent controller;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PlutoGrid(
              key: Key(DateTime.now().toString()),
              onRowDoubleTap: widget.onRowDoubleTap,
              onLoaded: (e) {
                e.stateManager.setShowColumnFilter(true);
                controller = e;
                widget.onLoaded?.call(e);
              },
              configuration: PlutoGridConfiguration(
                style: PlutoGridStyleConfig(
                  cellColorInEditState:
                      Theme.of(context).scaffoldBackgroundColor,
                  cellColorInReadOnlyState:
                      Theme.of(context).scaffoldBackgroundColor,
                  activatedColor:
                      Theme.of(context).primaryColor.withOpacity(0.5),
                  activatedBorderColor: Theme.of(context).primaryColor,
                  evenRowColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  gridBackgroundColor:
                      Theme.of(context).scaffoldBackgroundColor,
                  rowColor: Theme.of(context).scaffoldBackgroundColor,
                  cellTextStyle: Theme.of(context).textTheme.labelLarge!,
                  columnTextStyle: Theme.of(context).textTheme.titleSmall!,
                  iconColor: Theme.of(context).iconTheme.color!,
                  menuBackgroundColor:
                      Theme.of(context).scaffoldBackgroundColor,
                ),
                localeText: const PlutoGridLocaleText.spanish(),
              ),
              columns: widget.columns,
              rows: widget.rows,
              mode: PlutoGridMode.readOnly,
              noRowsWidget: const NoItemsFound(),
              createFooter: (stateManager) {
                stateManager.setPageSize(100);
                return PlutoPagination(stateManager);
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (widget.bottonDescription != null)
                Expanded(child: widget.bottonDescription!),
            ],
          ),
        ],
      ),
    );
  }
}

class NoItemsFound extends StatelessWidget {
  const NoItemsFound({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.search_off,
            size: 100,
          ),
          Text(l10n.thereAreNoItemsToShow),
        ],
      ),
    );
  }
}
