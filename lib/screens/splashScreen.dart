import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _progressController;
  
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startSplashSequence();
  }

  void _initializeAnimations() {
    // Contrôleur principal
    _mainController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    );

    // Contrôleur pour la barre de progression
    _progressController = AnimationController(
      duration: Duration(milliseconds: 3500), // 3.5 secondes
      vsync: this,
    );

    // Animation de fade in - PLUS PROGRESSIVE
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: Interval(0.0, 0.8, curve: Curves.easeOut), // Plus long
    ));

    // Animation de scale pour le logo - PLUS SPECTACULAIRE
    _scaleAnimation = Tween<double>(
      begin: 0.1, // Commence plus petit
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: Interval(0.0, 0.6, curve: Curves.elasticOut), // Plus tôt
    ));

    // Animation de slide pour le texte - PLUS VISIBLE
    _slideAnimation = Tween<double>(
      begin: 80.0, // Plus de mouvement
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: Interval(0.3, 0.9, curve: Curves.easeOutCubic), // Plus tard
    ));

    // Animation de la barre de progression
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));
  }

  void _startSplashSequence() async {
    try {
      // Démarrer les animations principales
      await _mainController.forward();
      
      // Démarrer la barre de progression
      _progressController.forward();
      
      // ATTENDRE PLUS LONGTEMPS pour que l'utilisateur voie tout
      await Future.delayed(Duration(seconds: 2)); // 2 secondes d'attente
      
      // Navigation
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      // Fallback en cas d'erreur
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Configuration de la barre de statut
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      body: Container(
        // GARANTIR QUE LE GRADIENT COUVRE TOUT L'ÉCRAN
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryBlue,
              AppTheme.secondaryBlue,
              AppTheme.lightBlue,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center( // CENTRER TOUT LE CONTENU
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // CENTRER VERTICALEMENT
              children: [
                // Logo principal avec animations
                AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: Container(
                          width: 120.0, // Taille fixe pour éviter les problèmes
                          height: 120.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 30,
                                offset: Offset(0, 20),
                              ),
                              BoxShadow(
                                color: AppTheme.accentGold.withOpacity(0.4),
                                blurRadius: 20,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.gavel,
                              size: 60.0,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 40.0),
                
                // Nom du cabinet
                AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _slideAnimation.value),
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: Text(
                          'CABINET JURIDIQUE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24.0,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.0,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.5),
                                offset: Offset(0, 3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 16.0),
                
                // Sous-titre
                AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _slideAnimation.value),
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: Text(
                          'Suivi de vos affaires judiciaires',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.95),
                            fontSize: 16.0,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 1.0,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 60.0),
                
                // Barre de progression
                AnimatedBuilder(
                  animation: _progressController,
                  builder: (context, child) {
                    return Container(
                      width: 250.0, // Largeur fixe
                      height: 6.0, // Plus épaisse
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _progressAnimation.value,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.accentGold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 20.0),
                
                // Message de chargement
                AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: Text(
                        'Chargement en cours...',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14.0,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}