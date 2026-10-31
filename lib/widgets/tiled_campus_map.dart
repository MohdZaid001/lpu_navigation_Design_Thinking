import 'package:flutter/material.dart';

/// Displays a campus map made from equally-sized image tiles.
///
/// Assumptions:
/// - Tile files are named 1.jpg, 2.jpg, 3.jpg ...
/// - Tiles are ordered left-to-right, then top-to-bottom.
/// - Every tile has the same dimensions.
/// - [columns] and [rows] describe the tile grid.
///
/// Example asset layout:
/// assets/map_tiles/1.jpg
/// assets/map_tiles/2.jpg
/// assets/map_tiles/3.jpg
class TiledCampusMap extends StatelessWidget {
  const TiledCampusMap({
    super.key,
    required this.rows,
    required this.columns,
    this.tileSize = 256,
    this.assetDirectory = 'assets/map_tiles',
    this.fileExtension = 'jpg',
    this.initialScale = 0.65,
    this.minScale = 0.3,
    this.maxScale = 8.0,
    this.transformationController,
    this.overlays = const [],
    this.backgroundColor = const Color(0xFFE8EFE3),
  })  : assert(rows > 0),
        assert(columns > 0),
        assert(tileSize > 0),
        assert(minScale > 0),
        assert(maxScale >= minScale);

  final int rows;
  final int columns;
  final double tileSize;
  final String assetDirectory;
  final String fileExtension;
  final double initialScale;
  final double minScale;
  final double maxScale;
  final TransformationController? transformationController;
  final List<Widget> overlays;
  final Color backgroundColor;

  double get mapWidth => columns * tileSize;
  double get mapHeight => rows * tileSize;

  String _tileAsset(int row, int column) {
    final number = row * columns + column + 1;
    return '$assetDirectory/$number.$fileExtension';
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: ColoredBox(
        color: backgroundColor,
        child: InteractiveViewer(
          transformationController: transformationController,
          constrained: false,
          alignment: Alignment.topLeft,
          minScale: minScale,
          maxScale: maxScale,
          boundaryMargin: EdgeInsets.zero,
          clipBehavior: Clip.hardEdge,
          panEnabled: true,
          scaleEnabled: true,
          child: SizedBox(
            width: mapWidth,
            height: mapHeight,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Base map: each tile occupies one fixed grid cell.
                for (int row = 0; row < rows; row++)
                  for (int column = 0; column < columns; column++)
                    Positioned(
                      left: column * tileSize,
                      top: row * tileSize,
                      width: tileSize,
                      height: tileSize,
                      child: Image.asset(
                        _tileAsset(row, column),
                        width: tileSize,
                        height: tileSize,
                        fit: BoxFit.fill,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (context, error, stackTrace) {
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7E7E7),
                              border: Border.all(
                                color: Colors.red.withValues(alpha: 0.35),
                                width: 0.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Missing\n${row * columns + column + 1}.$fileExtension',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                // Add interactive buildings / markers above the tiles.
                // Overlay widgets must use this same map coordinate space.
                ...overlays,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
