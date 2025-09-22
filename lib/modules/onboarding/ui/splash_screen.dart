import 'package:customer_app/modules/customers/ui/customer_list_screen.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = "splash_screen";

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), ()  {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(CustomerListScreen.routeName);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xFFFEFEFF),
        body: Container(
            decoration: const BoxDecoration(color: Color(0xFFFEFEFF)),
            child: Center(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.list_alt_outlined,
                  size: MediaQuery.of(context).size.height * 0.09,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Customer App",
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w500, height: 1.33),
                )
              ],
            ))));
  }
}
