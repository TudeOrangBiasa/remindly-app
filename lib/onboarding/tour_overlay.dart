import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/form_sheet.dart';

class TourStep {
  const new({
    required this.judul,
    required this.isi,
    this.targetKey,
    this.labelAksi = 'Lanjut',
    this.onAksi,
    this.bisaLewatiLangkah = false,
    this.isIzin = false,
  });

  final String judul;
  final String isi;
  final GlobalKey? targetKey;
  final String labelAksi;
  final Future<void> Function()? onAksi;
  final bool bisaLewatiLangkah;
  final bool isIzin;
}

class TourOverlay extends StatelessWidget {
  const new({
    required this.step,
    required this.rect,
    required this.index,
    required this.total,
    required this.onLanjut,
    required this.onLewatiTur,
    this.onLewatiLangkah,
    this.onIzinkan,
    super.key,
  });

  final TourStep step;
  final RRect? rect;
  final int index;
  final int total;
  final VoidCallback onLanjut;
  final VoidCallback onLewatiTur;
  final VoidCallback? onLewatiLangkah;
  final VoidCallback? onIzinkan;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final ukuran = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _DimPainter(rect),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + AppTokens.spaceS,
          right: AppTokens.spaceM,
          child: TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size(
                AppTokens.touchTarget,
                AppTokens.touchTarget,
              ),
            ),
            onPressed: onLewatiTur,
            child: const Text('Lewati tur'),
          ),
        ),
        _posisiKartu(ukuran, brightness),
      ],
    );
  }

  Widget _posisiKartu(Size ukuran, Brightness brightness) {
    final lebar = math.min<double>(320, ukuran.width - 32);
    final kartu = _kartu(brightness, lebar);
    final target = rect;
    if (target == null) {
      return Positioned.fill(
        child: Center(
          child: SizedBox(width: lebar, child: kartu),
        ),
      );
    }
    final kiri = (target.center.dx - lebar / 2).clamp(
      AppTokens.spaceM,
      ukuran.width - lebar - AppTokens.spaceM,
    );
    const perkiraanTinggi = 230.0;
    var atas = target.bottom + AppTokens.spaceM;
    if (atas + perkiraanTinggi > ukuran.height - AppTokens.spaceM) {
      atas = target.top - AppTokens.spaceM - perkiraanTinggi;
    }
    if (atas < AppTokens.spaceM) atas = AppTokens.spaceM;
    return Positioned(left: kiri, top: atas, width: lebar, child: kartu);
  }

  Widget _kartu(Brightness brightness, double lebar) {
    final isiKartu = step.isIzin ? _isiIzin(brightness) : _isiBiasa(brightness);
    return Material(
      color: AppTokens.card(brightness),
      elevation: 8,
      borderRadius: BorderRadius.circular(AppTokens.radiusL),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceM),
        child: isiKartu,
      ),
    );
  }

  Widget _isiBiasa(Brightness brightness) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Langkah ${index + 1} dari $total',
          style: const TextStyle(
            color: AppTokens.primaryOrange,
            fontSize: AppTokens.teksMeta,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppTokens.spaceS),
        Text(
          step.judul,
          style: TextStyle(
            color: AppTokens.textPrimary(brightness),
            fontSize: AppTokens.teksIsi + 2,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppTokens.spaceXS),
        Text(
          step.isi,
          style: TextStyle(
            color: AppTokens.textSecondary(brightness),
            fontSize: AppTokens.teksMeta,
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppTokens.spaceM),
        if (onLewatiLangkah != null) ...[
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTokens.primaryOrange,
              foregroundColor: AppTokens.onPrimary,
              shape: const StadiumBorder(),
              minimumSize: const Size.fromHeight(AppTokens.touchTarget),
              textStyle: const TextStyle(
                fontSize: AppTokens.teksIsi,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: onLanjut,
            child: Text(step.labelAksi),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppTokens.textSecondary(brightness),
              minimumSize: const Size.fromHeight(AppTokens.touchTarget),
            ),
            onPressed: onLewatiLangkah,
            child: const Text('Lewati langkah ini'),
          ),
        ] else
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTokens.primaryOrange,
                foregroundColor: AppTokens.onPrimary,
                shape: const StadiumBorder(),
                minimumSize: const Size(112, AppTokens.touchTarget),
                textStyle: const TextStyle(
                  fontSize: AppTokens.teksIsi,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: onLanjut,
              child: Text(step.labelAksi),
            ),
          ),
      ],
    );
  }

  Widget _isiIzin(Brightness brightness) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppTokens.primaryOrange,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_rounded,
              size: 32,
              color: AppTokens.darkBackground,
            ),
          ),
        ),
        const SizedBox(height: AppTokens.spaceM),
        Text(
          step.judul,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTokens.textPrimary(brightness),
            fontSize: AppTokens.teksIsi + 2,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppTokens.spaceXS),
        Text(
          step.isi,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTokens.textSecondary(brightness),
            fontSize: AppTokens.teksMeta,
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppTokens.spaceM),
        FilledButton(
          style: gayaUtama(),
          onPressed: onIzinkan,
          child: const Text('Izinkan notifikasi'),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: AppTokens.textSecondary(brightness),
            minimumSize: const Size.fromHeight(AppTokens.touchTarget),
          ),
          onPressed: onLanjut,
          child: const Text('Lewati dulu'),
        ),
      ],
    );
  }
}

class _DimPainter extends CustomPainter {
  const new(this.hole);

  final RRect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final cat = Paint()..color = Colors.black.withValues(alpha: 0.72);
    final rect = Offset.zero & size;
    final lubang = hole;
    if (lubang == null) {
      canvas.drawRect(rect, cat);
      return;
    }
    final jalur = Path()..addRRect(lubang);
    canvas
      ..saveLayer(rect, Paint())
      ..drawRect(rect, cat)
      ..drawPath(jalur, Paint()..blendMode = BlendMode.clear)
      ..restore();
    final garis = Paint()
      ..color = AppTokens.primaryOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(lubang, garis);
  }

  @override
  bool shouldRepaint(_DimPainter oldDelegate) => oldDelegate.hole != hole;
}
