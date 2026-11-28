/// 玩家头像：
/// - 有皮肤地址（skinUrl）时，下载 64×64 皮肤贴图并裁剪「头部正面」8×8 区域放大展示；
/// - 无皮肤（离线账号、或皮肤获取失败）时，内置绘制近似像素风的默认头像：
///   按账号 UUID 稳定地随机分配「史蒂夫」或「艾利克斯」。
/// 头像仅做展示用，与皮肤 / 材质加载无关。
library;

import 'dart:io' show HttpClient, HttpException;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// 玩家圆形头像组件。
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.uuid,
    this.skinUrl,
    this.size = 44,
  });

  /// 玩家 UUID（决定默认皮肤头像用史蒂夫还是艾利克斯）。
  final String uuid;

  /// 皮肤贴图地址；为 null 时使用默认皮肤头像。
  final String? skinUrl;

  /// 头像边长（正方形）。
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (skinUrl != null && skinUrl!.isNotEmpty) {
      content = _SkinHeadView(url: skinUrl!, size: size);
    } else {
      content = _DefaultFaceArt(uuid: uuid, size: size);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 5),
      child: SizedBox(width: size, height: size, child: content),
    );
  }
}

/// 皮肤贴图内存缓存（url → 已解码图像），避免列表滚动反复下载。
final Map<String, ui.Image> _skinCache = <String, ui.Image>{};

/// 从皮肤 URL 加载并裁剪头部正面。
class _SkinHeadView extends StatefulWidget {
  const _SkinHeadView({required this.url, required this.size});

  final String url;
  final double size;

  @override
  State<_SkinHeadView> createState() => _SkinHeadViewState();
}

class _SkinHeadViewState extends State<_SkinHeadView> {
  ui.Image? _image;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_SkinHeadView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _load();
  }

  Future<void> _load() async {
    final cached = _skinCache[widget.url];
    if (cached != null) {
      setState(() => _image = cached);
      return;
    }
    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(widget.url));
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final bytes = await consolidateHttpClientResponseBytes(response);
      await client.close();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      _skinCache[widget.url] = frame.image;
      if (mounted) setState(() => _image = frame.image);
    } catch (_) {
      // 下载 / 解码失败：回退到默认皮肤头像。
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return _DefaultFaceArt(uuid: widget.url, size: widget.size);
    final image = _image;
    return Stack(
      fit: StackFit.expand,
      children: [
        // 加载中的占位底色。
        ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest),
        if (image != null)
          CustomPaint(painter: _SkinHeadPainter(image: image)),
      ],
    );
  }
}

/// 把皮肤 8×8 头部区域（64×64 贴图中 (8,8) 起的 8×8 像素）放大到整个画布。
/// legacy 64×32 皮肤头部区域坐标相同。
class _SkinHeadPainter extends CustomPainter {
  const _SkinHeadPainter({required this.image});

  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    final src = const Rect.fromLTWH(8, 8, 8, 8);
    final dst = Offset.zero & size;
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    canvas.drawImageRect(image, src, dst, paint);
  }

  @override
  bool shouldRepaint(_SkinHeadPainter oldDelegate) =>
      oldDelegate.image != image;
}

/// 内置默认皮肤头像（近似像素风）：史蒂夫 / 艾利克斯二选一，
/// 按 UUID 最后一位的奇偶稳定分配——离线玩家看起来是「随机」的，
/// 且同一玩家在重启后头像保持不变。
class _DefaultFaceArt extends StatelessWidget {
  const _DefaultFaceArt({required this.uuid, required this.size});

  final String uuid;
  final double size;

  bool get _isAlex {
    if (uuid.isEmpty) return false;
    final code = uuid.codeUnitAt(uuid.length - 1);
    // 16 进制字符的奇偶：数字与 a-f 的 Unicode 奇偶即对应 hex 值奇偶。
    return (code & 1) == 1;
  }

  @override
  Widget build(BuildContext context) {
    final grid = _isAlex ? _alexGrid : _steveGrid;
    final palette = _isAlex ? _alexPalette : _stevePalette;
    return CustomPaint(
      size: Size.square(size),
      painter: _PixelFacePainter(grid: grid, palette: palette),
    );
  }
}

const List<String> _steveGrid = [
  'HHHHHHHH',
  'HHHHHHHH',
  'HSSSSSSH',
  'SSSSSSSS',
  'SWISSIWS',
  'SSSDDSSS',
  'SSSMMSSS',
  'SSSSSSSS',
];

const Map<String, Color> _stevePalette = {
  'H': Color(0xFF33221A), // 头发（深棕）
  'S': Color(0xFFB4886B), // 皮肤
  'D': Color(0xFF9C7150), // 鼻部阴影
  'W': Color(0xFFFFFFFF), // 眼白
  'I': Color(0xFF4A3FA3), // 虹膜（蓝紫）
  'M': Color(0xFF7A5342), // 嘴
};

const List<String> _alexGrid = [
  'HHHHHHHH',
  'HHHHHSSS',
  'HSSSSSSS',
  'SSSSSSSS',
  'SWISSIWS',
  'SSSDDSSS',
  'SSSMMSSS',
  'SSSSSSSS',
];

const Map<String, Color> _alexPalette = {
  'H': Color(0xFFC77E3F), // 头发（姜黄）
  'S': Color(0xFFEFC19B), // 皮肤（偏浅）
  'D': Color(0xFFD8A87F), // 鼻部阴影
  'W': Color(0xFFFFFFFF), // 眼白
  'I': Color(0xFF5E8E3E), // 虹膜（绿）
  'M': Color(0xFFC09A77), // 嘴
};

/// 逐像素绘制 8×8 面部。
class _PixelFacePainter extends CustomPainter {
  const _PixelFacePainter({required this.grid, required this.palette});

  final List<String> grid;
  final Map<String, Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 8;
    final paint = Paint()..isAntiAlias = false;
    for (var row = 0; row < 8; row++) {
      for (var col = 0; col < 8; col++) {
        final ch = grid[row][col];
        paint.color = palette[ch] ?? const Color(0xFF000000);
        canvas.drawRect(
          Rect.fromLTWH(col * cell, row * cell, cell + 0.01, cell + 0.01),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PixelFacePainter oldDelegate) =>
      oldDelegate.grid != grid || oldDelegate.palette != palette;
}
