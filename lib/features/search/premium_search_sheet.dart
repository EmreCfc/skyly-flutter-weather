import 'dart:ui';
import 'package:flutter/material.dart';
import '../../data/geocoding_service.dart';

class PremiumSearchSheet extends StatefulWidget {
  final TextEditingController controller;
  final Future<List<CityResult>> Function(String) search;
  final ValueChanged<CityResult> onPick;
  final List<CityResult> recents;
  final VoidCallback onGpsTap;

  const PremiumSearchSheet({
    super.key,
    required this.controller,
    required this.search,
    required this.onPick,
    required this.onGpsTap,
    required this.recents,
  });

  @override
  State<PremiumSearchSheet> createState() => _PremiumSearchSheetState();
}

class _PremiumSearchSheetState extends State<PremiumSearchSheet> {
  List<CityResult> _results = [];
  bool _loading = false;

  Future<void> _onQueryChanged(String q) async {
    final query = q.trim();
    if (query.length < 2) {
      setState(() => _results = []);
      return;
    }

    setState(() => _loading = true);

    try {
      final res = await widget.search(query);
      if (!mounted) return;
      setState(() => _results = res);
    } catch (_) {
      // sessizce yut
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.35),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.12),
              ),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                // 👇 ekranın en fazla %70’i
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              child: Column(
                children: [
                  _SearchField(
                    controller: widget.controller,
                    onGpsTap: widget.onGpsTap,
                    onChanged: _onQueryChanged,
                  ),

                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),

                  const SizedBox(height: 8),

                  // 🔑 KRİTİK ÇÖZÜM: Expanded
                  Expanded(
                    child: _results.isNotEmpty
                        ? _SearchResults(
                      results: _results,
                      onPick: widget.onPick,
                    )
                        : _RecentCities(
                      recents: widget.recents,
                      onPick: widget.onPick,
                    ),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onGpsTap;
  final ValueChanged<String> onChanged;

  const _SearchField({
    required this.controller,
    required this.onGpsTap,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 8),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.white70),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Search city',
                hintStyle: TextStyle(color: Colors.white54),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          IconButton(
            onPressed: onGpsTap,
            icon: const Icon(Icons.my_location),
            color: Colors.white70,
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  final List<CityResult> results;
  final ValueChanged<CityResult> onPick;

  const _SearchResults({
    required this.results,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: results.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: Colors.white.withOpacity(0.08),
      ),
      itemBuilder: (ctx, i) {
        final c = results[i];
        return ListTile(
          title: Text(
            c.name,
            style: const TextStyle(color: Colors.white),
          ),
          subtitle: Text(
            c.country,
            style: const TextStyle(color: Colors.white54),
          ),
          onTap: () => onPick(c),
        );
      },
    );
  }
}

class _RecentCities extends StatelessWidget {
  final List<CityResult> recents;
  final ValueChanged<CityResult> onPick;

  const _RecentCities({
    required this.recents,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    if (recents.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: recents.map((c) {
          return GestureDetector(
            onTap: () => onPick(c),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: Text(
                c.name,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

