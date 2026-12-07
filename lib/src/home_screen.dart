import 'package:material_ui/material_ui.dart';

import 'printing.dart';
import 'ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onPrint,
    required this.onOrder,
    required this.onDesign,
  });

  final ValueChanged<PrintService> onPrint;
  final VoidCallback onOrder;
  final VoidCallback onDesign;

  @override
  Widget build(BuildContext context) => PageContent(
    children: [
      const _HomeHeader(),
      const SizedBox(height: 18),
      const _WelcomeBanner(),
      const SizedBox(height: 20),
      const SectionHeading('Choose a service'),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _ServiceCard(
              service: PrintService.model,
              onTap: () => onPrint(PrintService.model),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _ServiceCard(
              service: PrintService.shirt,
              onTap: () => onPrint(PrintService.shirt),
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
      const SectionHeading('Active order'),
      _ActiveOrder(onTap: onOrder),
      const SizedBox(height: 20),
      const SectionHeading('Ready-made designs'),
      _ReadyMade(onTap: onDesign),
    ],
  );
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const BrandMark(),
      const SizedBox(width: 9),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MMR Printing', style: type(15, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 12,
                  color: quietColor,
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    'Apokon, Tagum City',
                    style: type(11, color: quietColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: lavender,
        ),
        child: Text(
          'MA',
          style: type(11, weight: FontWeight.w700, color: purple),
        ),
      ),
    ],
  );
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: ColoredBox(
      color: plum,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _BannerRings())),
          Positioned(
            top: 50,
            right: 14,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF493678),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.view_in_ar_outlined,
                color: lime,
                size: 28,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 75, 22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hi, Michael!',
                    style: type(12, weight: FontWeight.w700, color: lime),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'What will you\nprint today?',
                    style: type(
                      29,
                      weight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Custom prints made in Tagum.',
                    style: type(12, color: lavender),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _BannerRings extends CustomPainter {
  const _BannerRings();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width - 42, 78);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF6A588E);
    for (final radius in const [32.0, 52.0, 70.0]) {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_BannerRings oldDelegate) => false;
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onTap});

  final PrintService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CardSurface(
    onTap: onTap,
    radius: 19,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ProductImage(service: service, height: 90),
            const Positioned(
              top: 10,
              right: 10,
              child: CircleIcon(
                Icons.north_east_rounded,
                size: 29,
                color: Colors.white,
                iconColor: inkColor,
                iconSize: 16,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(service.label, style: type(14, weight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(service.description, style: type(12, color: quietColor)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ActiveOrder extends StatelessWidget {
  const _ActiveOrder({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CardSurface(
    onTap: onTap,
    radius: 17,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        children: [
          const CircleIcon(Icons.shopping_bag_outlined),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Campus tee', style: type(14, weight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(
                  'MMR-0241 · T-shirt printing',
                  style: type(11, color: quietColor),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          DecoratedBox(
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              child: Text(
                'Proof ready',
                style: type(10, weight: FontWeight.w700, color: purple),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_rounded, size: 15, color: purple),
        ],
      ),
    ),
  );
}

class _ReadyMade extends StatelessWidget {
  const _ReadyMade({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CardSurface(
    onTap: onTap,
    radius: 14,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
      child: Row(
        children: [
          SizedBox(
            width: 49,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: const ProductImage(
                service: PrintService.model,
                height: 42,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Wave desk organizer',
                  style: type(13, weight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text('3D printed · Violet', style: type(11, color: quietColor)),
              ],
            ),
          ),
          Text(
            '₱249',
            style: type(13, weight: FontWeight.w700, color: purple),
          ),
        ],
      ),
    ),
  );
}
