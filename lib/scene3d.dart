import 'dart:math';

import 'package:flutter/material.dart';

import 'game.dart';

// ===================== رياضيات ثلاثية الأبعاد =====================

class V3 {
  const V3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;

  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double s) => V3(x * s, y * s, z * s);

  double dot(V3 o) => x * o.x + y * o.y + z * o.z;

  V3 get normalized {
    final l = sqrt(x * x + y * y + z * z);
    return l == 0 ? this : V3(x / l, y / l, z / l);
  }
}

V3 _rotY(V3 p, double a) {
  final c = cos(a);
  final s = sin(a);
  return V3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c);
}

V3 _rotX(V3 p, double a) {
  final c = cos(a);
  final s = sin(a);
  return V3(p.x, p.y * c - p.z * s, p.y * s + p.z * c);
}

class Box3 {
  const Box3(this.center, this.size, this.color, {this.ry = 0});
  final V3 center;
  final V3 size;
  final Color color;
  final double ry;
}

class _Cam {
  _Cam(this.yaw, this.pitch, this.zoom, this.w, this.h);
  final double yaw;
  final double pitch;
  final double zoom;
  final double w;
  final double h;

  static const double _dist = 46;

  V3 view(V3 p) {
    final q = _rotX(_rotY(p, yaw), pitch);
    return V3(q.x, q.y, q.z + _dist);
  }

  V3 viewDir(V3 n) => _rotX(_rotY(n, yaw), pitch);

  Offset project(V3 q) {
    final f = min(w, h) * 0.95 * zoom;
    return Offset(w / 2 + f * q.x / q.z, h * 0.6 - f * q.y / q.z);
  }
}

class _Poly {
  _Poly(this.pts, this.depth, this.color);
  final List<Offset> pts;
  final double depth;
  final Color color;
}

/// الإضاءة: تتغير مع ساعة الجهاز (شروق وغروب وليل).
class _Light {
  _Light(this.dir, this.ambient, this.diffuse, this.daylight);
  final V3 dir;
  final double ambient;
  final double diffuse;
  final double daylight;

  Color shade(Color c, V3 n) {
    final k = (ambient + diffuse * max(0.0, n.dot(dir))).clamp(0.0, 1.0).toDouble();
    final lit = Color.lerp(Colors.black, c, k)!;
    // في الليل تميل الألوان إلى الأزرق الداكن
    return Color.lerp(const Color(0xFF14213D), lit, 0.5 + 0.5 * daylight)!;
  }
}

// ===================== ألوان المدينة =====================

const Color _wall = Color(0xFFEDE3CC);
const Color _wall2 = Color(0xFFE6D3AE);
const Color _roofC = Color(0xFFC9B79A);
const Color _blueDoor = Color(0xFF1F5FA8);
const Color _glass = Color(0xFF4E6A7A);
const Color _litWin = Color(0xFFFFD27A);
const Color _white = Color(0xFFF4F1EA);
const Color _green = Color(0xFF2E7D32);
const Color _gold = Color(0xFFD4A437);
const Color _tankC = Color(0xFF8FA3AD);
const Color _asphalt = Color(0xFF3C3F44);
const Color _sidewalk = Color(0xFFD9CFBE);
const Color _sand = Color(0xFFD9BC8A);
const Color _sandDark = Color(0xFFB8945E);
const Color _ocean = Color(0xFF2B7BB9);
const Color _trunk = Color(0xFF7A5A3C);
const Color _frond = Color(0xFF3E8E41);
const Color _beige = Color(0xFFE6D2A8);
const Color _orange = Color(0xFFE08A2E);
const Color _red = Color(0xFFC62828);

const List<double> _lampXs = <double>[-24, -12, 0, 12, 24];

// ===================== الأشخاص والسيارات =====================

class _Npc {
  _Npc(this.x0, this.z, this.dir, this.speed, this.top, this.skin, this.female, this.scale, this.phase);
  final double x0;
  final double z;
  final double dir;
  final double speed;
  final Color top;
  final Color skin;
  final bool female;
  final double scale;
  final double phase;
}

