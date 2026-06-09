import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/hotspots/hotspots_bloc.dart';
import '../blocs/settings/settings_bloc.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';

Future<void> showSettingsDialog(BuildContext context) async {
  final settings = context.read<SettingsBloc>().state;
  final controller = TextEditingController(text: settings.mapKey);
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: AppColors.hairline),
      ),
      title: Text('CONFIGURAÇÕES', style: AppType.eyebrow(color: AppColors.text, size: 12)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chave da API NASA FIRMS (gratuita). Obrigatória para consultar focos de calor.',
            style: AppType.body(size: 12.5),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            style: AppType.mono(color: AppColors.text, size: 12),
            decoration: const InputDecoration(labelText: 'MAP_KEY'),
          ),
          const SizedBox(height: 8),
          Text(
            'firms.modaps.eosdis.nasa.gov/api/map_key',
            style: AppType.mono(color: AppColors.blue, size: 10.5),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text('FECHAR', style: AppType.eyebrow(color: AppColors.muted, size: 11)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.ember,
            foregroundColor: AppColors.bg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          onPressed: () {
            context.read<SettingsBloc>().add(MapKeyChanged(controller.text));
            Navigator.of(dialogContext).pop();
            final updated = context.read<SettingsBloc>().state;
            context.read<HotspotsBloc>().add(HotspotsRefreshRequested(
              mapKey: updated.mapKey,
              dayRange: updated.dayRange,
            ));
          },
          child: Text('SALVAR', style: AppType.eyebrow(color: AppColors.bg, size: 11)),
        ),
      ],
    ),
  );
}
