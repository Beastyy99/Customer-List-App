
import 'package:customer_app/modules/customers/ui/customer_list_screen.dart';
import 'package:flutter/material.dart';
import '../../modules/onboarding/ui/splash_screen.dart';

Route<dynamic> generateRoute(RouteSettings settings){
  var args = settings.arguments;
  switch (settings.name){

    case SplashScreen.routeName:
      return _pageBuilder(
              (context) => const SplashScreen(

              ),
          settings: settings);

      case CustomerListScreen.routeName:
      return _pageBuilder(
              (context) => const CustomerListScreen(),
          settings: settings);

    default:
      return _pageBuilder(
          (_) => const Scaffold(
            body: Center(
              child: Text("Screen doesn't exist"),
            ),
          ),
          settings: settings);
  }
}

PageRouteBuilder<dynamic> _pageBuilder(
    Widget Function(BuildContext) page, {
      required RouteSettings settings,
 }) {
  return PageRouteBuilder(
      settings: settings,
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: animation,
        child: child,
      ),
      pageBuilder: (context, _, __) => page(context),
  );
}

