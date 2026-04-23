import 'package:flutter/material.dart';

class AppRouteTransitions {
  static Route<dynamic> buildRoute({
    required RouteSettings settings,
    required Widget child,
  }) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, routeChild) {
        const beginOffset = Offset(0.03, 0);
        const endOffset = Offset.zero;

        final slide = Tween<Offset>(
          begin: beginOffset,
          end: endOffset,
        ).chain(CurveTween(curve: Curves.easeOutCubic));

        final fade = Tween<double>(
          begin: 0.92,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut));

        return FadeTransition(
          opacity: animation.drive(fade),
          child: SlideTransition(
            position: animation.drive(slide),
            child: routeChild,
          ),
        );
      },
    );
  }
}
