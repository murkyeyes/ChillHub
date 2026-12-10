import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Decorations surround the embedded player; they never cover its viewport.
class RadioVideoCabinet extends StatelessWidget {
  const RadioVideoCabinet({
    super.key,
    required this.child,
    required this.volume,
    required this.enabled,
    required this.onVolumeChanged,
    this.showControls = true,
  });
  final Widget child;
  final double volume;
  final bool enabled;
  final ValueChanged<double> onVolumeChanged;
  final bool showControls;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 650;
      final available = constraints.maxWidth - 40 - (wide ? 128 : 0);
      final screenWidth = math.min(480.0, math.max(200.0, available));
      final screenHeight = math.max(200.0, screenWidth * 9 / 16);
      const brass = Color(0xffe5c58c);
      const ink = Color(0xff241a13);
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 160,
              height: 24,
              decoration: BoxDecoration(
                border: Border.all(color: brass, width: 5),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xff976c46),
                    Color(0xff6d4b32),
                    Color(0xff926746),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: brass, width: 2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.radio_outlined, color: brass),
                        const SizedBox(width: 10),
                        Text(
                          'ChillHub Radio',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: const Color(0xffffefce)),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (wide) ...[
                        Container(
                          width: 112,
                          height: screenHeight,
                          decoration: BoxDecoration(
                            color: const Color(0xffb59368),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: brass),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.speaker_outlined,
                              color: ink,
                              size: 64,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: ink,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: brass),
                        ),
                        child: SizedBox(
                          width: screenWidth,
                          height: screenHeight,
                          child: child,
                        ),
                      ),
                    ],
                  ),
                  if (showControls) const SizedBox(height: 10),
                  if (showControls)
                    SizedBox(
                      width: screenWidth + (wide ? 128 : 0),
                      child: Row(
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Giảm âm lượng',
                            style: IconButton.styleFrom(
                              backgroundColor: brass,
                              foregroundColor: ink,
                            ),
                            onPressed: enabled
                                ? () => onVolumeChanged(
                                    (volume - 10).clamp(0, 100),
                                  )
                                : null,
                            icon: const Icon(Icons.volume_down_outlined),
                          ),
                          Expanded(
                            child: Text(
                              'YouTube',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: const Color(0xffffefce)),
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Tăng âm lượng',
                            style: IconButton.styleFrom(
                              backgroundColor: brass,
                              foregroundColor: ink,
                            ),
                            onPressed: enabled
                                ? () => onVolumeChanged(
                                    (volume + 10).clamp(0, 100),
                                  )
                                : null,
                            icon: const Icon(Icons.volume_up_outlined),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
