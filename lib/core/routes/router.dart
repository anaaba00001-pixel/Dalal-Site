import 'package:flutter/material.dart';

import '../../models/spot.dart';
import '../../models/trip.dart';
import '../../screens/admin/admin_categories_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/admin/admin_import_spots_screen.dart';
import '../../screens/admin/admin_pending_screen.dart';
import '../../screens/admin/admin_reports_screen.dart';
import '../../screens/ai/itinerary_result_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/chat/chat_placeholder_screen.dart';
import '../../screens/favorites/favorites_screen.dart';
import '../../screens/integrations/integrations_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../screens/not_found_screen.dart';
import '../../screens/admin/admin_spots_screen.dart';
import '../../screens/admin/admin_users_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/profile/settings_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/search/google_places_screen.dart';
import '../../screens/shell/home_shell.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/spots/add_review_screen.dart';
import '../../screens/spots/add_spot_screen.dart';
import '../../screens/spots/my_spots_screen.dart';
import '../../screens/spots/spot_details_screen.dart';
import '../../screens/trips/create_trip_screen.dart';
import '../../screens/trips/trip_details_screen.dart';
import 'app_routes.dart';

/// Central route table. Screens are pushed by name; arguments are typed here.
class AppRouter {
  AppRouter._();

  static String _title(String? route) => switch (route) {
    AppRoutes.login => 'تسجيل الدخول | دلال',
    AppRoutes.register => 'إنشاء حساب | دلال',
    AppRoutes.forgotPassword => 'استعادة كلمة المرور | دلال',
    AppRoutes.search || AppRoutes.googlePlaces => 'البحث عن أماكن | دلال',
    AppRoutes.favorites => 'الأماكن المحفوظة | دلال',
    AppRoutes.createTrip => 'خطط رحلتك | دلال',
    AppRoutes.aiPlanner => 'مخطط الرحلات الذكي | دلال',
    AppRoutes.settings => 'الإعدادات | دلال',
    AppRoutes.profile => 'الملف الشخصي | دلال',
    AppRoutes.adminDashboard => 'إدارة دلال',
    AppRoutes.home || AppRoutes.splash || AppRoutes.onboarding => 'دلال | اكتشف حائل وخطط رحلتك',
    _ => 'الصفحة غير موجودة | دلال',
  };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.onboarding => const OnboardingScreen(),
      AppRoutes.login => const LoginScreen(),
      AppRoutes.register => const RegisterScreen(),
      AppRoutes.forgotPassword => const ForgotPasswordScreen(),
      AppRoutes.home => const HomeShell(),
      AppRoutes.search => const SearchScreen(),
      AppRoutes.googlePlaces => const GooglePlacesScreen(),
      AppRoutes.spotDetails => args is Spot ? SpotDetailsScreen(spot: args) : NotFoundScreen(path: settings.name),
      AppRoutes.addSpot => const AddSpotScreen(),
      AppRoutes.editSpot => args is Spot ? AddSpotScreen(existing: args) : NotFoundScreen(path: settings.name),
      AppRoutes.mySpots => const MySpotsScreen(),
      AppRoutes.addReview => args is Spot ? AddReviewScreen(spot: args) : NotFoundScreen(path: settings.name),
      AppRoutes.favorites => const FavoritesScreen(),
      AppRoutes.tripDetails => args is Trip ? TripDetailsScreen(trip: args) : NotFoundScreen(path: settings.name),
      AppRoutes.createTrip => CreateTripScreen(seedSpot: args as Spot?),
      AppRoutes.itineraryResult => args is Trip ? ItineraryResultScreen(trip: args) : NotFoundScreen(path: settings.name),
      AppRoutes.adminDashboard => const AdminDashboardScreen(),
      AppRoutes.adminPending => const AdminPendingScreen(),
      AppRoutes.adminReports => const AdminReportsScreen(),
      AppRoutes.adminCategories => const AdminCategoriesScreen(),
      AppRoutes.adminSpots => const AdminSpotsScreen(),
      AppRoutes.adminImportSpots => const AdminImportSpotsScreen(),
      AppRoutes.adminUsers => const AdminUsersScreen(),
      AppRoutes.profile => const ProfileScreen(),
      AppRoutes.editProfile => const EditProfileScreen(),
      AppRoutes.settings => const SettingsScreen(),
      AppRoutes.integrations => const IntegrationsScreen(),
      AppRoutes.chat => const ChatPlaceholderScreen(),
      _ => NotFoundScreen(path: settings.name),
    };
    return MaterialPageRoute(
      builder: (_) => Title(
        color: const Color(0xFF502D55),
        title: _title(settings.name),
        child: page,
      ),
      settings: settings,
    );
  }
}
