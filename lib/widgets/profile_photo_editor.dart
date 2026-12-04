import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:customer_gold_app/l10n/app_localizations.dart';
import 'package:customer_gold_app/provider/profile_photo_provider.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

/// Shows the Camera / Gallery / Remove bottom sheet and launches the
/// interactive circular crop/zoom/rotate editor before saving.
Future<void> showProfilePhotoPickerSheet({
  required BuildContext context,
  required WidgetRef ref,
  required AppStrings s,
  String? mobileOverride,
}) async {
  final hasCustomPhoto = ref.read(profilePhotoProvider) != null;

  final action = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetCtx) {
      return SafeArea(
        child: Container(
          margin: EdgeInsets.fromLTRB(3.w, 0, 3.w, 1.5.h),
          decoration: BoxDecoration(
            color: NachiyarColors.paper,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: NachiyarColors.gold, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: NachiyarColors.navyDeep.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22.5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 4.5,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: NachiyarGradients.goldHeader,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(5.w, 2.h, 5.w, 2.2.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: NachiyarColors.goldBorder,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      SizedBox(height: 1.6.h),
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 2.2.h,
                            decoration: BoxDecoration(
                              gradient: NachiyarGradients.magentaAccent,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          SizedBox(width: 2.5.w),
                          Expanded(
                            child: Text(
                              s.updateProfilePhoto,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.marcellus(
                                color: NachiyarColors.royalDeep,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetCtx),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: NachiyarColors.inkMuted,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.8.h),
                      _PickerOptionTile(
                        icon: Icons.photo_camera_rounded,
                        label: s.takePhoto,
                        gradient: NachiyarGradients.royalHero,
                        iconColor: NachiyarColors.goldBright,
                        onTap: () => Navigator.pop(sheetCtx, 'camera'),
                      ),
                      SizedBox(height: 1.2.h),
                      _PickerOptionTile(
                        icon: Icons.photo_library_rounded,
                        label: s.chooseFromGallery,
                        gradient: NachiyarGradients.goldButton,
                        iconColor: NachiyarColors.ink,
                        onTap: () => Navigator.pop(sheetCtx, 'gallery'),
                      ),
                      if (hasCustomPhoto) ...[
                        SizedBox(height: 1.2.h),
                        _PickerOptionTile(
                          icon: Icons.delete_outline_rounded,
                          label: s.removePhoto,
                          gradient: NachiyarGradients.magentaAccent,
                          iconColor: Colors.white,
                          isDestructive: true,
                          onTap: () => Navigator.pop(sheetCtx, 'remove'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  if (action == null || !context.mounted) return;

  if (action == 'remove') {
    await ref
        .read(profilePhotoProvider.notifier)
        .removePhoto(mobileOverride: mobileOverride);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.photoRemoved, style: GoogleFonts.hindMadurai()),
        backgroundColor: NachiyarColors.royalDeep,
      ),
    );
    return;
  }

  try {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: action == 'camera' ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 92,
      preferredCameraDevice: CameraDevice.front,
    );

    if (picked == null || !context.mounted) return;
    final rawBytes = await picked.readAsBytes();
    if (rawBytes.isEmpty || !context.mounted) return;

    final Uint8List? editedBytes = await showDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ProfilePhotoEditorDialog(imageBytes: rawBytes, s: s),
    );

    if (editedBytes == null || !context.mounted) return;

    await ref
        .read(profilePhotoProvider.notifier)
        .savePhoto(editedBytes, mobileOverride: mobileOverride);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.photoUpdated, style: GoogleFonts.hindMadurai()),
        backgroundColor: NachiyarColors.success,
      ),
    );
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.photoPickFailed, style: GoogleFonts.hindMadurai()),
        backgroundColor: NachiyarColors.error,
      ),
    );
  }
}

