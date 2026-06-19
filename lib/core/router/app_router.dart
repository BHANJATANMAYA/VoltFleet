import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_constants.dart';
import '../di/injection.dart';
import '../widgets/custom_bottom_nav.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/fleet/presentation/screens/fleet_screen.dart';
import '../../features/fleet/presentation/screens/vehicle_detail_screen.dart';
import '../../features/map/presentation/screens/map_screen.dart';
import '../../features/feedback/presentation/screens/feedback_screen.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'shell');

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppConstants.routeSplash,
    redirect: (BuildContext context, GoRouterState state) {
      final authState = context.read<AuthBloc>().state;
      final bool loggingIn = state.matchedLocation == AppConstants.routeLogin;
      final bool onSplash = state.matchedLocation == AppConstants.routeSplash;

      // Allow SplashScreen to handle its own 1.5s delay and navigation
      if (onSplash) {
        return null;
      }

      if (authState is AuthInitial || authState is AuthLoading) {
        return null;
      }

      if (authState is AuthUnauthenticated) {
        return loggingIn ? null : AppConstants.routeLogin;
      }

      if (authState is AuthAuthenticated) {
        if (loggingIn) {
          return AppConstants.routeDashboard;
        }
      }

      return null;
    },
    // Listen to changes in AuthBloc to trigger redirects
    refreshListenable: _GoRouterRefreshStream(getIt<AuthBloc>().stream),
    routes: [
      // Splash Route (No Bottom Nav Shell)
      GoRoute(
        path: AppConstants.routeSplash,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const SplashScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
              child: child,
            );
          },
        ),
      ),
      // Login Route (No Bottom Nav Shell)
      GoRoute(
        path: AppConstants.routeLogin,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
              child: child,
            );
          },
        ),
      ),
      // Shell Route for Bottom Nav tabs
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainShell(state: state, child: child);
        },
        routes: [
          GoRoute(
            path: AppConstants.routeDashboard,
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              child: const DashboardScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: AppConstants.routeFleet,
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              child: const FleetScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: AppConstants.routeMap,
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              child: const MapScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: AppConstants.routeFeedback,
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              child: const FeedbackScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
        ],
      ),
      // Vehicle Detail (outside shell so navigation is fullscreen)
      GoRoute(
        path: AppConstants.routeVehicleDetail,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final String vehicleId = state.pathParameters['vehicleId'] ?? '';
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: VehicleDetailScreen(vehicleId: vehicleId),
            transitionDuration: const Duration(milliseconds: 350),
            reverseTransitionDuration: const Duration(milliseconds: 300),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              const curve = Curves.easeOutCubic;
              final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              final offsetAnimation = animation.drive(tween);
              return SlideTransition(
                position: offsetAnimation,
                child: child,
              );
            },
          );
        },
      ),
    ],
  );
}

// Shell Widget containing the Custom Bottom Nav Bar
class MainShell extends StatefulWidget {
  final GoRouterState state;
  final Widget child;

  const MainShell({
    required this.state,
    required this.child,
    super.key,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hideController;

  @override
  void initState() {
    super.initState();
    _hideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1.0, // Fully visible initially
    );
  }

  @override
  void dispose() {
    _hideController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.matchedLocation != widget.state.matchedLocation) {
      // Automatically show the navigation bar when switching tabs
      _hideController.forward();
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification &&
        notification.metrics.axis == Axis.vertical) {
      final double delta = notification.scrollDelta ?? 0.0;
      // Filter out minor jitters (delta > 3.0 logical pixels)
      if (delta > 3.0 && _hideController.value == 1.0 && !_hideController.isAnimating) {
        _hideController.reverse(); // Scroll down: hide bottom bar
      } else if (delta < -3.0 && _hideController.value == 0.0 && !_hideController.isAnimating) {
        _hideController.forward(); // Scroll up: show bottom bar
      }
    }
    return false; // Let notification bubble up to other listeners
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      extendBody: true, // Let the content scroll completely behind the floating nav bar
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: widget.child,
      ),
      bottomNavigationBar: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, 1.4), // hidden (value = 0.0)
          end: Offset.zero,             // visible (value = 1.0)
        ).animate(CurvedAnimation(
          parent: _hideController,
          curve: Curves.easeOutCubic,
        )),
        child: FadeTransition(
          opacity: _hideController,
          child: CustomBottomNav(
            currentIndex: _calculateSelectedIndex(widget.state.matchedLocation),
            onTap: (int index) {
              switch (index) {
                case 0:
                  context.go(AppConstants.routeDashboard);
                  break;
                case 1:
                  context.go(AppConstants.routeFleet);
                  break;
                case 2:
                  context.go(AppConstants.routeMap);
                  break;
                case 3:
                  context.go(AppConstants.routeFeedback);
                  break;
              }
            },
          ),
        ),
      ),
    );
  }

  int _calculateSelectedIndex(String location) {
    if (location == AppConstants.routeDashboard) return 0;
    if (location.startsWith(AppConstants.routeFleet)) return 1;
    if (location == AppConstants.routeMap) return 2;
    if (location == AppConstants.routeFeedback) return 3;
    return 0;
  }
}

// Utility to notify GoRouter when BLoC auth stream emits a state
class _GoRouterRefreshStream extends ChangeNotifier {
  late final dynamic _subscription;

  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (dynamic_) => notifyListeners(),
        );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
