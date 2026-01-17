import 'package:flutter/material.dart';
import '../utils/constants.dart';

class DeepLinkService {
  /// Gérer les deep links entrants
  static void handleDeepLink(String link, GlobalKey<NavigatorState> navigatorKey) {
    print('Deep link reçu: $link');
    
    final uri = Uri.parse(link);
    String? targetUrl;
    
    // Gérer les custom scheme (bilokostek://)
    if (uri.scheme == AppConstants.deepLinkScheme) {
      targetUrl = _handleCustomScheme(uri);
    }
    // Gérer les universal links (https://...)
    else if (uri.scheme == 'https' || uri.scheme == 'http') {
      targetUrl = link;
    }
    
    if (targetUrl != null && navigatorKey.currentState != null) {
      navigatorKey.currentState!.pushReplacementNamed(
        '/home',
        arguments: {'url': targetUrl},
      );
    }
  }
  
  /// Gérer les custom scheme: bilokostek://path
  static String? _handleCustomScheme(Uri uri) {
    final path = uri.host + uri.path;
    
    switch (path) {
      case 'home':
      case '':
        return AppConstants.homeUrl;
      
      case 'articles':
        return '${AppConstants.baseUrl}/articles';
      
      case 'techniciens':
        return '${AppConstants.baseUrl}/techniciens';
      
      case 'panier':
      case 'cart':
        return '${AppConstants.baseUrl}/panier';
      
      case 'commandes':
      case 'orders':
        return '${AppConstants.baseUrl}/commandes/mes-commandes';
      
      case 'profil':
      case 'profile':
        return '${AppConstants.baseUrl}/profil';
      
      case 'messages':
        return '${AppConstants.baseUrl}/messages';
      
      case 'login':
        return '${AppConstants.baseUrl}/login';
      
      case 'register':
        return '${AppConstants.baseUrl}/register';
      
      default:
        if (path.startsWith('article/')) {
          final slug = path.substring(8);
          return '${AppConstants.baseUrl}/articles/$slug';
        }
        
        if (path.startsWith('vendeur/')) {
          final id = path.substring(8);
          return '${AppConstants.baseUrl}/fournisseurs/$id';
        }
        
        if (path.startsWith('technicien/')) {
          final id = path.substring(11);
          return '${AppConstants.baseUrl}/techniciens/$id';
        }
        
        if (path.startsWith('categorie/')) {
          final slug = path.substring(10);
          return '${AppConstants.baseUrl}/articles?categorie=$slug';
        }
        
        return '${AppConstants.baseUrl}/$path';
    }
  }
  
  /// Générer un deep link pour partage
  static String generateDeepLink(String type, String id) {
    return '${AppConstants.deepLinkScheme}://$type/$id';
  }
  
  /// Générer un universal link pour partage
  static String generateUniversalLink(String path) {
    return '${AppConstants.baseUrl}/$path';
  }
}