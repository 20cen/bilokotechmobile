import 'package:flutter/material.dart';

class AppConstants {
  // Nom de l'app
  static const String appName = 'Bilokos Tek';
  static const String appTagline = 'Marketplace Congo-Brazzaville';
  
  // URL du site web - METS TON IP ICI
  static const String baseUrl = 'https://www.bilokostek.com/';
  static const String homeUrl = baseUrl;
  
  // Couleurs
  static const Color primaryColor = Color(0xFF1E3A5F);
  static const Color accentColor = Color(0xFFFF6B35);
  static const Color backgroundColor = Color(0xFFF8FAFC);
  static const Color textColor = Color(0xFF1F2937);
  static const Color textLightColor = Color(0xFF6B7280);
  
  // Deep Links scheme
  static const String deepLinkScheme = 'bilokostek';
  
  // URLs externes à ouvrir dans le navigateur
  static bool isExternalUrl(String url) {
    final externalPatterns = [
      'wa.me',
      'whatsapp.com',
      'facebook.com',
      'instagram.com',
      'twitter.com',
      'youtube.com',
      'play.google.com',
      'apps.apple.com',
      'tel:',
      'mailto:',
      'sms:',
    ];
    
    for (final pattern in externalPatterns) {
      if (url.contains(pattern)) {
        return true;
      }
    }
    return false;
  }
  
  // Textes
  static const String noInternetTitle = 'Pas de connexion';
  static const String noInternetMessage = 'Vérifiez votre connexion internet et réessayez.';
  static const String retryButton = 'Réessayer';
  static const String loadingText = 'Chargement...';
  
  // Durées
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration connectionTimeout = Duration(seconds: 30);
  
  // Share
  static const String shareMessage = 'Découvrez $appName - La marketplace du Congo-Brazzaville !\n\n';
}