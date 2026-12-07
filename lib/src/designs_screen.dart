import 'package:material_ui/material_ui.dart';

import 'printing.dart';
import 'ui.dart';

class DesignsScreen extends StatelessWidget {
  const DesignsScreen({
    super.key,
    required this.files,
    required this.filter,
    required this.onFilter,
    required this.onAdd,
    required this.onUse,
    required this.onAsk,
  });

  final List<PrintDesign> files;
  final PrintService? filter;
  final ValueChanged<PrintService?> onFilter;
  final VoidCallback onAdd;
  final ValueChanged<PrintDesign> onUse;
  final ValueChanged<PrintDesign> onAsk;

  @override
  Widget build(BuildContext context) {
    final featured = filter == PrintService.shirt
        ? PrintDesign.campus
        : PrintDesign.wave;
    final recent = files.where(
      (file) =>
          file != PrintDesign.wave &&
          (filter == null || file.service == filter),
    );

    return PageContent(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your designs',
                    style: type(30, weight: FontWeight.w700, height: 1.11),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Preview files or use them in a quote.',
                    style: type(13, color: quietColor),
                  ),
                ],
              ),
            ),
            CircleIcon(
              Icons.add_rounded,
              size: 43,
              color: plum,
              iconColor: lime,
              label: 'Add a design',
              onPressed: onAdd,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _filterChip('All files', null),
            for (final service in PrintService.values)
              _filterChip(service.filter, service),
          ],
        ),
        const SizedBox(height: 15),
        _FeaturedDesign(design: featured, onAsk: () => onAsk(featured)),
        const SizedBox(height: 17),
        const SectionHeading('Recent files'),
        for (final file in recent)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FileRow(design: file, onTap: () => _preview(context, file)),
          ),
      ],
    );
  }

  Widget _filterChip(String label, PrintService? service) {
    final selected = filter == service;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onFilter(service),
      backgroundColor: Colors.white,
      selectedColor: purple,
      side: BorderSide(color: selected ? purple : borderColor),
      labelStyle: type(
        12,
        weight: FontWeight.w700,
        color: selected ? Colors.white : quietColor,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }

  Future<void> _preview(BuildContext context, PrintDesign design) async {
    final use = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(design.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (design.image != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ProductImage(
                  service: design.service,
                  height: 160,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(design.description),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Use for a quote'),
          ),
        ],
      ),
    );
    if (use == true && context.mounted) onUse(design);
  }
}

class _FeaturedDesign extends StatelessWidget {
  const _FeaturedDesign({required this.design, required this.onAsk});

  final PrintDesign design;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(21),
    child: ColoredBox(
      color: plum,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              ProductImage(service: design.service, height: 184),
              Positioned(
                left: 13,
                top: 13,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: lavender,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    child: Text(
                      design.service == PrintService.model
                          ? '3D model'
                          : 'T-shirt art',
                      style: type(11, weight: FontWeight.w700, color: purple),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  design.name,
                  style: type(21, weight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(design.description, style: type(12, color: lavender)),
                const SizedBox(height: 7),
                LimeButton('Ask about this design', onPressed: onAsk),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