List<_Npc> _makeNpcs() {
  const robes = [Color(0xFFF5F5F5), Color(0xFF1565C0), Color(0xFF2E7D32), Color(0xFFC8B68A), Color(0xFF546E7A)];
  const melhfa = [Color(0xFFC2185B), Color(0xFF7B1FA2), Color(0xFFF9A825), Color(0xFFE65100), Color(0xFF00897B)];
  const skins = [Color(0xFF8D5524), Color(0xFFA0522D), Color(0xFF6B3E26), Color(0xFF5C3A21)];
  final r = Random(11);
  return List.generate(10, (i) {
    final female = i % 3 == 1;
    final child = i % 5 == 4;
    return _Npc(
      r.nextDouble() * 56 - 28,
      i.isEven ? 1.8 : -1.8,
      i % 3 == 0 ? -1.0 : 1.0,
      0.6 + r.nextDouble() * 0.7,
      female ? melhfa[i % melhfa.length] : robes[i % robes.length],
      skins[i % skins.length],
      female,
      child ? 0.62 : 1.0,
      r.nextDouble() * 10,
    );
  });
}

final List<_Npc> _npcs = _makeNpcs();

class _Car {
  _Car(this.x0, this.z, this.dir, this.speed, this.color);
  final double x0;
  final double z;
  final double dir;
  final double speed;
  final Color color;
}

final List<_Car> _cars = [
  _Car(-20, 0.55, 1, 2.2, const Color(0xFFF5F5F5)),
  _Car(-4, 0.55, 1, 2.0, const Color(0xFFF2C230)),
  _Car(10, -0.55, -1, 2.4, const Color(0xFF1565C0)),
  _Car(24, -0.55, -1, 1.9, const Color(0xFFF5F5F5)),
  _Car(-26, 0.55, 1, 2.1, const Color(0xFFF2C230)),
];

double _wrap(double v) => ((v + 28) % 56 + 56) % 56 - 28;

// ===================== مواقع المدينة =====================

V3 houseSpot(String name) => switch (name) {
      'توجنين' => const V3(-16, 0, 12),
      'السبخة' => const V3(-8, 0, 12),
      'عرفات' => const V3(0, 0, 12),
      'الميناء' => const V3(8, 0, 12),
      'دار النعيم' => const V3(-8, 0, -12),
      'تفرغ زينة' => const V3(8, 0, -12),
      _ => const V3(0, 0, 12),
    };

V3 _front(V3 p) => V3(p.x, 0, p.z + 2.5);

/// المكان الذي يذهب إليه الشخص عند تنفيذ النشاط.
V3 placeFor(Activity a, GameState g) {
  var act = a;
  if (g.blockReason(a, jobTarget: g.applyTarget, houseTarget: g.moveTarget) != null) {
    act = Activity.rest;
  }
  switch (act) {
    case Activity.rest:
      return _front(houseSpot(g.home.name));
    case Activity.overtime:
      if (g.career == null) return _front(houseSpot(g.home.name));
      return g.career!.formal ? const V3(18, 0, -10) : const V3(-18, 0, -3);
    case Activity.sideHustle:
      return const V3(-10, 0, 1);
    case Activity.study:
    case Activity.course:
      return const V3(-4, 0, -17);
    case Activity.doctor:
      return const V3(14, 0, -1.5);
    case Activity.familyVisit:
      return const V3(-22, 0, 16);
    case Activity.applyJob:
      return const V3(16, 0, 3);
    case Activity.moveHouse:
      final target = g.moveTarget ?? g.home;
      return _front(houseSpot(target.name));
    case Activity.marry:
      return const V3(0, 0, 0);
  }
}

// ===================== الودجت =====================

class City3D extends StatefulWidget {
  const City3D({
    super.key,
    required this.game,
    required this.target,
    required this.version,
  });

  final GameState game;
  final V3 target;
  final int version;

  @override
  State<City3D> createState() => _City3DState();
}

class _City3DState extends State<City3D> with TickerProviderStateMixin {
  late final AnimationController _clock;
  late final AnimationController _walk;

  V3 _from = const V3(0, 0, 0);
  V3 _to = const V3(0, 0, 0);
  double _facing = 0;

  double _yaw = 0.7;
  double _pitch = 0.6;
  double _zoom = 1.0;
  double _baseZoom = 1.0;

  @override
  void initState() {
    super.initState();
    _from = widget.target;
    _to = widget.target;
    _clock = AnimationController(vsync: this, duration: const Duration(seconds: 10))
      ..repeat();
    _walk = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  }

  @override
  void didUpdateWidget(covariant City3D old) {
    super.didUpdateWidget(old);
    if (old.version != widget.version) {
      final cur = _currentPos();
      final dx = widget.target.x - cur.x;
      final dz = widget.target.z - cur.z;
      if (dx.abs() + dz.abs() > 0.05) _facing = atan2(dx, dz);
      _from = cur;
      _to = widget.target;
      _walk.forward(from: 0);
    }
  }

  V3 _currentPos() {
    final t = Curves.easeInOut.transform(_walk.value);
    return _from + (_to - _from) * t;
  }

