import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/widgets/app_search_field.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';
import 'package:volleyball_finder/core/widgets/inset_group.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';

/// Chọn sân cho kèo; trả về [Court] qua `Navigator.pop`.
class CourtPickerScreen extends StatefulWidget {
  const CourtPickerScreen({super.key, this.selectedId});

  final String? selectedId;

  @override
  State<CourtPickerScreen> createState() => _CourtPickerScreenState();
}

class _CourtPickerScreenState extends State<CourtPickerScreen> {
  final _search = TextEditingController();
  List<Court>? _all;
  bool _failed = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final courts = await getIt<CourtRepository>().getCourts();
      if (mounted) setState(() => _all = courts);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = CourtFilter(query: _query);
    final courts = _all?.where(filter.matches).toList();
    return Scaffold(
      backgroundColor: AppColors.groupedBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(AppIcons.back, color: AppColors.primary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(AppStrings.chooseCourt),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: AppSearchField(
              controller: _search,
              hintText: AppStrings.searchCourtHint,
              onChanged: (q) => setState(() => _query = q),
              onClear: () => setState(() {
                _search.clear();
                _query = '';
              }),
            ),
          ),
          Expanded(
            child: switch ((courts, _failed)) {
              (_, true) => ErrorView(
                message: AppStrings.matchActionError,
                onRetry: _load,
              ),
              (null, _) => const Center(
                child: CupertinoActivityIndicator(radius: 14),
              ),
              (final list?, _) => ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  MediaQuery.paddingOf(context).bottom + 16,
                ),
                children: [
                  if (list.isNotEmpty)
                    InsetGroup(
                      children: [
                        for (final c in list)
                          ListRowTile(
                            title: c.name,
                            value: c.id == widget.selectedId ? '✓' : c.district,
                            onTap: () => Navigator.of(context).pop(c),
                          ),
                      ],
                    ),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}
