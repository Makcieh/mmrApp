import 'package:material_ui/material_ui.dart';

import 'printing.dart';

const pageColor = Color(0xFFF7F6F2);
const inkColor = Color(0xFF201937);
const quietColor = Color(0xFF656070);
const purple = Color(0xFF502EA3);
const plum = Color(0xFF28194A);
const lavender = Color(0xFFEBE3FD);
const borderColor = Color(0xFFE8E2EF);
const lime = Color(0xFFE6F88D);

TextStyle type(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = inkColor,
  double height = 1.3,
}) => TextStyle(
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation('wght', weight.value.toDouble())],
  color: color,
  height: height,
);

class PageContent extends StatelessWidget {
  const PageContent({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(label, style: type(19, weight: FontWeight.w700)),
  );
}

class CircleIcon extends StatelessWidget {
  const CircleIcon(
    this.icon, {
    super.key,
    this.size = 40,
    this.color = lavender,
    this.iconColor = purple,
    this.iconSize = 19,
    this.label,
    this.onPressed,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color color;
  final Color iconColor;
  final String? label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon, size: iconSize, color: iconColor);
    if (onPressed == null) {
      return SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          child: glyph,
        ),
      );
    }
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: glyph,
      style: IconButton.styleFrom(
        backgroundColor: color,
        minimumSize: Size.square(size),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: const BoxDecoration(shape: BoxShape.circle, color: plum),
    child: Text(
      'M',
      style: type(12, weight: FontWeight.w700, color: lime),
    ),
  );
}

class CardSurface extends StatelessWidget {
  const CardSurface({
    super.key,
    required this.child,
    this.onTap,
    this.color = Colors.white,
    this.outline = borderColor,
    this.radius = 16,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color outline;
  final double radius;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: outline),
    ),
    clipBehavior: Clip.antiAlias,
    child: onTap == null ? child : InkWell(onTap: onTap, child: child),
  );
}

class LimeButton extends StatelessWidget {
  const LimeButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      backgroundColor: lime,
      foregroundColor: inkColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: type(15, weight: FontWeight.w700)),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.arrow_forward_rounded, size: 20),
      ],
    ),
  );
}

class FileRow extends StatelessWidget {
  const FileRow({
    super.key,
    required this.design,
    required this.onTap,
    this.selected = false,
  });

  final PrintDesign design;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => CardSurface(
    onTap: onTap,
    radius: 14,
    color: selected ? lavender : Colors.white,
    outline: selected ? purple : borderColor,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          const CircleIcon(Icons.description_outlined),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(design.name, style: type(14, weight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(design.description, style: type(11, color: quietColor)),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle_outline : Icons.north_east_rounded,
            color: purple,
            size: 17,
          ),
        ],
      ),
    ),
  );
}

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.service,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final PrintService service;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: switch (service) {
      PrintService.model => const Color(0xFFE7DFFE),
      PrintService.shirt => const Color(0xFFEAF7BC),
    },
    child: Image.asset(
      service.image,
      width: double.infinity,
      height: height,
      alignment: alignment,
      fit: fit,
      excludeFromSemantics: true,
    ),
  );
}
