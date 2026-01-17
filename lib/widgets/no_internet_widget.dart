import 'package:flutter/material.dart';
import '../utils/constants.dart';

class NoInternetWidget extends StatelessWidget {
  final VoidCallback onRetry;
  final String? title;
  final String? message;
  
  const NoInternetWidget({
    super.key,
    required this.onRetry,
    this.title,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppConstants.backgroundColor,
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icône
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 60,
                color: AppConstants.primaryColor.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 32),
            
            // Titre
            Text(
              title ?? AppConstants.noInternetTitle,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppConstants.textColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            
            // Message
            Text(
              message ?? AppConstants.noInternetMessage,
              style: TextStyle(
                fontSize: 16,
                color: AppConstants.textLightColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            
            // Bouton réessayer
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(AppConstants.retryButton),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                shadowColor: AppConstants.accentColor.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 16),
            
            // Conseils
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Conseils :',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildTip(Icons.wifi, 'Vérifiez votre connexion Wi-Fi'),
                  _buildTip(Icons.signal_cellular_alt, 'Activez vos données mobiles'),
                  _buildTip(Icons.flight, 'Désactivez le mode avion'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppConstants.textLightColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textLightColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
