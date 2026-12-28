import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'game.dart';

// ===================== مواقع المدينة =====================

class V3 {
  const V3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;
}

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

class _City3DState extends State<City3D> {
  late final WebViewController _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0B1B3A))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            _ready = true;
            _push();
          },
        ),
      )
      ..loadHtmlString(_html);
  }

  @override
  void didUpdateWidget(covariant City3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    _push();
  }

  void _push() {
    if (!_ready) return;
    final g = widget.game;
    final state = <String, dynamic>{
      'home': g.home.name,
      'hasCareer': g.career != null,
      'formal': g.career?.formal ?? false,
      'parents': g.parentsAlive,
      'livesWithFamily': g.livesWithFamily,
      'children': g.children,
      'spouse': g.spouse,
      'health': g.health,
      'harmattan': g.isHarmattan,
      'rainy': g.isRainy,
      'target': {'x': widget.target.x, 'z': widget.target.z},
      'version': widget.version,
    };
    _controller.runJavaScript('window.update(${jsonEncode(state)});');
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}

// ===================== مشهد Three.js =====================

const String _html = r'''
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<style>
  html, body { margin: 0; height: 100%; overflow: hidden; background: #0b1b3a; touch-action: none; }
  canvas { display: block; }
</style>
<script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>
</head>
<body>
<script>
(function () {
  if (typeof THREE === 'undefined') {
    document.body.style.cssText = 'background:#0b1b3a;color:#fff;font-family:sans-serif;padding:24px;direction:rtl';
    document.body.innerHTML = 'تعذر تحميل المشهد، تأكد من اتصال الإنترنت.';
    return;
  }

  const TAU = Math.PI * 2;
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const ease = (t) => t * t * (3 - 2 * t);
  const wrap = (v) => ((v + 28) % 56 + 56) % 56 - 28;

  // ---------- المحرك والإضاءة ----------
  const renderer = new THREE.WebGLRenderer({ antialias: true });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  renderer.setSize(window.innerWidth, window.innerHeight);
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.outputEncoding = THREE.sRGBEncoding;
  document.body.appendChild(renderer.domElement);

  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x8fd0f2);
  scene.fog = new THREE.Fog(0x8fd0f2, 60, 160);
  const camera = new THREE.PerspectiveCamera(42, window.innerWidth / window.innerHeight, 0.5, 400);

  const hemi = new THREE.HemisphereLight(0xcfe8ff, 0xc8a878, 0.6);
  scene.add(hemi);

  const sun = new THREE.DirectionalLight(0xfff1d6, 1.2);
  sun.castShadow = true;
  sun.shadow.mapSize.set(2048, 2048);
  sun.shadow.bias = -0.0005;
  Object.assign(sun.shadow.camera, { left: -45, right: 45, top: 45, bottom: -45, near: 1, far: 260 });
  sun.shadow.camera.updateProjectionMatrix();
  scene.add(sun);

  const moon = new THREE.DirectionalLight(0x9fb8ff, 0);
  scene.add(moon);

  // ---------- الخامات (تُولَّد بالكود) ----------
  function ctex(w, h, draw) {
    const c = document.createElement('canvas');
    c.width = w; c.height = h;
    draw(c.getContext('2d'), w, h);
    const t = new THREE.CanvasTexture(c);
    t.wrapS = t.wrapT = THREE.RepeatWrapping;
    return t;
  }

  const litMats = [];   // مواد تتوهج ليلًا (النوافذ)
  const lampMats = [];  // مصابيح الشوارع

  function facade(color, cols, rows) {
    const diff = ctex(256, 256, (g, w, h) => {
      g.fillStyle = color; g.fillRect(0, 0, w, h);
      for (let i = 0; i < 300; i++) {
        g.fillStyle = 'rgba(120,100,70,0.06)';
        g.fillRect(Math.random() * w, Math.random() * h, 2, 2);
      }
      const cw = w / cols, ch = h / rows;
      for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
        const x = c * cw + cw * 0.3, y = r * ch + ch * 0.2;
        g.fillStyle = '#2d3b45';
        g.fillRect(x, y, cw * 0.4, ch * 0.5);
        g.fillStyle = 'rgba(255,255,255,0.35)';
        g.fillRect(x, y, cw * 0.4, 3);
      }
    });
    diff.encoding = THREE.sRGBEncoding;
    const emi = ctex(256, 256, (g, w, h) => {
      g.fillStyle = '#000'; g.fillRect(0, 0, w, h);
      const cw = w / cols, ch = h / rows;
      for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
        if (Math.random() < 0.55) {
          g.fillStyle = '#ffd27a';
          g.fillRect(c * cw + cw * 0.3, r * ch + ch * 0.2, cw * 0.4, ch * 0.5);
        }
      }
    });
    const m = new THREE.MeshStandardMaterial({
      map: diff, emissiveMap: emi, emissive: 0xffffff, emissiveIntensity: 0, roughness: 0.9,
    });
    litMats.push(m);
    return m;
  }

  function plain(color, rough) {
    return new THREE.MeshStandardMaterial({ color: color, roughness: rough === undefined ? 0.85 : rough });
  }

  const sandTex = ctex(256, 256, (g, w, h) => {
    g.fillStyle = '#d9bc8a'; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 2500; i++) {
      g.fillStyle = Math.random() < 0.5 ? 'rgba(150,110,60,0.18)' : 'rgba(245,226,180,0.2)';
      g.beginPath();
      g.arc(Math.random() * w, Math.random() * h, 1 + Math.random() * 2.5, 0, TAU);
      g.fill();
    }
  });
  sandTex.repeat.set(16, 12);

  const roadTex = ctex(512, 64, (g, w, h) => {
    g.fillStyle = '#3c3f44'; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 600; i++) {
      g.fillStyle = 'rgba(0,0,0,0.12)';
      g.fillRect(Math.random() * w, Math.random() * h, 2, 2);
    }
    g.fillStyle = '#efefef';
    for (let x = 0; x < w; x += 128) g.fillRect(x, h / 2 - 3, 64, 6);
  });
  roadTex.repeat.set(10, 1);

  const leafTex = ctex(128, 64, (g, w, h) => {
    g.fillStyle = '#ffffff';
    g.beginPath();
    g.moveTo(0, h / 2);
    g.quadraticCurveTo(w * 0.5, -h * 0.1, w, h / 2);
    g.quadraticCurveTo(w * 0.5, h * 1.1, 0, h / 2);
    g.fill();
  });

  const M = {
    wall: facade('#ede3cc', 2, 3),
    wall2: facade('#e6d3ae', 2, 3),
    beige: facade('#e6d2a8', 3, 3),
    tower: facade('#8ea3ad', 3, 8),
    white: plain(0xf4f1ea),
    roof: plain(0xc9b79a),
    door: plain(0x1f5fa8, 0.6),
    green: plain(0x2e7d32, 0.5),
    gold: new THREE.MeshStandardMaterial({ color: 0xd4a437, metalness: 0.6, roughness: 0.4 }),
    tank: plain(0x8fa3ad, 0.5),
    trunk: plain(0x7a5a3c, 1),
    orange: plain(0xe08a2e),
    red: plain(0xc62828, 0.6),
    dark: plain(0x263238, 0.4),
    pole: plain(0x9e9e9e, 0.5),
    sidewalk: plain(0xd9cfbe, 0.95),
    glass: new THREE.MeshStandardMaterial({ color: 0x3d5664, roughness: 0.2, metalness: 0.1, emissive: 0xffd27a, emissiveIntensity: 0 }),
    lampHead: new THREE.MeshStandardMaterial({ color: 0xdddddd, emissive: 0xffd27a, emissiveIntensity: 0 }),
    frond: new THREE.MeshStandardMaterial({ map: leafTex, color: 0x3e8e41, alphaTest: 0.4, side: THREE.DoubleSide, roughness: 0.7 }),
    ocean: new THREE.MeshStandardMaterial({ color: 0x2b7bb9, roughness: 0.15, metalness: 0.2 }),
    asphalt: new THREE.MeshStandardMaterial({ map: roadTex, roughness: 0.95 }),
    flag: new THREE.MeshStandardMaterial({ color: 0x2e7d32, side: THREE.DoubleSide }),
    flagY: new THREE.MeshStandardMaterial({ color: 0xffc107, side: THREE.DoubleSide }),
  };
  litMats.push(M.glass);
  lampMats.push(M.lampHead);

  // ---------- أدوات بناء المجسمات ----------
  const city = new THREE.Group();
  scene.add(city);

  function add(geo, mat, x, y, z, parent) {
    const m = new THREE.Mesh(geo, mat);
    m.position.set(x, y, z);
    m.castShadow = true;
    m.receiveShadow = true;
    (parent || city).add(m);
    return m;
  }
  function box(w, h, d, mat, x, y, z, p) { return add(new THREE.BoxGeometry(w, h, d), mat, x, y, z, p); }
  function cyl(rt, rb, h, mat, x, y, z, p) { return add(new THREE.CylinderGeometry(rt, rb, h, 12), mat, x, y, z, p); }
  function sph(r, mat, x, y, z, p) { return add(new THREE.SphereGeometry(r, 16, 12), mat, x, y, z, p); }

  // ---------- الأرض والبحر والطريق ----------
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(68, 56), new THREE.MeshStandardMaterial({ map: sandTex, roughness: 1 }));
  ground.rotation.x = -Math.PI / 2;
  ground.position.set(0, 0, -6);
  ground.receiveShadow = true;
  scene.add(ground);

  const sea = new THREE.Mesh(new THREE.PlaneGeometry(68, 12), M.ocean);
  sea.rotation.x = -Math.PI / 2;
  sea.position.set(0, 0.01, 28);
  sea.receiveShadow = true;
  scene.add(sea);

  const road = new THREE.Mesh(new THREE.PlaneGeometry(60, 2.4), M.asphalt);
  road.rotation.x = -Math.PI / 2;
  road.position.set(0, 0.02, 0);
  road.receiveShadow = true;
  scene.add(road);

  for (const z of [-1.8, 1.8]) {
    const sw = new THREE.Mesh(new THREE.PlaneGeometry(60, 1.2), M.sidewalk);
    sw.rotation.x = -Math.PI / 2;
    sw.position.set(0, 0.03, z);
    sw.receiveShadow = true;
    scene.add(sw);
  }

  // ---------- البيوت ----------
  const HOUSE_DEFS = [
    { name: 'توجنين', x: -16, z: 12, wall: 'wall' },
    { name: 'السبخة', x: -8, z: 12, wall: 'wall2' },
    { name: 'عرفات', x: 0, z: 12, wall: 'wall' },
    { name: 'الميناء', x: 8, z: 12, wall: 'wall2' },
    { name: 'دار النعيم', x: -8, z: -12, wall: 'wall' },
    { name: 'تفرغ زينة', x: 8, z: -12, wall: 'wall2' },
  ];
  const homeFlags = {};

  function buildHouse(x, z, wallMat) {
    const g = new THREE.Group();
    g.position.set(x, 0, z);
    city.add(g);
    box(3.2, 3, 3.2, wallMat, 0, 1.5, 0, g);
    box(3.5, 0.25, 3.5, M.roof, 0, 3.12, 0, g);
    box(3.5, 0.5, 0.15, M.roof, 0, 3.45, 1.67, g);
    box(3.5, 0.5, 0.15, M.roof, 0, 3.45, -1.67, g);
    box(0.15, 0.5, 3.5, M.roof, 1.67, 3.45, 0, g);
    box(0.15, 0.5, 3.5, M.roof, -1.67, 3.45, 0, g);
    cyl(0.45, 0.45, 1.0, M.tank, -0.8, 3.75, -0.8, g);
    box(0.8, 1.9, 0.08, M.door, 0, 0.95, 1.62, g);
    box(1.3, 1.2, 0.18, wallMat, -1.5, 0.6, 2.9, g);
    box(1.3, 1.2, 0.18, wallMat, 1.5, 0.6, 2.9, g);
    const flag = new THREE.Group();
    g.add(flag);
    cyl(0.06, 0.06, 4.2, M.pole, 0, 5.3, 0, flag);
    box(1.4, 0.8, 0.05, M.red, 0.7, 6.9, 0, flag);
    flag.visible = false;
    return flag;
  }

  HOUSE_DEFS.forEach((d) => {
    homeFlags[d.name] = buildHouse(d.x, d.z, M[d.wall]);
  });
  buildHouse(-22, 20, M.wall2); // بيت الأهل في الداخل

  // ---------- المباني العامة ----------
  const mosque = new THREE.Group();
  mosque.position.set(0, 0, -4);
  city.add(mosque);
  box(4, 3, 4, M.white, 0, 1.5, 0, mosque);
  box(4.2, 0.3, 4.2, M.roof, 0, 3.15, 0, mosque);
  const dome = new THREE.Mesh(new THREE.SphereGeometry(1.1, 24, 12, 0, TAU, 0, Math.PI / 2), M.green);
  dome.position.set(0, 3.3, 0);
  dome.castShadow = true;
  mosque.add(dome);
  sph(0.22, M.gold, 0, 4.5, 0, mosque);
  cyl(0.4, 0.45, 8, M.white, 2.6, 4, 0, mosque);
  add(new THREE.ConeGeometry(0.5, 1.2, 12), M.green, 2.6, 8.6, 0, mosque);
  box(1.0, 1.9, 0.08, M.green, 0, 0.95, 2.02, mosque);

  const market = new THREE.Group();
  market.position.set(-14, 0, -4);
  city.add(market);
  box(5, 2.4, 5, M.beige, 0, 1.2, 0, market);
  for (let k = 0; k < 5; k++) box(0.95, 0.2, 1.4, k % 2 ? M.white : M.red, -2 + k, 2.55, 2.8, market);
  box(0.8, 0.8, 0.8, M.orange, -2.2, 0.4, 3.3, market);
  box(0.8, 0.8, 0.8, M.green, -1, 0.4, 3.3, market);

  const clinic = new THREE.Group();
  clinic.position.set(14, 0, -4);
  city.add(clinic);
  box(4, 3, 3, M.white, 0, 1.5, 0, clinic);
  box(4.2, 0.25, 3.2, M.roof, 0, 3.15, 0, clinic);
  box(1.6, 0.35, 0.1, M.red, 0, 2.2, 1.55, clinic);
  box(0.35, 1.6, 0.1, M.red, 0, 2.2, 1.55, clinic);
  box(0.9, 1.6, 0.08, M.door, 0, 1.1, 1.52, clinic);

  const uni = new THREE.Group();
  uni.position.set(-4, 0, -20);
  city.add(uni);
  box(8, 4, 4, M.beige, 0, 2, 0, uni);
  box(8.3, 0.3, 4.3, M.roof, 0, 4.15, 0, uni);
  for (let k = 0; k < 4; k++) cyl(0.18, 0.18, 3.8, M.white, -3.3 + k * 2.2, 2, 2.3, uni);
  for (let k = 0; k < 5; k++) box(0.5, 0.9, 0.06, M.glass, -3 + k * 1.5, 1.6, 2.02, uni);

  const minis = new THREE.Group();
  minis.position.set(16, 0, 6);
  city.add(minis);
  box(6, 5, 5, M.beige, 0, 2.5, 0, minis);
  box(6.3, 0.3, 5.3, M.roof, 0, 5.15, 0, minis);
  cyl(0.06, 0.06, 6, M.pole, 2.8, 7, 2.7, minis);
  add(new THREE.PlaneGeometry(1.4, 0.9), M.flag, 3.5, 9.4, 2.75, minis);
  add(new THREE.PlaneGeometry(1.4, 0.25), M.flagY, 3.5, 9.0, 2.76, minis);
  for (let k = 0; k < 4; k++) box(0.6, 0.9, 0.05, M.glass, -2.4 + k * 1.6, 3, 2.52, minis);

  const tower = new THREE.Group();
  tower.position.set(18, 0, -14);
  city.add(tower);
  box(4, 8, 4, M.tower, 0, 4, 0, tower);
  tower.visible = false;

  const stall = new THREE.Group();
  stall.position.set(-18, 0, -6);
  city.add(stall);
  box(3, 2, 2, M.orange, 0, 1, 0, stall);
  box(3.2, 0.15, 2.2, M.red, 0, 2.1, 0, stall);
  stall.visible = false;

  // ---------- أعمدة الإنارة والنخيل ----------
  for (const x of [-24, -12, 0, 12, 24]) {
    for (const z of [-1.8, 1.8]) {
      cyl(0.09, 0.09, 4.2, M.pole, x, 2.1, z, null);
      box(0.55, 0.18, 0.55, M.lampHead, x, 4.25, z, null);
    }
  }

  const palmSways = [];
  function palm(x, z, seed) {
    const g = new THREE.Group();
    g.position.set(x, 0, z);
    city.add(g);
    cyl(0.12, 0.2, 4.2, M.trunk, 0, 2.1, 0, g);
    const crown = new THREE.Group();
    crown.position.set(0, 4.2, 0);
    g.add(crown);
    for (let k = 0; k < 6; k++) {
      const pivot = new THREE.Group();
      pivot.rotation.y = k * Math.PI / 3 + seed * 0.7;
      crown.add(pivot);
      const inner = new THREE.Group();
      inner.rotation.z = -0.4;
      pivot.add(inner);
      const leaf = new THREE.Mesh(new THREE.PlaneGeometry(3, 0.7), M.frond);
      leaf.rotation.x = -Math.PI / 2;
      leaf.position.x = 1.5;
      leaf.castShadow = true;
      inner.add(leaf);
      palmSways.push({ inner: inner, phase: seed + k });
    }
  }
  [[-2, 10], [12, 4], [-18, 12], [6, -2], [20, 0], [-26, -6], [-6, -22]].forEach((p, i) => palm(p[0], p[1], i));

  // ---------- الأشخاص (أشكال ملساء مستديرة، لا صناديق) ----------
  const TUBE = 24;

  function person(o) {
    const g = new THREE.Group();
    city.add(g);
    const cloth = new THREE.MeshStandardMaterial({ color: o.top, roughness: 0.75, side: THREE.DoubleSide });
    const pants = new THREE.MeshStandardMaterial({ color: o.bottom, roughness: 0.8, side: THREE.DoubleSide });
    const skin = new THREE.MeshStandardMaterial({ color: o.skin, roughness: 0.55 });
    const hairM = new THREE.MeshStandardMaterial({ color: o.hair, roughness: 0.9 });
    const dark = new THREE.MeshStandardMaterial({ color: 0x1a1a1a, roughness: 0.4 });

    function part(geo, mat, x, y, z, parent) {
      const m = new THREE.Mesh(geo, mat);
      m.position.set(x, y, z);
      m.castShadow = true;
      m.receiveShadow = true;
      parent.add(m);
      return m;
    }
    // شكل دوراني ناعم: يُرسم من خط بروفايل (نصف القطر، الارتفاع)
    function lathe(pts, mat, parent, sx, sz) {
      const geo = new THREE.LatheGeometry(pts.map((p) => new THREE.Vector2(p[0], p[1])), TUBE);
      const m = new THREE.Mesh(geo, mat);
      m.scale.set(sx, 1, sz);
      m.castShadow = true;
      m.receiveShadow = true;
      parent.add(m);
      return m;
    }

    // الأرجل: كل رجل تدور من الورك
    const legs = [];
    for (const sgn of [1, -1]) {
      const hip = new THREE.Group();
      hip.position.set(0.13 * sgn, 0.85, 0);
      g.add(hip);
      lathe([[0, -0.86], [0.07, -0.85], [0.08, -0.7], [0.075, -0.5], [0.095, -0.25], [0.1, -0.02], [0, 0]], pants, hip, 1, 1);
      const foot = part(new THREE.SphereGeometry(0.1, 16, 10), dark, 0, -0.88, 0.05, hip);
      foot.scale.set(0.9, 0.5, 1.7);
      legs.push(hip);
    }

    // الجذع: ثوب أنثوي، أو بوبو رجالي طويل، أو قميص مع بنطال
    if (o.female) {
      lathe([[0, 0.02], [0.3, 0.02], [0.31, 0.6], [0.24, 1.2], [0.2, 1.5], [0.2, 1.72], [0.25, 1.92], [0.2, 2.02], [0.1, 2.08], [0, 2.1]], cloth, g, 1, 0.7);
    } else if (o.robe) {
      lathe([[0, 0.02], [0.27, 0.02], [0.33, 0.5], [0.34, 0.95], [0.3, 1.35], [0.28, 1.62], [0.33, 1.82], [0.3, 1.97], [0.17, 2.05], [0, 2.08]], cloth, g, 1, 0.68);
    } else {
      lathe([[0, 0.85], [0.2, 0.85], [0.22, 1.1], [0.21, 1.4], [0.25, 1.75], [0.26, 1.92], [0.2, 2.02], [0.1, 2.07], [0, 2.08]], cloth, g, 1, 0.66);
    }

    // الأذرع: كل ذراع تدور من الكتف
    const arms = [];
    for (const sgn of [1, -1]) {
      const sh = new THREE.Group();
      sh.position.set(0.36 * sgn, 1.85, 0);
      g.add(sh);
      lathe([[0, 0.02], [0.075, 0], [0.085, -0.2], [0.07, -0.45], [0.05, -0.62], [0.04, -0.74], [0, -0.78]], cloth, sh, 1, 1);
      part(new THREE.SphereGeometry(0.05, 12, 10), skin, 0, -0.82, 0, sh);
      arms.push(sh);
    }

    // الرقبة والرأس والعينان
    part(new THREE.CylinderGeometry(0.06, 0.07, 0.18, TUBE), skin, 0, 2.13, 0, g);
    const head = part(new THREE.SphereGeometry(0.14, 24, 16), skin, 0, 2.3, 0, g);
    head.scale.set(0.9, 1.1, 0.95);
    part(new THREE.SphereGeometry(0.014, 8, 6), dark, -0.05, 2.33, 0.135, g);
    part(new THREE.SphereGeometry(0.014, 8, 6), dark, 0.05, 2.33, 0.135, g);

    // الشعر أو الملحفة
    if (o.female) {
      const scarf = part(new THREE.SphereGeometry(0.16, 24, 16, 0, TAU, 0, Math.PI * 0.55), cloth, 0, 2.34, -0.02, g);
      scarf.scale.set(0.95, 1.08, 1);
    } else {
      const hair = part(new THREE.SphereGeometry(0.142, 24, 12, 0, TAU, 0, Math.PI * 0.5), hairM, 0, 2.36, -0.01, g);
      hair.scale.set(0.9, 1.05, 0.95);
    }

    g.scale.setScalar(o.scale || 1);
    return { g: g, legs: legs, arms: arms, topM: cloth };
  }

  function pose(p, s) {
    p.legs[0].rotation.x = s;
    p.legs[1].rotation.x = -s;
    p.arms[0].rotation.x = -s * 0.7;
    p.arms[1].rotation.x = s * 0.7;
  }

  const avatar = person({ top: 0x1e88e5, bottom: 0x2c3e50, skin: 0x8d5524, hair: 0x212121, female: false });
  const spouse = person({ top: 0xd81b60, bottom: 0x6a1b9a, skin: 0x8d5524, hair: 0x212121, female: true });
  spouse.g.visible = false;

  const parents = [
    person({ top: 0xc8b68a, bottom: 0x455a64, skin: 0x8d5524, hair: 0x9e9e9e, female: false }),
    person({ top: 0x7b1fa2, bottom: 0x455a64, skin: 0x8d5524, hair: 0x9e9e9e, female: true }),
  ];
  parents.forEach((p) => { p.g.visible = false; });

  const kids = [0, 1, 2].map((i) => person({
    top: i % 2 ? 0xef6c00 : 0x1e88e5, bottom: 0x455a64, skin: 0x8d5524, hair: 0x212121, female: i % 2 === 1, scale: 0.6,
  }));
  kids.forEach((k) => { k.g.visible = false; });

  // أهل الحي المارّون على الأرصفة (توليد ثابت)
  let seed = 11;
  const rnd = () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
  const robes = [0xf5f5f5, 0x1565c0, 0x2e7d32, 0xc8b68a, 0x546e7a];
  const melhfa = [0xc2185b, 0x7b1fa2, 0xf9a825, 0xe65100, 0x00897b];
  const skins = [0x8d5524, 0xa0522d, 0x6b3e26, 0x5c3a21];
  const npcs = [];
  for (let i = 0; i < 10; i++) {
    const female = i % 3 === 1;
    const p = person({
      top: female ? melhfa[i % 5] : robes[i % 5],
      bottom: 0x37474f, skin: skins[i % 4], hair: 0x212121,
      female: female, robe: !female && i % 2 === 0, scale: i % 5 === 4 ? 0.62 : 1,
    });
    npcs.push({ p: p, x0: rnd() * 56 - 28, z: i % 2 === 0 ? 1.8 : -1.8, dir: i % 3 === 0 ? -1 : 1, speed: 0.6 + rnd() * 0.7, phase: rnd() * 10 });
  }

  // ---------- السيارات ----------
  const cars = [
    [-20, 0.55, 1, 2.2, 0xf5f5f5], [-4, 0.55, 1, 2.0, 0xf2c230],
    [10, -0.55, -1, 2.4, 0x1565c0], [24, -0.55, -1, 1.9, 0xf5f5f5],
    [-26, 0.55, 1, 2.1, 0xf2c230],
  ].map((c) => {
    const g = new THREE.Group();
    city.add(g);
    box(2.2, 0.6, 1.05, plain(c[4], 0.5), 0, 0.55, 0, g);
    box(1.2, 0.5, 0.95, M.dark, -0.1, 1.05, 0, g);
    return { g: g, x0: c[0], z: c[1], dir: c[2], speed: c[3] };
  });

  // ---------- السماء والنجوم والشمس والقمر والسحب ----------
  const starPos = new Float32Array(600 * 3);
  for (let i = 0; i < 600; i++) {
    const th = Math.random() * TAU, ph = Math.random() * Math.PI * 0.45, r = 250;
    starPos[i * 3] = r * Math.sin(ph) * Math.cos(th);
    starPos[i * 3 + 1] = r * Math.cos(ph) + 20;
    starPos[i * 3 + 2] = r * Math.sin(ph) * Math.sin(th);
  }
  const starGeo = new THREE.BufferGeometry();
  starGeo.setAttribute('position', new THREE.BufferAttribute(starPos, 3));
  const stars = new THREE.Points(starGeo, new THREE.PointsMaterial({
    color: 0xffffff, size: 1.6, sizeAttenuation: false, transparent: true, opacity: 0, fog: false,
  }));
  scene.add(stars);

  const sunMesh = new THREE.Mesh(new THREE.SphereGeometry(6, 16, 12), new THREE.MeshBasicMaterial({ color: 0xffe08a, fog: false }));
  scene.add(sunMesh);
  const moonMesh = new THREE.Mesh(new THREE.SphereGeometry(4, 16, 12), new THREE.MeshBasicMaterial({ color: 0xf3f1dc, fog: false }));
  scene.add(moonMesh);

  const cloudTex = ctex(128, 128, (g, w, h) => {
    const grd = g.createRadialGradient(w / 2, h / 2, 4, w / 2, h / 2, w / 2);
    grd.addColorStop(0, 'rgba(255,255,255,1)');
    grd.addColorStop(1, 'rgba(255,255,255,0)');
    g.fillStyle = grd;
    g.fillRect(0, 0, w, h);
  });
  const clouds = [];
  for (let i = 0; i < 6; i++) {
    const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: cloudTex, transparent: true, opacity: 0.6, fog: false, depthWrite: false }));
    s.scale.set(40 + i * 6, 12, 1);
    s.position.set(-100 + i * 40, 48 + (i % 2) * 8, -120 + (i % 3) * 20);
    scene.add(s);
    clouds.push(s);
  }

  // الغبار (الهبوب) والمطر
  const dustPos = new Float32Array(1200 * 3);
  for (let i = 0; i < 1200; i++) {
    dustPos[i * 3] = Math.random() * 90 - 45;
    dustPos[i * 3 + 1] = Math.random() * 8;
    dustPos[i * 3 + 2] = Math.random() * 60 - 30;
  }
  const dustGeo = new THREE.BufferGeometry();
  dustGeo.setAttribute('position', new THREE.BufferAttribute(dustPos, 3));
  const dust = new THREE.Points(dustGeo, new THREE.PointsMaterial({
    color: 0xd7b98e, size: 0.35, transparent: true, opacity: 0.55, depthWrite: false,
  }));
  dust.visible = false;
  scene.add(dust);

  const rainPos = new Float32Array(900 * 3);
  for (let i = 0; i < 900; i++) {
    rainPos[i * 3] = Math.random() * 70 - 35;
    rainPos[i * 3 + 1] = Math.random() * 24;
    rainPos[i * 3 + 2] = Math.random() * 60 - 30;
  }
  const rainGeo = new THREE.BufferGeometry();
  rainGeo.setAttribute('position', new THREE.BufferAttribute(rainPos, 3));
  const rain = new THREE.Points(rainGeo, new THREE.PointsMaterial({
    color: 0x90a4ae, size: 0.18, transparent: true, opacity: 0.7, depthWrite: false,
  }));
  rain.visible = false;
  scene.add(rain);

  // ---------- الحالة والتحديث ----------
  let state = null;
  let lastVersion = -1;
  let aPos = { x: 0, z: 14.5 };
  let aFrom = { x: 0, z: 14.5 };
  let aTo = { x: 0, z: 14.5 };
  let aStart = 0;
  let walking = false;
  let facing = 0;

  const C = {
    dayBg: new THREE.Color(0x8fd0f2), nightBg: new THREE.Color(0x0b1b3a),
    dusk: new THREE.Color(0xff9a5c), harm: new THREE.Color(0xe8c98f), rainBg: new THREE.Color(0x8f9aa6),
    dayHemi: new THREE.Color(0xcfe8ff), nightHemi: new THREE.Color(0x2a3c66), tmp: new THREE.Color(),
  };

  function spotOf(name) {
    const d = HOUSE_DEFS.find((h) => h.name === name);
    return d ? { x: d.x, z: d.z } : { x: 0, z: 12 };
  }

  function applyState(s) {
    state = s;
    Object.keys(homeFlags).forEach((n) => { homeFlags[n].visible = n === s.home; });
    tower.visible = !!s.hasCareer && !!s.formal;
    stall.visible = !!s.hasCareer && !s.formal;

    const home = spotOf(s.home);
    for (let i = 0; i < 2; i++) {
      parents[i].g.visible = i < s.parents;
      if (s.livesWithFamily) parents[i].g.position.set(home.x + (i ? 1.6 : -1.6), 0, home.z + 3.4);
      else parents[i].g.position.set(i ? -20.4 : -23.6, 0, 23.8);
    }
    kids.forEach((k, i) => {
      k.g.visible = i < s.children;
      k.g.position.set(home.x + 2.4 + i * 0.9, 0, home.z + 3.8);
    });
    spouse.g.visible = !!s.spouse;
    avatar.topM.color.set(s.health < 40 ? 0x8d8d8d : 0x1e88e5);

    const tgt = s.target;
    if (lastVersion === -1) {
      aPos = { x: tgt.x, z: tgt.z };
      aFrom = { x: tgt.x, z: tgt.z };
      aTo = { x: tgt.x, z: tgt.z };
      walking = false;
    } else if (s.version !== lastVersion) {
      aFrom = { x: aPos.x, z: aPos.z };
      aTo = { x: tgt.x, z: tgt.z };
      const dx = aTo.x - aFrom.x, dz = aTo.z - aFrom.z;
      if (Math.abs(dx) + Math.abs(dz) > 0.05) facing = Math.atan2(dx, dz);
      aStart = performance.now();
      walking = true;
    }
    lastVersion = s.version;
  }

  function updateSky(now, s) {
    const hour = now.getHours() + now.getMinutes() / 60;
    const az = Math.PI * (hour - 6) / 12;
    const sunE = Math.sin(az);
    const daylight = clamp((sunE + 0.15) / 0.3, 0, 1);
    const dusk = Math.max(0, 1 - Math.abs(sunE) / 0.22);
    const harm = !!(s && s.harmattan);
    const rainy = !!(s && s.rainy);

    const dx = -Math.cos(az) * 0.7, dy = Math.max(sunE, 0.15), dz = 0.5;
    const len = Math.hypot(dx, dy, dz);
    const nx = dx / len, ny = dy / len, nz = dz / len;

    sun.position.set(nx * 80, ny * 80, nz * 80);
    sun.intensity = Math.max(sunE, 0) * 1.6 * (harm ? 0.6 : 1);
    sun.castShadow = sunE > 0.02;
    moon.position.set(-nx * 80, 60, -nz * 80);
    moon.intensity = (1 - daylight) * 0.35;
    hemi.intensity = 0.3 + 0.5 * daylight;
    hemi.color.copy(C.nightHemi).lerp(C.dayHemi, daylight);

    const bg = C.tmp.copy(C.nightBg).lerp(C.dayBg, daylight);
    bg.lerp(C.dusk, dusk * 0.6);
    if (harm) bg.lerp(C.harm, 0.45);
    if (rainy) bg.lerp(C.rainBg, 0.5);
    scene.background.copy(bg);
    scene.fog.color.copy(bg);
    scene.fog.near = harm ? 25 : 60;
    scene.fog.far = harm ? 110 : 160;
    renderer.toneMappingExposure = 0.9 + 0.25 * daylight;

    const night = daylight < 0.35;
    litMats.forEach((m) => { m.emissiveIntensity = night ? 1.1 : 0; });
    lampMats.forEach((m) => { m.emissiveIntensity = night ? 2.0 : 0; });

    stars.visible = daylight < 0.5;
    stars.material.opacity = 1 - daylight;
    sunMesh.visible = sunE > -0.05;
    sunMesh.position.set(nx * 190, ny * 190, nz * 190);
    moonMesh.visible = sunE < 0.1;
    moonMesh.position.set(-nx * 190, 120, -nz * 190);
    dust.visible = harm;
    rain.visible = rainy;
    clouds.forEach((c) => { c.material.opacity = 0.6 * daylight * (harm ? 0.5 : 1); });
  }

  function updateCity(t) {
    cars.forEach((c) => {
      c.g.position.set(wrap(c.x0 + c.dir * c.speed * t), 0, c.z);
      c.g.rotation.y = c.dir > 0 ? 0 : Math.PI;
    });
    npcs.forEach((n) => {
      n.p.g.position.set(wrap(n.x0 + n.dir * n.speed * t), 0, n.z);
      n.p.g.rotation.y = n.dir > 0 ? Math.PI / 2 : -Math.PI / 2;
      pose(n.p, Math.sin(t * n.speed * 5 + n.phase) * 0.5);
    });
    palmSways.forEach((s) => { s.inner.rotation.z = -0.4 + Math.sin(t * 0.9 + s.phase) * 0.08; });
    parents.forEach((p) => { if (p.g.visible) pose(p, 0); });
  }

  function updateAvatar(now) {
    if (walking) {
      const t = clamp((now - aStart) / 1600, 0, 1);
      const e = ease(t);
      aPos = { x: aFrom.x + (aTo.x - aFrom.x) * e, z: aFrom.z + (aTo.z - aFrom.z) * e };
      if (t >= 1) walking = false;
    }
    const swing = walking ? Math.sin(now * 0.012) * 0.5 : 0;
    avatar.g.position.set(aPos.x, walking ? Math.abs(Math.sin(now * 0.012)) * 0.08 : 0, aPos.z);
    avatar.g.rotation.y = facing;
    pose(avatar, swing);
    spouse.g.position.set(aPos.x + 1.2, 0, aPos.z + 0.3);
    spouse.g.rotation.y = facing;
  }

  function updateWeather(dt) {
    if (dust.visible) {
      const a = dust.geometry.attributes.position.array;
      for (let i = 0; i < a.length; i += 3) {
        a[i] += dt * 3;
        if (a[i] > 45) a[i] -= 90;
      }
      dust.geometry.attributes.position.needsUpdate = true;
    }
    if (rain.visible) {
      const a = rain.geometry.attributes.position.array;
      for (let i = 1; i < a.length; i += 3) {
        a[i] -= dt * 22;
        if (a[i] < 0) a[i] += 24;
      }
      rain.geometry.attributes.position.needsUpdate = true;
    }
    clouds.forEach((c) => {
      c.position.x += dt * 2;
      if (c.position.x > 130) c.position.x = -130;
    });
  }

  // ---------- الكاميرا والمس ----------
  let yaw = 0.7, pitch = 0.6, dist = 60;
  function updateCamera() {
    const cp = Math.cos(pitch);
    camera.position.set(Math.sin(yaw) * cp * dist, Math.sin(pitch) * dist, Math.cos(yaw) * cp * dist);
    camera.lookAt(0, 1, -2);
  }

  const el = renderer.domElement;
  const pts = new Map();
  let lastPinch = 0;
  el.addEventListener('pointerdown', (e) => {
    pts.set(e.pointerId, { x: e.clientX, y: e.clientY });
    el.setPointerCapture(e.pointerId);
  });
  el.addEventListener('pointermove', (e) => {
    const p = pts.get(e.pointerId);
    if (!p) return;
    if (pts.size === 1) {
      yaw -= (e.clientX - p.x) * 0.008;
      pitch = clamp(pitch + (e.clientY - p.y) * 0.005, 0.2, 1.35);
    } else if (pts.size >= 2) {
      const arr = Array.from(pts.values());
      const d = Math.hypot(arr[0].x - arr[1].x, arr[0].y - arr[1].y);
      if (lastPinch > 0 && d > 0) dist = clamp(dist * (lastPinch / d), 35, 110);
      lastPinch = d;
    }
    p.x = e.clientX;
    p.y = e.clientY;
  });
  const endPointer = (e) => { pts.delete(e.pointerId); lastPinch = 0; };
  el.addEventListener('pointerup', endPointer);
  el.addEventListener('pointercancel', endPointer);

  window.addEventListener('resize', () => {
    renderer.setSize(window.innerWidth, window.innerHeight);
    camera.aspect = window.innerWidth / window.innerHeight;
    camera.updateProjectionMatrix();
  });

  // ---------- الحلقة الرئيسية ----------
  let last = performance.now();
  let clock = 0;
  function frame(now) {
    const dt = Math.min(0.05, (now - last) / 1000);
    last = now;
    clock += dt;
    updateSky(new Date(), state);
    updateCity(clock);
    updateAvatar(now);
    updateWeather(dt);
    updateCamera();
    renderer.render(scene, camera);
    requestAnimationFrame(frame);
  }
  requestAnimationFrame(frame);

  // يستدعيها Flutter عند تغيّر حالة اللعبة
  window.update = applyState;
})();
</script>
</body>
</html>
''';
