import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final logoSize = w * 0.62; // logo plus grand comme sur la maquette
          final dpr = MediaQuery.of(context).devicePixelRatio;
          final logoCache = (logoSize * dpr).round();

          return Stack(
            fit: StackFit.expand,
            children: [
              // Fond blanc (maquette)
              Container(color: Colors.white),
              // Logo centré
              Center(
                child: Image.asset(
                  'assets/images/ynov_logo.png',
                  width: logoSize,
                  height: logoSize,
                  fit: BoxFit.contain,
                  cacheWidth: logoCache,
                  cacheHeight: logoCache,
                  filterQuality: FilterQuality.low,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