class _PickerOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final Color iconColor;
  final bool isDestructive;
  final VoidCallback onTap;

  const _PickerOptionTile({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.iconColor,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 1.4.h),
          decoration: BoxDecoration(
            color: isDestructive ? NachiyarColors.magentaTint : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isDestructive
                      ? NachiyarColors.magentaLine
                      : NachiyarColors.goldBorder,
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: gradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),
              SizedBox(width: 3.5.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.hindMadurai(
                    color:
                        isDestructive
                            ? NachiyarColors.magentaDeep
                            : NachiyarColors.royalDeep,
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color:
                    isDestructive
                        ? NachiyarColors.magenta
                        : NachiyarColors.goldDeep,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfilePhotoEditorDialog extends StatefulWidget {
  final Uint8List imageBytes;
  final AppStrings s;

  const _ProfilePhotoEditorDialog({required this.imageBytes, required this.s});

  @override
  State<_ProfilePhotoEditorDialog> createState() =>
      _ProfilePhotoEditorDialogState();
}

class _ProfilePhotoEditorDialogState extends State<_ProfilePhotoEditorDialog> {
  final GlobalKey _cropBoundaryKey = GlobalKey();
  final TransformationController _transformController =
      TransformationController();

  int _quarterTurns = 0;
  double _zoom = 1.0;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _transformController.addListener(_syncZoomFromController);
  }

  void _syncZoomFromController() {
    final scale = _transformController.value.getMaxScaleOnAxis().clamp(
      1.0,
      3.5,
    );
    if ((scale - _zoom).abs() > 0.02 && mounted) {
      setState(() => _zoom = scale);
    }
  }

  void _applyZoom(double targetZoom, double cropSize) {
    final current = _transformController.value.clone();
    final currentScale = current.getMaxScaleOnAxis();
    if (currentScale <= 0) return;

    final ratio = targetZoom / currentScale;
    final center = cropSize / 2;

    final tx = current.storage[12];
    final ty = current.storage[13];
    final newTx = center - (center - tx) * ratio;
    final newTy = center - (center - ty) * ratio;

    final updated =
        Matrix4.identity()
          ..translateByDouble(newTx, newTy, 0.0, 1.0)
          ..scaleByDouble(targetZoom, targetZoom, targetZoom, 1.0);

    _transformController.value = updated;
    setState(() => _zoom = targetZoom);
  }

  void _rotateRight() {
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
      _transformController.value = Matrix4.identity();
      _zoom = 1.0;
    });
  }

  void _resetTransform() {
    setState(() {
      _quarterTurns = 0;
      _transformController.value = Matrix4.identity();
      _zoom = 1.0;
    });
  }

  Future<void> _captureAndSave() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _cropBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        if (mounted) Navigator.pop(context);
        return;
      }
      final ui.Image captured = await boundary.toImage(pixelRatio: 1.6);
      final ByteData? byteData = await captured.toByteData(
        format: ui.ImageByteFormat.png,
      );
      captured.dispose();

      if (byteData != null && mounted) {
        Navigator.pop(context, byteData.buffer.asUint8List());
      } else if (mounted) {
        setState(() => _isSaving = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _transformController.removeListener(_syncZoomFromController);
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final cropSize = math.min(media.width * 0.72, 270.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
      child: Container(
        decoration: BoxDecoration(
          color: NachiyarColors.paper,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: NachiyarColors.gold, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: NachiyarColors.navyDeep.withValues(alpha: 0.35),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.5),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Top Navy Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 4.5.w,
                    vertical: 1.6.h,
                  ),
                  decoration: const BoxDecoration(
                    gradient: NachiyarGradients.navyChrome,
                    border: Border(
                      bottom: BorderSide(color: NachiyarColors.gold, width: 2),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.crop_rounded,
                        color: NachiyarColors.goldBright,
                        size: 20,
                      ),
                      SizedBox(width: 2.5.w),
                      Expanded(
                        child: Text(
                          widget.s.editPhoto,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.marcellus(
                            color: NachiyarColors.goldCard,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _isSaving ? null : () => Navigator.pop(context),
                        child: const Icon(
                          Icons.close_rounded,
                          color: NachiyarColors.goldCard,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(4.5.w, 2.h, 4.5.w, 2.2.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.s.adjustPhotoHint,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.hindMadurai(
                          color: NachiyarColors.inkMuted,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 1.6.h),

                      /// Interactive Circular Crop Canvas
                      Container(
                        width: cropSize,
                        height: cropSize,
                        decoration: BoxDecoration(
                          color: NachiyarColors.navyDeep,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: NachiyarColors.gold,
                            width: 1.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.5),
                          child: Stack(
                            children: [
                              RepaintBoundary(
                                key: _cropBoundaryKey,
                                child: Container(
                                  width: cropSize,
                                  height: cropSize,
                                  color: NachiyarColors.navyDeep,
                                  child: InteractiveViewer(
                                    transformationController:
                                        _transformController,
                                    minScale: 1.0,
                                    maxScale: 3.5,
                                    boundaryMargin: EdgeInsets.all(
                                      cropSize * 0.6,
                                    ),
                                    child: SizedBox(
                                      width: cropSize,
                                      height: cropSize,
                                      child: RotatedBox(
                                        quarterTurns: _quarterTurns,
                                        child: Image.memory(
                                          widget.imageBytes,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    painter: _CircularCropMaskPainter(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 1.4.h),

                      /// Zoom Slider
                      Row(
                        children: [
                          const Icon(
                            Icons.zoom_out_rounded,
                            color: NachiyarColors.inkMuted,
                            size: 20,
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: NachiyarColors.gold,
                                inactiveTrackColor: NachiyarColors.line,
                                thumbColor: NachiyarColors.royalMid,
                                overlayColor: NachiyarColors.gold.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                              child: Slider(
                                value: _zoom.clamp(1.0, 3.5),
                                min: 1.0,
                                max: 3.5,
                                onChanged: (val) => _applyZoom(val, cropSize),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.zoom_in_rounded,
                            color: NachiyarColors.royalMid,
                            size: 20,
                          ),
                        ],
                      ),

                      /// Rotate & Reset Tools
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: OutlinedButton.icon(
                              onPressed: _isSaving ? null : _rotateRight,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: NachiyarColors.royalDeep,
                                side: const BorderSide(
                                  color: NachiyarColors.goldBorder,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.5.w,
                                  vertical: 0.8.h,
                                ),
                              ),
                              icon: const Icon(
                                Icons.rotate_right_rounded,
                                size: 18,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  widget.s.rotate,
                                  style: GoogleFonts.hindMadurai(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Flexible(
                            child: OutlinedButton.icon(
                              onPressed: _isSaving ? null : _resetTransform,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: NachiyarColors.inkMuted,
                                side: const BorderSide(
                                  color: NachiyarColors.line,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.5.w,
                                  vertical: 0.8.h,
                                ),
                              ),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  widget.s.reset,
                                  style: GoogleFonts.hindMadurai(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 1.8.h),

                      /// Cancel & Save Buttons
                      Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: OutlinedButton(
                              onPressed:
                                  _isSaving
                                      ? null
                                      : () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: NachiyarColors.inkMuted,
                                side: const BorderSide(
                                  color: NachiyarColors.line,
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 1.35.h),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  widget.s.cancel,
                                  style: GoogleFonts.hindMadurai(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            flex: 6,
                            child: GestureDetector(
                              onTap: _isSaving ? null : _captureAndSave,
                              child: GoldShimmerSweep(
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 1.35.h,
                                    horizontal: 2.5.w,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    gradient: NachiyarGradients.goldButton,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: NachiyarColors.goldDeep,
                                      width: 1.2,
                                    ),
                                  ),
                                  child:
                                      _isSaving
                                          ? const GoldButtonLoader()
                                          : FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.cloud_upload_rounded,
                                                  color: NachiyarColors.ink,
                                                  size: 18,
                                                ),
                                                SizedBox(width: 1.5.w),
                                                Text(
                                                  widget.s.savePhoto,
                                                  style:
                                                      GoogleFonts.hindMadurai(
                                                        color:
                                                            NachiyarColors.ink,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 14.sp,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircularCropMaskPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 8;

    final overlayPath =
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
          ..addOval(Rect.fromCircle(center: center, radius: radius));

    final overlayPaint =
        Paint()..color = NachiyarColors.navyDeep.withValues(alpha: 0.56);
    canvas.drawPath(overlayPath, overlayPaint);

    final ringPaint =
        Paint()
          ..color = NachiyarColors.goldBright
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4;
    canvas.drawCircle(center, radius, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
