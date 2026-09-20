// lib/widgets/trips/trips_summary_carousel.dart
import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../models/station.dart';
import '../../models/trip.dart';
import 'trips_summary_card.dart';

/// Carrousel de cartes résumé : une page « Total » puis une page par
/// carburant présent dans les trajets. Swipe horizontal + pastilles.
class TripsSummaryCarousel extends StatefulWidget {
  final List<Trip> trips;
  const TripsSummaryCarousel({super.key, required this.trips});

  @override
  State<TripsSummaryCarousel> createState() => _TripsSummaryCarouselState();
}

class _TripsSummaryCarouselState extends State<TripsSummaryCarousel> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_SummaryPage> _buildPages() {
    final pages = <_SummaryPage>[
      _SummaryPage(title: 'TOTAL', color: null, trips: widget.trips),
    ];
    // Carburants distincts, ordonnés selon stationFuelOrder.
    final present = widget.trips.map((t) => t.fuel).toSet();
    for (final fuel in stationFuelOrder) {
      if (!present.contains(fuel)) continue;
      pages.add(
        _SummaryPage(
          title: fuel.toUpperCase(),
          color: Color(stationFuelColors[fuel] ?? 0xFF3B82F6),
          trips: widget.trips.where((t) => t.fuel == fuel).toList(),
        ),
      );
    }
    return pages;
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages();
    // Un seul carburant → pas de pagination, carte simple.
    if (pages.length <= 2) {
      return TripsSummaryCard(trips: widget.trips);
    }

    if (_page >= pages.length) _page = 0;

    // Hauteur = 3 rangées de stats + titre, ajustée à l'échelle texte
    // pour éviter tout overflow vertical quand l'utilisateur agrandit la police.
    final scale = MediaQuery.textScalerOf(context).scale(1.0);
    final pageHeight = 218.0 * scale.clamp(1.0, 1.6);

    return Column(
      children: [
        SizedBox(
          height: pageHeight,
          child: PageView(
            controller: _controller,
            physics: const PageScrollPhysics(),
            onPageChanged: (i) => setState(() => _page = i),
            children: [
              for (final p in pages)
                TripsSummaryCard(
                  trips: p.trips,
                  title: p.title,
                  titleColor: p.color,
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < pages.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page
                      ? (pages[i].color ?? kBlue)
                      : context.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SummaryPage {
  final String title;
  final Color? color;
  final List<Trip> trips;
  const _SummaryPage({
    required this.title,
    required this.color,
    required this.trips,
  });
}
