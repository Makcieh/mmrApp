enum PrintService {
  model(
    '3D Printing',
    'Models & parts',
    'STL or 3MF',
    '3D models',
    'assets/images/wave-organizer.png',
  ),
  shirt(
    'T-shirt Printing',
    'Custom apparel',
    'PNG or PDF',
    'T-shirt art',
    'assets/images/campus-tee.png',
  );

  const PrintService(
    this.label,
    this.description,
    this.formats,
    this.filter,
    this.image,
  );

  final String label;
  final String description;
  final String formats;
  final String filter;
  final String image;

  static PrintService? fromExtension(String extension) => switch (extension) {
    'stl' || '3mf' => model,
    'png' || 'pdf' => shirt,
    _ => null,
  };
}

class PrintDesign {
  const PrintDesign({
    required this.name,
    required this.format,
    required this.details,
    required this.service,
    this.image,
  });

  final String name;
  final String format;
  final String details;
  final PrintService service;
  final String? image;

  String get description => '$format · $details';

  static const wave = PrintDesign(
    name: 'Wave desk organizer',
    format: 'STL',
    details: '120 × 66 × 54 mm',
    service: PrintService.model,
    image: 'assets/images/wave-organizer.png',
  );

  static const campus = PrintDesign(
    name: 'Campus tee artwork',
    format: 'PNG',
    details: 'Saved yesterday',
    service: PrintService.shirt,
    image: 'assets/images/campus-tee.png',
  );

  static const keycap = PrintDesign(
    name: 'Keycap prototype',
    format: '3MF',
    details: 'Saved 4 days ago',
    service: PrintService.model,
  );
}
