import 'dart:async';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class AutoSliderItem {
  final String imageUrl;
  final String title;
  final String description;

  const AutoSliderItem({
    required this.imageUrl,
    required this.title,
    required this.description,
  });
}

class AutoSlider extends StatefulWidget {
  final List<AutoSliderItem> items;
  final double height;
  final BorderRadius borderRadius;
  final Duration interval;
  final bool autoPlay;
  final BoxFit imageFit;

  const AutoSlider({
    super.key,
    required this.items,
    this.height = 220,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.interval = const Duration(seconds: 4),
    this.autoPlay = true,
    this.imageFit = BoxFit.cover,
  });

  @override
  State<AutoSlider> createState() => _AutoSliderState();
}

class _AutoSliderState extends State<AutoSlider> {
  late final PageController _pageController;
  Timer? _timer;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    if (widget.autoPlay && widget.items.isNotEmpty) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.interval, (timer) {
      if (!mounted || widget.items.isEmpty) return;
      final next = (_current + 1) % widget.items.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        children: [
          SizedBox(
            height: widget.height,
            width: double.infinity,
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.items.length,
              onPageChanged: (index) {
                setState(() => _current = index);
              },
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final isNetwork = item.imageUrl.startsWith('http');
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    isNetwork
                        ? Image.network(item.imageUrl, fit: widget.imageFit)
                        : Image.asset(item.imageUrl, fit: widget.imageFit),
                    // dark overlay for text readability
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.15),
                            Colors.black.withValues(alpha: 0.45),
                          ],
                        ),
                      ),
                    ),
                    // centered texts
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.title,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              item.description,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.items.length, (index) {
                final isActive = index == _current;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: isActive ? 8 : 6,
                  height: isActive ? 8 : 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? AppColors.primaryBase
                        : Colors.white.withValues(alpha: 0.7),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
