import 'package:flutter_ring_carousel/flutter_ring_carousel.dart';
import 'package:material_ui/material_ui.dart';

const _photoIds = <String>[
  '1494790108377-be9c29b29330',
  '1500648767791-00dcc994a43e',
  '1438761681033-6461ffad8d80',
  '1507003211169-0a1dd7228f2d',
  '1534528741775-53994a69daeb',
  '1531746020798-e6953c6e8e04',
  '1544005313-94ddf0286df2',
  '1472099645785-5658abf4ff4e',
  '1517841905240-472988babdf9',
  '1506794778202-cad84cf45f1d',
  '1519085360753-af0119f7cbe7',
  '1524504388940-b1c1722653e1',
  '1488426862026-3ee34a7d66df',
  '1463453091185-61582044d556',
  '1529626455594-4ff0802cfb7e',
  '1535713875002-d1d0cf377fde',
  '1492562080023-ab3db95bfbce',
  '1521119989659-a83eee488004',
  '1500917293891-ef795e70e1f6',
  '1508214751196-bcfd4ca60f91',
];

String _url(int i) =>
    'https://images.unsplash.com/photo-${_photoIds[i % _photoIds.length]}'
    '?w=360&q=70';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  final _controller = RingCarouselController();
  double _count = 44;
  double _radiusFactor = 0.5;
  double _pitch = 0.22;
  double _perspective = 0.0009;
  double _autoSpeed = 0.15;
  RingOrientation _orientation = RingOrientation.radial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final itemW = (size.width * 0.1).clamp(64.0, 170.0);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF9684B), Color(0xFFFCE3D2), Color(0xFFFBF8F3)],
            stops: [0, 0.35, 0.7],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: RingCarousel(
                controller: _controller,
                itemCount: _count.round(),
                itemSize: Size(itemW, itemW * 1.35),
                radius: size.width * _radiusFactor,
                pitch: _pitch,
                perspective: _perspective,
                orientation: _orientation,
                autoRotateSpeed: _autoSpeed,
                alignment: const Alignment(0, 0.5),
                itemEffect: (s) => RingItemEffect(
                  opacity: Curves.easeIn.transform(
                    ((s.depth - 0.15) / 0.6).clamp(0.0, 1.0),
                  ),
                ),
                center: const _Hero(),
                itemBuilder: (context, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Image.network(
                    _url(i),
                    fit: BoxFit.cover,
                    cacheWidth: 360,
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: Color(0xFFDDC9BB)),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: _Panel(
                children: [
                  _slider('items', _count, 8, 60, (v) => _count = v),
                  _slider(
                    'radius',
                    _radiusFactor,
                    0.2,
                    0.6,
                    (v) => _radiusFactor = v,
                  ),
                  _slider('pitch', _pitch, -0.8, 0.8, (v) => _pitch = v),
                  _slider(
                    'perspective',
                    _perspective,
                    0,
                    0.002,
                    (v) => _perspective = v,
                  ),
                  _slider('auto spin', _autoSpeed, 0, 1, (v) => _autoSpeed = v),
                  SegmentedButton<RingOrientation>(
                    segments: [
                      for (final o in RingOrientation.values)
                        ButtonSegment(value: o, label: Text(o.name)),
                    ],
                    selected: {_orientation},
                    onSelectionChanged: (s) =>
                        setState(() => _orientation = s.first),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    void Function(double) set,
  ) {
    return Row(
      children: [
        SizedBox(width: 84, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: (v) => setState(() => set(v)),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 260),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Ring Vibrations',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 64,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1B2A6B),
            ),
          ),
          SizedBox(height: 8),
          SizedBox(
            width: 340,
            child: Text(
              'Drag the ring. Every value of the carousel is a parameter.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'serif', color: Color(0xFF1B2A6B)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xCCFFFFFF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
