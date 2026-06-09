import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import 'precision.dart';
import 'settings_dialog.dart';

class LoadingStateView extends StatelessWidget {
  const LoadingStateView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              color: AppColors.ember,
            ),
          ),
          SizedBox(height: 18),
          Eyebrow('SINCRONIZANDO ÓRBITA', color: AppColors.muted),
        ],
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Eyebrow('FALHA NA CONSULTA', color: AppColors.high, dotColor: AppColors.high),
            const SizedBox(height: 14),
            Text(message, style: AppType.body(size: 13), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ember,
                side: const BorderSide(color: AppColors.ember),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: Text('TENTAR NOVAMENTE', style: AppType.eyebrow(color: AppColors.ember, size: 11)),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Eyebrow(message, color: AppColors.faint),
    );
  }
}

class MissingKeyStateView extends StatelessWidget {
  const MissingKeyStateView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Eyebrow(
              'CHAVE NÃO CONFIGURADA',
              color: AppColors.ember,
              dotColor: AppColors.ember,
            ),
            const SizedBox(height: 14),
            Text(
              'Configure sua MAP_KEY gratuita da NASA FIRMS para consultar focos de calor em tempo real.',
              style: AppType.body(size: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'firms.modaps.eosdis.nasa.gov/api/map_key',
              style: AppType.mono(color: AppColors.blue, size: 10.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ember,
                foregroundColor: AppColors.bg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onPressed: () => showSettingsDialog(context),
              child: Text('CONFIGURAR CHAVE', style: AppType.eyebrow(color: AppColors.bg, size: 11)),
            ),
          ],
        ),
      ),
    );
  }
}
