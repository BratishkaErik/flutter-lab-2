import 'package:material_ui/material_ui.dart';

class RegionFilterRow extends StatelessWidget {
  const RegionFilterRow({
    super.key,
    required this.selectedRegion,
    required this.onSelected,
  });

  static const regions = <String>[
    'Asia',
    'Europe',
    'Americas',
    'Africa',
    'Oceania',
  ];

  final String? selectedRegion;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: selectedRegion == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final region in regions)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(region),
                selected: selectedRegion == region,
                onSelected: (_) => onSelected(region),
              ),
            ),
        ],
      ),
    );
  }
}