  @override
  void dispose() {
    _clock.dispose();
    _walk.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: (_) {
        _baseZoom = _zoom;
      },
      onScaleUpdate: (d) {
        setState(() {
          _yaw += d.focalPointDelta.dx * 0.01;
          _pitch = (_pitch + d.focalPointDelta.dy * 0.006).clamp(0.2, 1.3).toDouble();
          _zoom = (_baseZoom * d.scale).clamp(0.7, 2.2).toDouble();
        });
      },
      child: CustomPaint(
        size: Size.infinite,
        painter: CityPainter(
          game: widget.game,
          yaw: _yaw,
          pitch: _pitch,
          zoom: _zoom,
          clock: _clock,
          walk: _walk,
          from: _from,
          to: _to,
          facing: _facing,
          repaint: Listenable.merge([_clock, _walk]),
        ),
      ),
    );
  }
}

// ===================== الرسم =====================

class CityPainter extends CustomPainter {
  CityPainter({
    required this.game,
    required this.yaw,
    required this.pitch,
    required this.zoom,
    required this.clock,
    required this.walk,
    required this.from,
    required this.to,
    required this.facing,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final GameState game;
  final double yaw;
  final double pitch;
  final double zoom;
  final AnimationController clock;
  final AnimationController walk;
  final V3 from;
  final V3 to;
  final double facing;

  static const List<(List<int>, V3)> _faceDefs = [
    ([4, 5, 7, 6], V3(0, 0, 1)),
    ([0, 1, 3, 2], V3(0, 0, -1)),
    ([2, 3, 7, 6], V3(0, 1, 0)),
    ([0, 1, 5, 4], V3(0, -1, 0)),
    ([1, 3, 7, 5], V3(1, 0, 0)),
    ([0, 2, 6, 4], V3(-1, 0, 0)),
  ];

  @override
  bool shouldRepaint(covariant CityPainter old) => true;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cam = _Cam(yaw, pitch, zoom, w, h);
    final now = DateTime.now();
    final hour = now.hour + now.minute / 60.0;
    final secs = now.millisecondsSinceEpoch / 1000.0;

    // الشمس تمر في السماء من الشروق إلى الغروب
    final sunE = sin(pi * (hour - 6) / 12);
    final daylight = ((sunE + 0.15) / 0.3).clamp(0.0, 1.0).toDouble();
    final night = daylight < 0.35;
    final az = pi * (hour - 6) / 12;
    final dir = V3(-cos(az) * 0.7, max(sunE, 0.15), 0.5).normalized;
    final hazeFactor = game.isHarmattan ? 0.6 : 1.0;
    final light = _Light(dir, 0.2 + 0.3 * daylight, max(sunE, 0.0) * 0.8 * hazeFactor, daylight);

    _sky(canvas, size, sunE, daylight, night, az, secs);

    // ---------- الأرض ----------
    Color up(Color c) => light.shade(c, const V3(0, 1, 0));

    _quad(canvas, cam, const [V3(-34, 0, -34), V3(34, 0, -34), V3(34, 0, 22), V3(-34, 0, 22)], up(_sand));
    for (var i = 0; i < 36; i++) {
      final cx = (i * 13.7) % 56 - 28;
      final cz = (i * 7.3) % 40 - 22;
      _quad(
        canvas,
        cam,
        [V3(cx, 0.005, cz), V3(cx + 3, 0.005, cz + 0.6), V3(cx + 4, 0.005, cz + 3), V3(cx + 0.5, 0.005, cz + 3.4)],
        Color.lerp(up(_sand), up(_sandDark), 0.35)!,
      );
    }

    // المحيط وأمواجه والزبد عند الشاطئ
    _quad(canvas, cam, const [V3(-34, 0.01, 22), V3(34, 0.01, 22), V3(34, 0.01, 34), V3(-34, 0.01, 34)], up(_ocean));
    for (var k = 0; k < 10; k++) {
      final z0 = 23.5 + k * 1.1;
      final off = (secs * 1.5 + k * 5.3) % 16 - 8;
      _quad(
        canvas,
        cam,
        [V3(off - 6, 0.02, z0), V3(off + 6, 0.02, z0), V3(off + 6, 0.02, z0 + 0.25), V3(off - 6, 0.02, z0 + 0.25)],
        const Color(0x33FFFFFF),
      );
    }
    _quad(canvas, cam, const [V3(-34, 0.03, 21.6), V3(34, 0.03, 21.6), V3(34, 0.03, 22.4), V3(-34, 0.03, 22.4)],
        const Color(0xAAFFFFFF));

    // الطريق والأرصفة وخطوط الوسط
    _quad(canvas, cam, const [V3(-30, 0.02, -1.2), V3(30, 0.02, -1.2), V3(30, 0.02, 1.2), V3(-30, 0.02, 1.2)],
        up(_asphalt));
    _quad(canvas, cam, const [V3(-30, 0.03, -2.4), V3(30, 0.03, -2.4), V3(30, 0.03, -1.2), V3(-30, 0.03, -1.2)],
        up(_sidewalk));
    _quad(canvas, cam, const [V3(-30, 0.03, 1.2), V3(30, 0.03, 1.2), V3(30, 0.03, 2.4), V3(-30, 0.03, 2.4)],
        up(_sidewalk));
    for (var x = -29.0; x < 30; x += 4) {
      _quad(
        canvas,
        cam,
        [V3(x, 0.04, -0.06), V3(x + 2, 0.04, -0.06), V3(x + 2, 0.04, 0.06), V3(x, 0.04, 0.06)],
        up(const Color(0xFFEFEFEF)),
      );
    }
    if (game.isRainy) {
      for (var i = 0; i < 6; i++) {
        final px = (i * 9.1) % 50 - 25;
        _quad(
          canvas,
          cam,
          [V3(px, 0.05, -0.8), V3(px + 3, 0.05, -0.8), V3(px + 3, 0.05, 0.6), V3(px, 0.05, 0.6)],
          const Color(0x553E7FA8),
        );
      }
    }

    // ---------- الحركة ----------
    final moving = walk.isAnimating;
    final swing = moving ? sin(walk.value * pi * 8) * 0.35 : 0.0;
    final bob = moving ? sin(walk.value * pi * 8).abs() * 0.1 : sin(secs * 2) * 0.015;
    final pos = from + (to - from) * Curves.easeInOut.transform(walk.value);

    final boxes = _scene(pos, facing, bob, swing, secs, daylight, night);

    // ---------- الظلال (في النهار فقط) ----------
    if (daylight > 0.2 && dir.y > 0.2) {
      const shadowCol = Color(0x55000000);
      for (final b in boxes) {
        if (b.size.y < 1.4 || b.size.x < 0.9) continue;
        final top = b.center.y + b.size.y / 2;
        final sx = (-dir.x / dir.y * top).clamp(-12.0, 12.0).toDouble();
        final sz = (-dir.z / dir.y * top).clamp(-12.0, 12.0).toDouble();
        final hx = b.size.x / 2;
        final hz = b.size.z / 2;
        final cx = b.center.x;
        final cz = b.center.z;
        final base = [
          V3(cx - hx, 0.03, cz - hz),
          V3(cx + hx, 0.03, cz - hz),
          V3(cx + hx, 0.03, cz + hz),
          V3(cx - hx, 0.03, cz + hz),
        ];
        _quad(canvas, cam, base, shadowCol);
        _quad(canvas, cam, [for (final p in base) V3(p.x + sx, 0.03, p.z + sz)], shadowCol);
      }
    }

    // ---------- المجسمات مرتبة من الأبعد إلى الأقرب ----------
    final polys = <_Poly>[];
    for (final b in boxes) {
      _addBox(b, cam, polys, light);
    }
    polys.sort((a, b) => b.depth.compareTo(a.depth));
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = Colors.black12;
    for (final p in polys) {
      final path = Path()..moveTo(p.pts[0].dx, p.pts[0].dy);
      for (var i = 1; i < p.pts.length; i++) {
        path.lineTo(p.pts[i].dx, p.pts[i].dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = p.color);
      canvas.drawPath(path, edge);
    }

    // ---------- توهج أعمدة الإنارة ليلًا ----------
    if (night) {
      final glow = Paint()
        ..color = const Color(0x66FFD27A)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10);
      for (final x in _lampXs) {
        for (final z in const [-1.8, 1.8]) {
          final o = cam.project(cam.view(V3(x, 4.2, z)));
          canvas.drawCircle(o, min(w, h) * 0.06 * zoom, glow);
        }
      }
    }

    // ---------- الطقس ----------
    if (game.isHarmattan) _dust(canvas, size, secs);
    if (game.isRainy) _rain(canvas, size, secs);
  }

  void _sky(Canvas canvas, Size size, double sunE, double daylight, bool night, double az, double secs) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final dusk = max(0.0, 1.0 - sunE.abs() / 0.22);

    var top = Color.lerp(const Color(0xFF0B1B3A), const Color(0xFF3F8FD2), daylight)!;
    var bot = Color.lerp(const Color(0xFF1B2A4A), const Color(0xFFF7E3BC), daylight)!;
    bot = Color.lerp(bot, const Color(0xFFFF8A4C), dusk * 0.7)!;
    if (game.isHarmattan) bot = Color.lerp(bot, const Color(0xFFE8C98F), 0.45)!;
    if (game.isRainy) {
      top = Color.lerp(top, const Color(0xFF6B7784), 0.6)!;
      bot = Color.lerp(bot, const Color(0xFF9AA5AE), 0.5)!;
    }
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bot],
        ).createShader(rect),
    );

    if (night) {
      final a = (1 - daylight).clamp(0.0, 1.0).toDouble();
      for (var i = 0; i < 70; i++) {
        final x = (i * 0.6180339 * w) % w;
        final y = (i * 0.3819660 * h * 0.6) % (h * 0.6);
        final twinkle = 0.6 + 0.4 * sin(secs * 2 + i);
        canvas.drawCircle(Offset(x, y), 1.0, Paint()..color = Color.fromRGBO(255, 255, 255, a * twinkle));
      }
      final mo = Offset(w * 0.2, h * 0.16);
      canvas.drawCircle(
        mo,
        16,
        Paint()
          ..color = const Color(0x55FFF6D0)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawCircle(mo, 11, Paint()..color = const Color(0xFFF3F1DC));
    }

    if (daylight > 0.05) {
      final sp = Offset(w * (0.5 - 0.35 * cos(az)), h * (0.5 - 0.42 * max(sunE, 0.0)));
      canvas.drawCircle(
        sp,
        26,
        Paint()
          ..color = Color.fromRGBO(255, 230, 140, 0.35 * daylight)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawCircle(
        sp,
        16,
        Paint()..color = game.isHarmattan ? const Color(0xFFFFE9A6) : const Color(0xFFFFD54F),
      );
    }

    if (!night && !game.isHarmattan) {
      for (var i = 0; i < 4; i++) {
        final x = ((i * 0.27 * w + secs * 5) % (w + 120)) - 60;
        final y = h * (0.12 + 0.07 * i);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 70 + i * 12.0, height: 18),
          Paint()
            ..color = Color.fromRGBO(255, 255, 255, 0.6 * daylight)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4),
        );
      }
    }
  }

  void _quad(Canvas c, _Cam cam, List<V3> pts, Color col) {
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final o = cam.project(cam.view(pts[i]));
      if (i == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    path.close();
    c.drawPath(path, Paint()..color = col);
  }

  void _addBox(Box3 b, _Cam cam, List<_Poly> out, _Light light) {
    final corners = List<V3>.generate(8, (i) {
      final sx = (i & 1) == 0 ? -0.5 : 0.5;
      final sy = (i & 2) == 0 ? -0.5 : 0.5;
      final sz = (i & 4) == 0 ? -0.5 : 0.5;
      final local = V3(sx * b.size.x, sy * b.size.y, sz * b.size.z);
      return _rotY(local, b.ry) + b.center;
    });

    for (final (idx, n0) in _faceDefs) {
      final wn = _rotY(n0, b.ry);
      final pts = [for (final i in idx) corners[i]];
      final center = (pts[0] + pts[1] + pts[2] + pts[3]) * 0.25;
      final vc = cam.view(center);
      final vn = cam.viewDir(wn);
      if (vn.dot(vc) >= 0) continue; // وجه خلفي

      final col = light.shade(b.color, wn);
      final projected = [for (final p in pts) cam.project(cam.view(p))];
      out.add(_Poly(projected, vc.z, col));
    }
  }

  /// شخص كامل: جسم ورأس وأذرع وأرجل تتأرجح عند المشي.
  List<Box3> _figure({
    required V3 pos,
    required double facing,
    required Color top,
    required Color bottom,
    required Color skin,
    required Color hair,
    required double swing,
    required double bob,
    double s = 1.0,
    bool female = false,
  }) {
    V3 at(double lx, double ly, double lz) => _rotY(V3(lx * s, ly * s, lz * s), facing) + pos;
    V3 sz(double x, double y, double z) => V3(x * s, y * s, z * s);

    return [
      Box3(at(0.2, 0.45, swing * 0.25), sz(0.3, 0.9, 0.32), bottom, ry: facing),
      Box3(at(-0.2, 0.45, -swing * 0.25), sz(0.3, 0.9, 0.32), bottom, ry: facing),
      female
          ? Box3(at(0, 1.45 + bob, 0), sz(0.95, 1.5, 0.62), top, ry: facing)
          : Box3(at(0, 1.35 + bob, 0), sz(0.85, 1.0, 0.5), top, ry: facing),
      Box3(at(0.55, 1.3 + bob, -swing * 0.2), sz(0.22, 0.9, 0.22), top, ry: facing),
      Box3(at(-0.55, 1.3 + bob, swing * 0.2), sz(0.22, 0.9, 0.22), top, ry: facing),
      Box3(at(0, 2.2 + bob, 0), sz(0.6, 0.6, 0.6), skin, ry: facing),
      female
          ? Box3(at(0, 2.45 + bob, -0.02), sz(0.72, 0.55, 0.7), top, ry: facing)
          : Box3(at(0, 2.55 + bob, 0), sz(0.62, 0.14, 0.62), hair, ry: facing),
    ];
  }

  /// بيت موريتاني: جدران بيضاء أو بيج، سطح مع خزان ماء، باب أزرق، نوافذ، وسور للفناء.
  List<Box3> _house(V3 p, Color wall, int seed, bool night) {
    final wc = night && seed % 3 != 0 ? _litWin : _glass;
    return [
      Box3(V3(p.x, 1.5, p.z), const V3(3.2, 3, 3.2), wall),
      Box3(V3(p.x, 3.1, p.z), const V3(3.5, 0.25, 3.5), _roofC),
      Box3(V3(p.x, 3.45, p.z + 1.67), const V3(3.5, 0.5, 0.15), _roofC),
      Box3(V3(p.x, 3.45, p.z - 1.67), const V3(3.5, 0.5, 0.15), _roofC),
      Box3(V3(p.x + 1.67, 3.45, p.z), const V3(0.15, 0.5, 3.5), _roofC),
      Box3(V3(p.x - 1.67, 3.45, p.z), const V3(0.15, 0.5, 3.5), _roofC),
      Box3(V3(p.x - 0.8, 3.75, p.z - 0.8), const V3(0.9, 1.0, 0.9), _tankC),
      Box3(V3(p.x, 0.95, p.z + 1.62), const V3(0.8, 1.9, 0.08), _blueDoor),
      Box3(V3(p.x - 0.95, 2.1, p.z + 1.62), const V3(0.6, 0.7, 0.06), wc),
      Box3(V3(p.x + 0.95, 2.1, p.z + 1.62), const V3(0.6, 0.7, 0.06), wc),
      Box3(V3(p.x - 1.5, 0.6, p.z + 2.9), const V3(1.3, 1.2, 0.18), wall),
      Box3(V3(p.x + 1.5, 0.6, p.z + 2.9), const V3(1.3, 1.2, 0.18), wall),
    ];
  }

  List<Box3> _scene(V3 avatar, double facing, double bob, double swing, double t, double daylight, bool night) {
    final list = <Box3>[];
    final career = game.career;

    // البيوت في الأحياء
    for (var i = 0; i < neighborhoods.length; i++) {
      final n = neighborhoods[i];
      final p = houseSpot(n.name);
      list.addAll(_house(p, i.isEven ? _wall : _wall2, i, night));
      if (n.name == game.home.name) {
        list.add(Box3(V3(p.x, 5.2, p.z), const V3(0.12, 4.2, 0.12), const Color(0xFF424242)));
        list.add(Box3(V3(p.x + 0.7, 6.8, p.z), const V3(1.4, 0.8, 0.06), _red));
      }
    }
    // بيت الأهل في الداخل
    list.addAll(_house(const V3(-22, 0, 20), const Color(0xFFE8C4B8), 2, night));

    // المسجد بقبته ومئذنته
    list.addAll(const [
      Box3(V3(0, 1.5, -4), V3(4, 3, 4), _white),
      Box3(V3(0, 3.15, -4), V3(4.2, 0.3, 4.2), _roofC),
      Box3(V3(0, 3.8, -4), V3(2.2, 1.0, 2.2), _green),
      Box3(V3(0, 4.5, -4), V3(0.5, 0.5, 0.5), _gold),
      Box3(V3(2.6, 4.0, -4), V3(0.9, 8, 0.9), _white),
      Box3(V3(2.6, 8.4, -4), V3(1.2, 0.6, 1.2), _green),
      Box3(V3(2.6, 9.1, -4), V3(0.2, 0.6, 0.2), _gold),
      Box3(V3(0, 0.95, -1.98), V3(1.0, 1.9, 0.08), _green),
      Box3(V3(-1.2, 2.2, -1.98), V3(0.5, 0.8, 0.06), _glass),
      Box3(V3(1.2, 2.2, -1.98), V3(0.5, 0.8, 0.06), _glass),
    ]);

    // السوق بالأكشاك والمظلات المخططة
    list.add(const Box3(V3(-14, 1.2, -4), V3(5, 2.4, 5), Color(0xFFE3B778)));
    for (var k = 0; k < 5; k++) {
      list.add(Box3(V3(-16 + k.toDouble(), 2.55, -1.3), const V3(0.95, 0.2, 1.4), k.isEven ? _red : _white));
    }
    list.add(const Box3(V3(-16.2, 0.4, -1.2), V3(0.8, 0.8, 0.8), Color(0xFFB57A3B)));
    list.add(const Box3(V3(-13.2, 0.4, -1.2), V3(0.8, 0.8, 0.8), Color(0xFF8BC34A)));

    // العيادة
    list.addAll(const [
      Box3(V3(14, 1.5, -4), V3(4, 3, 3), _white),
      Box3(V3(14, 3.15, -4), V3(4.2, 0.25, 3.2), _roofC),
      Box3(V3(14, 2.2, -2.45), V3(1.6, 0.35, 0.1), _red),
      Box3(V3(14, 2.2, -2.45), V3(0.35, 1.6, 0.1), _red),
      Box3(V3(14, 1.1, -2.48), V3(0.9, 1.6, 0.08), _blueDoor),
    ]);

    // الجامعة بأعمدتها ونوافذها
    list.add(const Box3(V3(-4, 2, -20), V3(8, 4, 4), _beige));
    list.add(const Box3(V3(-4, 4.15, -20), V3(8.3, 0.3, 4.3), _roofC));
    for (var k = 0; k < 4; k++) {
      list.add(Box3(V3(-4 + (k - 1.5) * 2.2, 2, -18.2), const V3(0.35, 3.8, 0.35), _white));
    }
    for (var k = 0; k < 5; k++) {
      list.add(Box3(V3(-4 + (k - 2) * 1.5, 1.6, -17.98), const V3(0.5, 0.9, 0.06), night ? _litWin : _glass));
    }

    // الوزارة بعلم موريتانيا
    list.add(const Box3(V3(16, 2.5, 6), V3(6, 5, 5), _beige));
    list.add(const Box3(V3(16, 5.15, 6), V3(6.3, 0.3, 5.3), _roofC));
    list.add(const Box3(V3(18.8, 7.0, 3.4), V3(0.12, 6, 0.12), Color(0xFF9E9E9E)));
    list.add(const Box3(V3(19.5, 9.4, 3.4), V3(1.4, 0.9, 0.05), _green));
    list.add(const Box3(V3(19.5, 9.0, 3.4), V3(1.4, 0.25, 0.06), Color(0xFFFFC107)));
    for (var k = 0; k < 4; k++) {
      list.add(Box3(V3(16 + (k - 1.5) * 1.3, 3.0, 3.52), const V3(0.6, 0.9, 0.05), night ? _litWin : _glass));
    }

    // مكان العمل: برج مكتبي للوظائف الرسمية، أو كشك للأعمال غير الرسمية
    if (career != null) {
      if (career.formal) {
        list.add(const Box3(V3(18, 4, -14), V3(4, 8, 4), Color(0xFF78909C)));
        for (var r = 0; r < 4; r++) {
          for (var c = -1; c <= 1; c++) {
            list.add(Box3(
              V3(18 + c * 1.15, 1.2 + r * 1.9, -11.97),
              const V3(0.7, 1.1, 0.06),
              night && (r + c) % 2 == 0 ? _litWin : _glass,
            ));
          }
        }
      } else {
        list.add(const Box3(V3(-18, 1, -6), V3(3, 2, 2), _orange));
        list.add(const Box3(V3(-18, 2.1, -6), V3(3.2, 0.15, 2.2), _red));
      }
    }

    // النخيل مع تأرجح الأوراق مع الريح
    const palms = [
      V3(-2, 0, 10), V3(12, 0, 4), V3(-18, 0, 12), V3(6, 0, -2),
      V3(20, 0, 0), V3(-26, 0, -6), V3(-6, 0, -22),
    ];
    for (var i = 0; i < palms.length; i++) {
      final p = palms[i];
      list.add(Box3(V3(p.x, 2.1, p.z), const V3(0.35, 4.2, 0.35), _trunk));
      for (var k = 0; k < 6; k++) {
        final sway = sin(t * 0.9 + i + k) * 0.12;
        list.add(Box3(V3(p.x, 4.3, p.z), const V3(3.0, 0.12, 0.6), _frond, ry: k * pi / 3 + 0.25 + sway));
      }
    }

    // أعمدة الإنارة
    for (final x in _lampXs) {
      for (final z in const [-1.8, 1.8]) {
        list.add(Box3(V3(x, 2.1, z), const V3(0.18, 4.2, 0.18), const Color(0xFF616161)));
        list.add(Box3(V3(x, 4.25, z), const V3(0.55, 0.18, 0.55), night ? _litWin : const Color(0xFFBDBDBD)));
      }
    }

    // السيارات على الطريق
    for (final c in _cars) {
      final x = _wrap(c.x0 + c.dir * c.speed * t);
      list.add(Box3(V3(x, 0.55, c.z), const V3(2.2, 0.6, 1.05), c.color));
      list.add(Box3(V3(x - 0.1 * c.dir, 1.05, c.z), const V3(1.2, 0.5, 0.95), const Color(0xFF263238)));
    }

    // المارة على الأرصفة
    for (final n in _npcs) {
      final x = _wrap(n.x0 + n.dir * n.speed * t);
      final face = n.dir > 0 ? pi / 2 : -pi / 2;
      final sw = sin(t * n.speed * 5 + n.phase) * 0.35;
      list.addAll(_figure(
        pos: V3(x, 0, n.z),
        facing: face,
        top: n.top,
        bottom: const Color(0xFF37474F),
        skin: n.skin,
        hair: const Color(0xFF212121),
        swing: sw,
        bob: sin(t * n.speed * 5 + n.phase).abs() * 0.05,
        s: n.scale,
        female: n.female,
      ));
    }

    // الوالدان
    if (game.parentsAlive > 0) {
      final home = houseSpot(game.home.name);
      final spots = game.livesWithFamily
          ? <V3>[V3(home.x - 1.6, 0, home.z + 3.4), V3(home.x + 1.6, 0, home.z + 3.4)]
          : <V3>[const V3(-23.6, 0, 23.8), const V3(-20.4, 0, 23.8)];
      for (var i = 0; i < game.parentsAlive && i < 2; i++) {
        list.addAll(_figure(
          pos: spots[i],
          facing: pi,
          top: i == 0 ? const Color(0xFFC8B68A) : const Color(0xFF7B1FA2),
          bottom: const Color(0xFF455A64),
          skin: const Color(0xFF8D5524),
          hair: const Color(0xFF9E9E9E),
          swing: 0,
          bob: 0,
          female: i == 1,
        ));
      }
    }

    // الأبناء قرب البيت
    final base = houseSpot(game.home.name);
    for (var i = 0; i < game.children && i < 3; i++) {
      list.addAll(_figure(
        pos: V3(base.x + 2.4 + i * 0.9, 0, base.z + 3.8),
        facing: pi,
        top: i.isEven ? const Color(0xFF1E88E5) : const Color(0xFFEF6C00),
        bottom: const Color(0xFF455A64),
        skin: const Color(0xFF8D5524),
        hair: const Color(0xFF212121),
        swing: 0,
        bob: sin(t * 3 + i).abs() * 0.03,
        s: 0.6,
        female: i.isOdd,
      ));
    }

    // الزوج أو الزوجة
    if (game.spouse) {
      list.addAll(_figure(
        pos: V3(avatar.x + 1.2, 0, avatar.z + 0.3),
        facing: facing,
        top: const Color(0xFFD81B60),
        bottom: const Color(0xFF6A1B9A),
        skin: const Color(0xFF8D5524),
        hair: const Color(0xFF212121),
        swing: 0,
        bob: 0,
        female: true,
      ));
    }

    // الشخص الذي تلعب به
    final shirt = game.health < 40 ? const Color(0xFF8D8D8D) : const Color(0xFF1E88E5);
    list.addAll(_figure(
      pos: avatar,
      facing: facing,
      top: shirt,
      bottom: const Color(0xFF2C3E50),
      skin: const Color(0xFF8D5524),
      hair: const Color(0xFF212121),
      swing: swing,
      bob: bob,
    ));

    return list;
  }

  void _dust(Canvas c, Size s, double t) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0x30D7B98E));
    for (var i = 0; i < 90; i++) {
      final x = (i * 0.6180339 * s.width + t * 30 * (1 + (i % 3) * 0.5)) % s.width;
      final y = (i * 0.3819660 * s.height) % s.height;
      c.drawCircle(Offset(x, y), 1.4, Paint()..color = const Color(0x66D7B98E));
    }
  }

  void _rain(Canvas c, Size s, double t) {
    final p = Paint()
      ..color = const Color(0x8890A4AE)
      ..strokeWidth = 1.1;
    for (var i = 0; i < 100; i++) {
      final x = (i * 0.7548776662 * s.width) % s.width;
      final y = (i * 0.5698402909 * s.height + t * 240) % s.height;
      c.drawLine(Offset(x, y), Offset(x - 4, y + 10), p);
    }
  }
}
