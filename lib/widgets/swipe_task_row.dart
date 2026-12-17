import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

class SwipeTaskRow extends StatefulWidget {
  const new({
    required this.dismissKey,
    required this.selesai,
    required this.onConfirm,
    required this.child,
    this.startLabel,
    this.startIcon,
    super.key,
  });

  final Key dismissKey;
  final bool selesai;
  final ConfirmDismissCallback onConfirm;
  final Widget child;
  final String? startLabel;
  final IconData? startIcon;

  @override
  State<SwipeTaskRow> createState() => _SwipeTaskRowState();
}

class _SwipeTaskRowState extends State<SwipeTaskRow> {
  DismissDirection _arah = DismissDirection.none;
  double _progres = 0;
  bool _tercapai = false;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final aktif = _progres > 0.001 && _arah != DismissDirection.none;
    final keKanan = _arah == DismissDirection.startToEnd;

    final warna = keKanan
        ? (widget.selesai
              ? (dark ? AppTokens.courseCoolDark : AppTokens.infoSoftTint)
              : (dark ? AppTokens.darkSwipeDoneFill : AppTokens.orangeTint))
        : (dark ? AppTokens.darkSwipeDeleteFill : AppTokens.dangerSoftTint);

    final tinta = keKanan
        ? (widget.selesai
              ? AppTokens.infoBlue
              : (dark ? AppTokens.primaryOrangeDark : AppTokens.orangeTintText))
        : (dark ? AppTokens.dangerRed : AppTokens.dangerText);

    final ikon = keKanan
        ? (widget.startIcon ??
              (widget.selesai
                  ? Icons.undo_rounded
                  : Icons.check_circle_outline))
        : Icons.delete_outline;

    final label = keKanan
        ? (widget.startLabel ?? (widget.selesai ? 'Kembalikan' : 'Selesai'))
        : 'Hapus';

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      child: Stack(
        children: [
          if (aktif)
            Positioned.fill(
              child: Opacity(
                opacity: (_progres * 6).clamp(0, 1),
                child: _LatarGeser(
                  warna: warna,
                  tinta: tinta,
                  ikon: ikon,
                  label: label,
                  kiri: keKanan,
                  tercapai: _tercapai,
                ),
              ),
            ),
          Dismissible(
            key: widget.dismissKey,
            confirmDismiss: widget.onConfirm,
            onUpdate: (details) {
              if (_arah == details.direction &&
                  (_progres - details.progress).abs() < 0.005 &&
                  _tercapai == details.reached) {
                return;
              }
              setState(() {
                _arah = details.direction;
                _progres = details.progress;
                _tercapai = details.reached;
              });
            },
            background: const SizedBox.shrink(),
            secondaryBackground: const SizedBox.shrink(),
            child: aktif
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: dark ? 0.28 : 0.07,
                          ),
                          offset: Offset(keKanan ? -2 : 2, 1),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: widget.child,
                  )
                : widget.child,
          ),
        ],
      ),
    );
  }
}

class _LatarGeser extends StatelessWidget {
  const new({
    required this.warna,
    required this.tinta,
    required this.ikon,
    required this.label,
    required this.kiri,
    required this.tercapai,
  });

  final Color warna;
  final Color tinta;
  final IconData ikon;
  final String label;
  final bool kiri;
  final bool tercapai;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final atas = Color.lerp(warna, Colors.black, dark ? 0.16 : 0.045) ?? warna;
    return Container(
      alignment: kiri ? Alignment.centerLeft : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.1, 1],
          colors: [atas, warna, warna],
        ),
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: tinta.withValues(alpha: dark ? 0.22 : 0.12)),
      ),
      child: AnimatedScale(
        scale: MediaQuery.disableAnimationsOf(context)
            ? 1.0
            : tercapai
            ? 1.08
            : 0.96,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppTokens.motionFast,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, color: tinta),
            const SizedBox(height: AppTokens.spaceXS),
            Text(
              label,
              style: TextStyle(
                color: tinta,
                fontSize: AppTokens.teksKecil,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
