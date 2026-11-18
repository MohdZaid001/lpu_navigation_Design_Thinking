import 'package:flutter/material.dart';
import 'package:lpu_navigator/screens/account_screen.dart';
import 'package:lpu_navigator/screens/floor_explorer_screen.dart';
import 'package:lpu_navigator/widgets/image_url.dart';

import '../models/building.dart';
import '../services/campus_repository.dart';
import '../widgets/search_bar_widget.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final CampusRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedId;

  final TextEditingController _searchController = TextEditingController();

  final TransformationController _mapController = TransformationController();

  static const int _tileRows = 2;
  static const int _tileColumns = 3;
  static const double _tileSize = 1648;

  static const double _mapWidth = _tileColumns * _tileSize;
  static const double _mapHeight = _tileRows * _tileSize;

  @override
  void initState() {
    super.initState();
    widget.repository.addListener(_refresh);
    _mapController.value = Matrix4.identity()..scale(0.70);
  }

  @override
  void dispose() {
    widget.repository.removeListener(_refresh);
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _zoomMap(double factor) {
    final current = _mapController.value;
    final currentScale = current.getMaxScaleOnAxis();

    final nextScale = (currentScale * factor).clamp(0.3, 8.0).toDouble();

    _mapController.value = current.clone()..scale(nextScale / currentScale);
  }

  void _resetMap() {
    _mapController.value = Matrix4.identity()..scale(0.70);
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchScreen(repository: widget.repository),
      ),
    );
  }

  void _selectBuilding(CampusBuilding building) {
    setState(() {
      _selectedId = building.id;
    });
  }

  void _closeBuildingCard() {
    setState(() {
      _selectedId = null;
    });
  }

  void _openBuildingDetails(CampusBuilding building) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FloorExplorerScreen(
          repository: widget.repository,
          buildingId: building.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final campus = widget.repository.campus;

    return Scaffold(body: SafeArea(child: _homeContent(campus.buildings)));
  }

  Widget _homeContent(List<CampusBuilding> buildings) {
    final selectedMatches = buildings.where(
      (building) => building.id == _selectedId,
    );

    final CampusBuilding? selectedBuilding = selectedMatches.isEmpty
        ? null
        : selectedMatches.first;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // MAP BACKGROUND
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(top: 0),
                child: ClipRect(
                  child: Container(
                    color: const Color(0xFFF0F4E8),
                    child: InteractiveViewer(
                      transformationController: _mapController,
                      constrained: false,
                      alignment: Alignment.topLeft,
                      minScale: 0.3,
                      maxScale: 8.0,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: _mapWidth,
                        height: _mapHeight,
                        child: Stack(
                          children: [
                            for (int row = 0; row < _tileRows; row++)
                              for (
                                int column = 0;
                                column < _tileColumns;
                                column++
                              )
                                Positioned(
                                  left: column * _tileSize,
                                  top: row * _tileSize,
                                  width: _tileSize,
                                  height: _tileSize,
                                  child: Image.asset(
                                    'assets/map_tiles/${row * _tileColumns + column + 1}.png',
                                    width: _tileSize,
                                    height: _tileSize,
                                    fit: BoxFit.fill,
                                    gaplessPlayback: true,
                                    filterQuality: FilterQuality.high,
                                    errorBuilder: (context, error, stackTrace) {
                                      final tileNumber =
                                          row * _tileColumns + column + 1;
                                      return DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE8E8E8),
                                          border: Border.all(
                                            color: Colors.red.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Missing tile $tileNumber.jpg',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                            // BUILDING TAP AREAS
                            for (final building in buildings)
                              Positioned(
                                left:
                                    (building.mapX.clamp(0.08, 0.92) *
                                        _mapWidth) -
                                    28,
                                top:
                                    (building.mapY.clamp(0.08, 0.92) *
                                        _mapHeight) -
                                    58,
                                width: 135,
                                height: 135,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => _selectBuilding(building),
                                    child: Stack(
                                      alignment: Alignment.topCenter,
                                      children: [
                                        // Location Pin
                                        const Icon(
                                          Icons.location_on,
                                          size: 135,
                                          color: Colors.white,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black,
                                              blurRadius: 8,
                                              offset: Offset(0, 2),
                                            ),
                                          ],
                                        ),

                                        // Circular Building Image
                                        Positioned(
                                          top: 5,
                                          child: Container(
                                            width: 90,
                                            height: 90,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 5,
                                              ),
                                            ),
                                            child: ClipOval(
                                              child: ImageUrl(imageUrl: building.picLink),
                                              // child: Image.network(
                                              //   building.picLink,
                                              //   fit: BoxFit.cover,
                                              //   errorBuilder:
                                              //       (
                                              //         context,
                                              //         error,
                                              //         stackTrace,
                                              //       ) => const Icon(
                                              //         Icons.apartment,
                                              //         size: 50,
                                              //       ),
                                              // ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                            // for (final building in buildings)
                            // Positioned(
                            //   left:
                            //       (building.mapX.clamp(0.08, 0.92) *
                            //           _mapWidth) -
                            //       52,
                            //   top:
                            //       (building.mapY.clamp(0.08, 0.92) *
                            //           _mapHeight) -
                            //       22,
                            //   width: 104,
                            //   height: 48,
                            //   child: Material(
                            //     color: Colors.black,
                            //     child: InkWell(
                            //       borderRadius: BorderRadius.circular(12),
                            //       onTap: () => _selectBuilding(building),
                            //       child: Tooltip(
                            //         message: building.name,
                            //         child: const SizedBox.expand(),
                            //       ),
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                decoration: const BoxDecoration(color: Colors.transparent),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // CAMPUS TITLE
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF0FF),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.explore_rounded,
                            size: 32,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.repository.campus.name,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF172033),
                                    ),
                              ),
                              Text(
                                widget.repository.campus.subtitle,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: const Color(0xFF475569)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // FLOATING SEARCH BAR + ACCOUNT BUTTON
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.96),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white,
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 18,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: SearchBarWidget(
                                controller: _searchController,
                                onTap: _openSearch,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        // ROUND ACCOUNT BUTTON
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.97),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: IconButton(
                            tooltip: 'Account',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AccountScreen(
                                    repository: widget.repository,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.person_outline_rounded,
                              color: Colors.blueGrey,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // BUILDING DETAILS CARD — SLIDES IN FROM LEFT
            AnimatedPositioned(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              left: selectedBuilding != null ? 16 : -320,
              bottom: 20,
              width: 300,
              child: IgnorePointer(
                ignoring: selectedBuilding == null,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  opacity: selectedBuilding != null ? 1 : 0,
                  child: selectedBuilding == null
                      ? const SizedBox.shrink()
                      : _BuildingPreviewCard(
                          building: selectedBuilding,
                          onTap: () => _openBuildingDetails(selectedBuilding),
                          onClose: _closeBuildingCard,
                        ),
                ),
              ),
            ),

            // FIXED ZOOM CONTROLS
            Positioned(
              right: 16,
              bottom: 20,
              child: Column(
                children: [
                  _MapControlButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Zoom in',
                    onTap: () => _zoomMap(1.2),
                  ),
                  const SizedBox(height: 8),
                  _MapControlButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'Zoom out',
                    onTap: () => _zoomMap(1 / 1.2),
                  ),
                  const SizedBox(height: 8),
                  _MapControlButton(
                    icon: Icons.location_on_outlined,
                    tooltip: 'Reset map',
                    onTap: _resetMap,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// BUILDING PREVIEW CARD
class _BuildingPreviewCard extends StatelessWidget {
  const _BuildingPreviewCard({
    required this.building,
    required this.onTap,
    required this.onClose,
  });

  final CampusBuilding building;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: Color(0xFF2563EB),
                  size: 25,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      building.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF172033),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      building.blockNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Tap to explore inside →',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Close details',
                visualDensity: VisualDensity.compact,
                onPressed: onClose,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MAP CONTROL BUTTON
class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 46,
          height: 46,
          child: Tooltip(
            message: tooltip,
            child: Icon(icon, color: const Color(0xFF1E293B), size: 24),
          ),
        ),
      ),
    );
  }
}
