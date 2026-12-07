// Example: the Requests screen built from the HODOR widgets.
// It shows how the pieces fit together. Wire the real data and actions in place of the TODOs.
import 'package:flutter/material.dart';

import 'hodor_theme.dart';
import 'hodor_widgets.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  static const _types = [
    ('palm', 'Normal vacation'),
    ('thermo', 'Sick leave'),
    ('cashOff', 'Unpaid leave'),
    ('warn', 'Urgent leave'),
    ('hourglass', 'Excuse'),
    ('plane', 'Mission'),
    ('calHeart', 'Personal holiday'),
    ('exitQ', 'Forgotten check-out'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(children: [
        const HodorBackground(),
        SafeArea(
          bottom: false,
          child: ListView(
            padding: HodorSize.screenPadding.copyWith(top: 8),
            children: [
              Text('Requests', style: HodorText.h1).riseIn(0),
              const SizedBox(height: 8),
              Text('Leave, time off and corrections — all in one place.', style: HodorText.body).riseIn(1),
              const SizedBox(height: 20),
              GradientButton(label: 'New request', icon: 'plus', onPressed: () {/* TODO */}).riseIn(2),
              const SizedBox(height: HodorSize.sectionTop),
              Text('Request type', style: HodorText.h2).riseIn(3),
              const SizedBox(height: 12),
              GlassCard(
                padding: EdgeInsets.zero,
                radius: 26,
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: _types.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisExtent: 80,
                  ),
                  itemBuilder: (context, i) {
                    final (icon, label) = _types[i];
                    final lastRow = i >= _types.length - 2;
                    return InkWell(
                      onTap: () {/* TODO: open request form for this type */},
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          border: Border(
                            right: i.isEven ? const BorderSide(color: HodorColors.divider) : BorderSide.none,
                            bottom: lastRow ? BorderSide.none : const BorderSide(color: HodorColors.divider),
                          ),
                        ),
                        child: Row(children: [
                          IconChip(icon, size: 48, phase: Duration(milliseconds: i.isEven ? 0 : 1200)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(label, style: HodorText.value.copyWith(fontSize: 13.5))),
                        ]),
                      ),
                    ).riseIn(i, item: true);
                  },
                ),
              ).riseIn(4),
              // …filter card (two selects + "Clear filters") and the empty state follow the same pattern.
            ],
          ),
        ),
      ]),
      bottomNavigationBar: HodorNavBar(current: HodorTab.requests, onTap: (tab) {/* TODO: navigate */}),
    );
  }
}
