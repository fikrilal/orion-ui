import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_seed_data.dart';
import 'package:orion_ui_example/examples/transfers/widgets/currency_flag.dart';
import 'package:orion_ui_example/examples/transfers/widgets/wise_surface_card.dart';

/// Wise-inspired full-screen currency picker with pill search bar and open flat
/// Recent + All currencies rows. Pops with the chosen currency code (`String`).
class CurrencyPickerScreen extends StatefulWidget {
  const CurrencyPickerScreen({
    super.key,
    required this.selectedCode,
    required this.recentCodes,
    this.title = 'Select currency',
  });

  final String selectedCode;
  final List<String> recentCodes;
  final String title;

  @override
  State<CurrencyPickerScreen> createState() => _CurrencyPickerScreenState();
}

class _CurrencyPickerScreenState extends State<CurrencyPickerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CurrencySpec> get _filteredAll {
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      return TransfersSeedData.currencies;
    }
    return TransfersSeedData.currencies
        .where(
          (CurrencySpec c) =>
              c.code.toLowerCase().contains(q) ||
              c.name.toLowerCase().contains(q) ||
              c.countryLabel.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  List<CurrencySpec> get _recentSpecs {
    if (_query.trim().isNotEmpty) {
      return const <CurrencySpec>[];
    }
    return widget.recentCodes
        .map(TransfersSeedData.currency)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<CurrencySpec> recents = _recentSpecs;
    final List<CurrencySpec> all = _filteredAll;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    OrionSpacing.space20,
                    OrionSpacing.space12,
                    OrionSpacing.space20,
                    OrionSpacing.space16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      WiseCircleIconButton(
                        icon: Icons.arrow_back_rounded,
                        semanticLabel: 'Back',
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: OrionSpacing.space16),
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 26.0,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: OrionSpacing.space16),
                      OrionTextField(
                        controller: _searchController,
                        type: OrionTextFieldType.search,
                        hint: 'Search currency',
                        prefix: const Icon(Icons.search_rounded, size: 20.0),
                        style: OrionTextFieldStyle(
                          radius: BorderRadius.circular(OrionRadii.radiusPill),
                        ),
                        onChanged: (String value) =>
                            setState(() => _query = value),
                        onCleared: () => setState(() => _query = ''),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      OrionSpacing.space20,
                      OrionSpacing.space4,
                      OrionSpacing.space20,
                      OrionSpacing.space32,
                    ),
                    children: <Widget>[
                      if (recents.isNotEmpty) ...<Widget>[
                        _SectionHeader(label: 'Recent currencies'),
                        for (final CurrencySpec spec in recents)
                          _CurrencyRow(
                            spec: spec,
                            selected: spec.code == widget.selectedCode,
                            onTap: () => Navigator.of(context).pop(spec.code),
                          ),
                        const SizedBox(height: OrionSpacing.space20),
                      ],
                      _SectionHeader(
                        label: _query.trim().isEmpty
                            ? 'All currencies'
                            : 'Matching currencies',
                      ),
                      if (all.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: OrionSpacing.space32,
                          ),
                          child: Center(
                            child: Text(
                              'No currencies match "$_query"',
                              style: TextStyle(
                                fontSize: 14.0,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                      else
                        for (final CurrencySpec spec in all)
                          _CurrencyRow(
                            spec: spec,
                            selected: spec.code == widget.selectedCode,
                            onTap: () => Navigator.of(context).pop(spec.code),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 13.0,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: OrionSpacing.space8),
        Divider(height: 1.0, thickness: 1.0, color: scheme.outlineVariant),
      ],
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final CurrencySpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return OrionPressable(
      onTap: onTap,
      pressedScale: 0.99,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14.0),
        child: Row(
          children: <Widget>[
            CurrencyFlag(code: spec.code, size: 38.0),
            const SizedBox(width: 14.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    spec.code,
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    spec.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.0,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: OrionSpacing.space12),
            Icon(
              selected ? Icons.check_rounded : Icons.chevron_right_rounded,
              size: 20.0,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
