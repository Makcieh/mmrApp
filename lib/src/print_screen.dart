import 'package:material_ui/material_ui.dart';

import 'printing.dart';
import 'ui.dart';

enum _PrintStep {
  service('Service'),
  design('Design'),
  quote('Quote');

  const _PrintStep(this.label);
  final String label;
}

class PrintScreen extends StatefulWidget {
  const PrintScreen({
    super.key,
    required this.initialService,
    required this.initialDesign,
    required this.files,
    required this.onClose,
    required this.onMessage,
    required this.onPickFile,
  });

  final PrintService initialService;
  final PrintDesign? initialDesign;
  final List<PrintDesign> files;
  final VoidCallback onClose;
  final ValueChanged<String> onMessage;
  final Future<PrintDesign?> Function(PrintService) onPickFile;

  @override
  State<PrintScreen> createState() => _PrintScreenState();
}

class _PrintScreenState extends State<PrintScreen> {
  late PrintService _service = widget.initialService;
  late PrintDesign? _design = widget.initialDesign;
  late _PrintStep _step = _design == null
      ? _PrintStep.service
      : _PrintStep.quote;
  int _quantity = 1;

  void _goTo(_PrintStep step) => setState(() => _step = step);

  void _back() {
    if (_step == _PrintStep.service) {
      widget.onClose();
    } else {
      _goTo(_PrintStep.values[_step.index - 1]);
    }
  }

  void _selectService(PrintService service) {
    if (service == _service) return;
    setState(() {
      _service = service;
      _design = null;
      _quantity = 1;
    });
  }

  Future<void> _pickFile() async {
    final service = _service;
    final file = await widget.onPickFile(service);
    if (!mounted || file == null || _service != service) return;
    setState(() => _design = file);
  }

  @override
  Widget build(BuildContext context) => PageContent(
    key: ValueKey(_step),
    children: [
      Row(
        children: [
          CircleIcon(
            Icons.arrow_back_rounded,
            label: 'Go back',
            onPressed: _back,
            color: const Color(0xFFF3EEFB),
          ),
          const SizedBox(width: 12),
          Text('New print', style: type(17, weight: FontWeight.w700)),
        ],
      ),
      const SizedBox(height: 18),
      _Progress(current: _step),
      const SizedBox(height: 21),
      ...switch (_step) {
        _PrintStep.service => _serviceStep(),
        _PrintStep.design => _designStep(),
        _PrintStep.quote => _quoteStep(),
      },
    ],
  );

  List<Widget> _serviceStep() => [
    const _StepHeading(
      'What are you\nprinting?',
      'Choose a service to see the files and details we need for your quote.',
    ),
    const SizedBox(height: 18),
    for (final service in PrintService.values) ...[
      _ServiceOption(
        service: service,
        selected: service == _service,
        onTap: () => _selectService(service),
      ),
      const SizedBox(height: 10),
    ],
    const SizedBox(height: 8),
    CardSurface(
      color: lavender,
      outline: lavender,
      onTap: () => widget.onMessage(
        'Hi! I need help preparing a file for ${_service.label}.',
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            const CircleIcon(
              Icons.chat_bubble_outline_rounded,
              color: Colors.white,
              size: 37,
              iconSize: 17,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Need design help?',
                    style: type(13, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Ask us what will work for your print.',
                    style: type(11, color: quietColor),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: purple, size: 18),
          ],
        ),
      ),
    ),
    const SizedBox(height: 18),
    LimeButton(
      'Choose a saved design',
      onPressed: () => _goTo(_PrintStep.design),
    ),
    const SizedBox(height: 9),
    const _ReviewNote(),
  ];

  List<Widget> _designStep() => [
    _StepHeading(
      'Choose a design',
      'Select a saved file or add a new one. Accepted files: ${_service.formats}.',
    ),
    const SizedBox(height: 18),
    for (final file in widget.files.where((file) => file.service == _service))
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: FileRow(
          design: file,
          selected: _design == file,
          onTap: () => setState(() => _design = file),
        ),
      ),
    OutlinedButton.icon(
      onPressed: _pickFile,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add a file'),
    ),
    const SizedBox(height: 12),
    LimeButton(
      'Continue',
      onPressed: _design == null ? null : () => _goTo(_PrintStep.quote),
    ),
  ];

  List<Widget> _quoteStep() {
    final design = _design!;
    return [
      const _StepHeading(
        'Review your quote request',
        'Check your design and quantity before opening a message.',
      ),
      const SizedBox(height: 18),
      FileRow(design: design, onTap: () => _goTo(_PrintStep.design)),
      const SizedBox(height: 12),
      CardSurface(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Quantity',
                  style: type(15, weight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Decrease quantity',
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Text('$_quantity', style: type(15)),
              IconButton(
                tooltip: 'Increase quantity',
                onPressed: () => setState(() => _quantity++),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 18),
      LimeButton(
        'Draft quote message',
        onPressed: () => widget.onMessage(
          'Hi! Can I get a quote for $_quantity × ${design.name} (${_service.label}, ${design.format})?',
        ),
      ),
      const SizedBox(height: 9),
      const _ReviewNote(),
    ];
  }
}

class _StepHeading extends StatelessWidget {
  const _StepHeading(this.title, this.description);

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: type(31, weight: FontWeight.w700, height: 1.14)),
      const SizedBox(height: 8),
      Text(description, style: type(14, color: quietColor, height: 1.4)),
    ],
  );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.current});

  final _PrintStep current;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final step in _PrintStep.values) ...[
        if (step != _PrintStep.service) const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: step.index <= current.index
                      ? purple
                      : const Color(0xFFE4D9F3),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                step.label,
                style: type(
                  11,
                  weight: FontWeight.w700,
                  color: step == current ? purple : quietColor,
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

class _ServiceOption extends StatelessWidget {
  const _ServiceOption({
    required this.service,
    required this.selected,
    required this.onTap,
  });

  final PrintService service;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: selected,
    inMutuallyExclusiveGroup: true,
    child: CardSurface(
      onTap: onTap,
      color: selected ? const Color(0xFFF0E9FC) : Colors.white,
      outline: selected ? purple : borderColor,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ProductImage(
                  service: service,
                  height: 62,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.label, style: type(16, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    '${service.formats} · ${service.description}',
                    style: type(11, color: quietColor),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? purple : const Color(0xFFAD99D5),
              size: 23,
            ),
          ],
        ),
      ),
    ),
  );
}

class _ReviewNote extends StatelessWidget {
  const _ReviewNote();

  @override
  Widget build(BuildContext context) => Text(
    'We confirm price and turnaround after review.',
    textAlign: TextAlign.center,
    style: type(11, color: quietColor),
  );
}
