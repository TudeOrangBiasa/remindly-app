import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

Future<bool> mintaKonfirmasiHapus(
  BuildContext context, {
  required String nama,
  required String pesan,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (dialog) {
      final brightness = Theme.of(dialog).brightness;
      return Dialog(
        backgroundColor: AppTokens.background(brightness),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusL),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppTokens.touchTarget,
                height: AppTokens.touchTarget,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppTokens.dangerSoftTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: AppTokens.dangerRed,
                ),
              ),
              const SizedBox(height: AppTokens.spaceM),
              Text(
                'Hapus $nama?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTokens.textPrimary(brightness),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTokens.spaceS),
              Text(
                pesan,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTokens.textSecondary(brightness),
                  fontSize: AppTokens.teksMeta,
                ),
              ),
              const SizedBox(height: AppTokens.spaceL),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(dialog).pop(false),
                      style: TextButton.styleFrom(
                        backgroundColor: AppTokens.secondary(brightness),
                        foregroundColor: AppTokens.textPrimary(brightness),
                        shape: const StadiumBorder(),
                        minimumSize: const Size(
                          AppTokens.touchTarget,
                          AppTokens.touchTarget,
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: AppTokens.spaceS),
                  Expanded(
                    child: FilledButton(
                      key: const Key('konfirmasi-hapus'),
                      onPressed: () => Navigator.of(dialog).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTokens.dangerRed,
                        foregroundColor: AppTokens.onPrimary,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Hapus'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return hasil ?? false;
}
