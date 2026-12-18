import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

class FormSheet extends StatelessWidget {
  const new({
    required this.judul,
    required this.child,
    required this.aksi,
    super.key,
  });

  final String judul;
  final Widget child;
  final Widget aksi;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final tinggi = MediaQuery.sizeOf(context).height * 0.92;
    final bawah = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bawah),
      child: SizedBox(
        height: tinggi - bawah,
        child: Material(
          color: AppTokens.background(brightness),
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppTokens.radiusL),
            ),
          ),
          child: Column(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) > 250) {
                    Navigator.of(context).pop();
                  }
                },
                child: Column(
                  children: [
                    const SizedBox(height: AppTokens.spaceS),
                    Container(
                      width: AppTokens.handleWidth,
                      height: AppTokens.handleHeight,
                      decoration: BoxDecoration(
                        color: AppTokens.border(brightness),
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusPill,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppTokens.headerEdge,
                        AppTokens.spaceM,
                        AppTokens.spaceS,
                        AppTokens.spaceS,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              judul,
                              style: TextStyle(
                                color: AppTokens.textPrimary(brightness),
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Tutup',
                            onPressed: () => Navigator.of(context).pop(),
                            style: IconButton.styleFrom(
                              backgroundColor: AppTokens.secondary(brightness),
                              foregroundColor: AppTokens.textPrimary(
                                brightness,
                              ),
                              fixedSize: const Size(
                                AppTokens.closeButton,
                                AppTokens.closeButton,
                              ),
                              tapTargetSize: MaterialTapTargetSize.padded,
                            ),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.headerEdge,
                  ),
                  child: child,
                ),
              ),
              SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: AppTokens.spaceS),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.headerEdge,
                    AppTokens.spaceM,
                    AppTokens.headerEdge,
                    AppTokens.spaceM,
                  ),
                  child: SizedBox(width: double.infinity, child: aksi),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LabelBidang extends StatelessWidget {
  const new(this.teks, {this.salah = false, super.key});

  final String teks;
  final bool salah;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spaceXS),
      child: Text(
        teks,
        style: TextStyle(
          color: salah
              ? AppTokens.dangerRed
              : AppTokens.textSecondary(brightness),
          fontSize: AppTokens.teksMeta,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

InputDecoration hiasanBidang({
  required Brightness brightness,
  required String petunjuk,
  required bool salah,
}) {
  final radius = BorderRadius.circular(AppTokens.radiusField);
  final garis = BorderSide(
    color: salah ? AppTokens.dangerRed : AppTokens.border(brightness),
  );
  final fokus = BorderSide(
    color: salah ? AppTokens.dangerRed : AppTokens.primaryOrange,
    width: 1.5,
  );
  return InputDecoration(
    hintText: petunjuk,
    filled: true,
    fillColor: salah
        ? AppTokens.dangerSoftTint
        : AppTokens.secondary(brightness),
    hintStyle: TextStyle(color: AppTokens.textSecondary(brightness)),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppTokens.spaceM,
      vertical: AppTokens.spaceM,
    ),
    errorStyle: const TextStyle(color: AppTokens.dangerRed),
    border: OutlineInputBorder(borderRadius: radius, borderSide: garis),
    enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: garis),
    focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: fokus),
    errorBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: AppTokens.dangerRed),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: AppTokens.dangerRed, width: 1.5),
    ),
  );
}

ButtonStyle gayaUtama() {
  return FilledButton.styleFrom(
    backgroundColor: AppTokens.primaryOrange,
    foregroundColor: AppTokens.onPrimary,
    shape: const StadiumBorder(),
    minimumSize: const Size.fromHeight(52),
    textStyle: const TextStyle(
      fontSize: AppTokens.teksIsi,
      fontWeight: FontWeight.w700,
    ),
  );
}

ButtonStyle gayaHapus() {
  return FilledButton.styleFrom(
    backgroundColor: AppTokens.dangerSoftTint,
    foregroundColor: AppTokens.dangerText,
    shape: const StadiumBorder(),
    minimumSize: const Size.fromHeight(52),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );
}
