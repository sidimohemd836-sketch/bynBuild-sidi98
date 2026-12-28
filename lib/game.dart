import 'dart:math';

// ===================== التعليم =====================

enum Education { none, middle, bac, university, master }

String educationLabel(Education e) => switch (e) {
      Education.none => 'بدون شهادة',
      Education.middle => 'الإعدادية',
      Education.bac => 'البكالوريا',
      Education.university => 'الإجازة الجامعية',
      Education.master => 'الماستر أو التخصص',
    };

// ===================== الأنشطة =====================

enum Activity {
  rest,
  overtime,
  sideHustle,
  study,
  course,
  doctor,
  familyVisit,
  applyJob,
  moveHouse,
  marry,
}

String activityLabel(Activity a) => switch (a) {
      Activity.rest => 'الراحة في البيت',
      Activity.overtime => 'ساعات عمل إضافية',
      Activity.sideHustle => 'بيع الشاي والأكل على الرصيف',
      Activity.study => 'الدراسة للحصول على شهادة',
      Activity.course => 'دورة تكوين مهني',
      Activity.doctor => 'زيارة الطبيب',
      Activity.familyVisit => 'زيارة الأهل في الداخل',
      Activity.applyJob => 'التقديم لوظيفة',
      Activity.moveHouse => 'الانتقال إلى حي آخر',
      Activity.marry => 'الخطوبة والزواج',
    };

const List<String> monthNames = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'ماي', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

int _clampi(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

// ===================== الأحياء =====================

class Neighborhood {
  const Neighborhood(this.name, this.rent, this.transport, this.floodRisk, this.note);
  final String name;
  final int rent;
  final int transport;
  final bool floodRisk;
  final String note;
}

const List<Neighborhood> neighborhoods = [
  Neighborhood('توجنين', 6000, 3500, false, 'بعيد عن أغلب أماكن العمل، لكن الإيجار رخيص'),
  Neighborhood('السبخة', 7000, 2000, true, 'حي شعبي، ومعرّض لمياه الأمطار في الخريف'),
  Neighborhood('عرفات', 8500, 2000, false, 'وسط شعبي قريب من الأسواق'),
  Neighborhood('الميناء', 9000, 1500, false, 'قريب من الميناء والعمل الثقيل، والغبار كثير'),
  Neighborhood('دار النعيم', 12000, 1500, false, 'حي متوسط الحال وخدماته جيدة'),
  Neighborhood('تفرغ زينة', 14000, 1500, false, 'من أرقى أحياء العاصمة'),
];

// ===================== الوظائف =====================

class Tier {
  const Tier(this.title, this.pay);
  final String title;
  final int pay;
}

class Career {
  const Career({
    required this.name,
    required this.minEdu,
    required this.minRep,
    required this.formal,
    required this.seasonal,
    required this.stressMonthly,
    required this.healthMonthly,
    required this.difficulty,
    required this.tiers,
    this.promoteCost = 0,
  });

  final String name;
  final Education minEdu;
  final int minRep;
  final bool formal;
  final bool seasonal;
  final int stressMonthly;
  final int healthMonthly;
  final int difficulty;
  final List<Tier> tiers;
  final int promoteCost;

  int get maxTier => tiers.length - 1;
}

const List<Career> careers = [
  Career(
    name: 'بيع الشاي المتجول',
    minEdu: Education.none, minRep: 0, formal: false, seasonal: false,
    stressMonthly: 4, healthMonthly: -2, difficulty: 0,
    tiers: [Tier('بائع شاي متجول', 9000), Tier('صاحب كشك شاي', 13000)],
    promoteCost: 25000,
  ),
  Career(
    name: 'عامل بناء يومي',
    minEdu: Education.none, minRep: 0, formal: false, seasonal: true,
    stressMonthly: 8, healthMonthly: -5, difficulty: 5,
    tiers: [Tier('عامل بناء', 11000), Tier('مقاول صغير', 17000)],
  ),
  Career(
    name: 'حمّال في السوق المركزي',
    minEdu: Education.none, minRep: 0, formal: false, seasonal: false,
    stressMonthly: 7, healthMonthly: -6, difficulty: 5,
    tiers: [Tier('حمّال', 10000), Tier('مشرف على الحمالين', 14000)],
  ),
  Career(
    name: 'سائق طاكسي',
    minEdu: Education.none, minRep: 5, formal: false, seasonal: false,
    stressMonthly: 9, healthMonthly: -2, difficulty: 10,
    tiers: [Tier('سائق بسيارة مستأجرة', 12000), Tier('سائق بسيارته الخاصة', 21000)],
    promoteCost: 60000,
  ),
  Career(
    name: 'عامل في الميناء',
    minEdu: Education.middle, minRep: 5, formal: true, seasonal: false,
    stressMonthly: 9, healthMonthly: -4, difficulty: 25,
    tiers: [Tier('عامل ميناء', 22000), Tier('مشرف وردية', 28000), Tier('رئيس فريق', 35000)],
  ),
  Career(
    name: 'بائع في متجر',
    minEdu: Education.bac, minRep: 0, formal: false, seasonal: false,
    stressMonthly: 6, healthMonthly: -1, difficulty: 20,
    tiers: [Tier('بائع', 15000), Tier('مشرف متجر', 20000)],
  ),
  Career(
    name: 'موظف في وزارة',
    minEdu: Education.bac, minRep: 10, formal: true, seasonal: false,
    stressMonthly: 5, healthMonthly: 0, difficulty: 40,
    tiers: [Tier('موظف إداري', 30000), Tier('رئيس مصلحة', 42000)],
  ),
  Career(
    name: 'محاسب في شركة',
    minEdu: Education.university, minRep: 10, formal: true, seasonal: false,
    stressMonthly: 10, healthMonthly: -2, difficulty: 45,
    tiers: [Tier('محاسب', 35000), Tier('رئيس قسم المحاسبة', 48000)],
  ),
  Career(
    name: 'مهندس',
    minEdu: Education.university, minRep: 15, formal: true, seasonal: false,
    stressMonthly: 12, healthMonthly: -2, difficulty: 55,
    tiers: [Tier('مهندس', 50000), Tier('مهندس أول', 70000)],
  ),
  Career(
    name: 'طبيب',
    minEdu: Education.master, minRep: 20, formal: true, seasonal: false,
    stressMonthly: 20, healthMonthly: -6, difficulty: 70,
    tiers: [Tier('طبيب عام', 60000), Tier('طبيب اختصاص', 90000)],
  ),
];

// ===================== الأحداث =====================

class GameEvent {
  GameEvent({required this.weight, required this.when, required this.run});
  final int weight;
  final bool Function(GameState s) when;
  final String Function(GameState s) run;
}

final List<GameEvent> _events = [
  GameEvent(
    weight: 3,
    when: (s) => s.isHarmattan,
    run: (s) {
      final cost = s.career?.formal == true ? 500 : 1500;
      s.health -= 6;
      s.money -= cost;
      return 'موجة غبار الهبوب أصابتك بنزلة برد، واشتريت دواءً بـ$cost أوقية.';
    },
  ),
  GameEvent(
    weight: 2,
    when: (s) => s.isMalariaSeason,
    run: (s) {
      final med = (3000 * s.priceIndex).round();
      final cost = s.career?.formal == true ? med ~/ 2 : med;
      s.health -= 12;
      s.money -= cost;
      return 'أصابتك الملاريا في موسم البعوض، وكلّف العلاج $cost أوقية.';
    },
  ),
  GameEvent(
    weight: 4,
    when: (s) => s.home.floodRisk && s.isRainy,
    run: (s) {
      s.money -= 6000;
      s.stress += 8;
      return 'فاضت مياه الأمطار في شارعكم ودخلت البيت، وخسرت أشياء بقيمة 6000 أوقية.';
    },
  ),
  GameEvent(
    weight: 2,
    when: (s) => true,
    run: (s) {
      s.money -= 2000;
      return 'انقطع الماء من الشبكة، فاشتريت صهريجًا من السقّاء بـ2000 أوقية.';
    },
  ),
  GameEvent(
    weight: 3,
    when: (s) => true,
    run: (s) {
      s.stress += 5;
      return 'انقطعت الكهرباء أيامًا عديدة، والحرارة لا تُحتمل في البيت.';
    },
  ),
  GameEvent(
    weight: 2,
    when: (s) => true,
    run: (s) {
      s.priceIndex *= 1.04;
      return 'ارتفعت أسعار الأرز والزيت والوقود، فصارت المعيشة أغلى.';
    },
  ),
  GameEvent(
    weight: 3,
    when: (s) => true,
    run: (s) {
      const cost = 5000;
      if (s.money >= cost) {
        s.money -= cost;
        s.reputation += 3;
        return 'دعاك جارك لعرس ابنه، فحضرت وقدّمت النقوط بـ$cost أوقية.';
      }
      s.reputation -= 4;
      s.stress += 3;
      return 'اعتذرت عن عرس جارك لضيق الحال، وتكلم الناس عنك.';
    },
  ),
  GameEvent(
    weight: 2,
    when: (s) => true,
    run: (s) {
      const cost = 3000;
      if (s.money >= cost) {
        s.money -= cost;
        s.reputation += 3;
        return 'توفي أحد جيرانك، فذهبت للعزاء وساهمت بـ$cost أوقية.';
      }
      s.reputation -= 3;
      return 'توفي أحد جيرانك ولم تستطع المشاركة في العزاء، فلامك الناس.';
    },
  ),
  GameEvent(
    weight: 2,
    when: (s) => true,
    run: (s) {
      if (s.money >= 15000) {
        s.money -= 15000;
        s.reputation += 2;
        s.happiness += 2;
        return 'طلب منك قريب قرضًا بـ15000 أوقية، فأعطيته، والمال لم يرجع بعد.';
      }
      s.happiness -= 3;
      s.reputation -= 2;
      return 'طلب منك قريب قرضًا، ولم تملك المبلغ، فانزعج منك.';
    },
  ),
  GameEvent(
    weight: 2,
    when: (s) => true,
    run: (s) {
      if (s.money >= 5000) {
        s.money -= 5000;
        s.reputation -= 3;
        return 'طلب موظف رشوة لإنهاء ملفك، فدفعتها على مضض.';
      }
      s.stress += 6;
      return 'تأخر ملفك في الإدارة لأنك لم تدفع الرشوة، فصرت تركض بين المكاتب.';
    },
  ),
  GameEvent(
    weight: 2,
    when: (s) => true,
    run: (s) {
      s.money -= 2000;
      return 'أوقفتك الشرطة عند نقطة التفتيش وغرّمتك 2000 أوقية.';
    },
  ),
  GameEvent(
    weight: 1,
    when: (s) => s.career?.name == 'سائق طاكسي' || s.career?.name == 'عامل في الميناء',
    run: (s) {
      s.health -= 15;
      s.money -= 8000;
      s.stress += 10;
      return 'تعرضت لحادث أثناء العمل، وكلّف العلاج 8000 أوقية.';
    },
  ),
  GameEvent(
    weight: 1,
    when: (s) => true,
    run: (s) {
      s.money -= 8000;
      return 'تعطل هاتفك، وكلّف إصلاحه 8000 أوقية.';
    },
  ),
  GameEvent(
    weight: 2,
    when: (s) => s.career?.formal == true,
    run: (s) {
      s.money += 5000;
      s.reputation += 3;
      return 'منحك مديرك مكافأة بـ5000 أوقية وأثنى على عملك.';
    },
  ),
  GameEvent(
    weight: 1,
    when: (s) => s.money >= 20000,
    run: (s) {
      if (Random().nextBool()) {
        s.money += 40000;
        return 'عرض عليك صديقك شراكة في تجارة، فربحتم معًا 40000 أوقية.';
      }
      s.money -= 20000;
      return 'خسرت في شراكة مع صديقك، إذ تبيّن أن الصفقة لم تكن مضمونة.';
    },
  ),
  GameEvent(
    weight: 1,
    when: (s) => s.reputation >= 40 && s.money < 10000,
    run: (s) {
      s.money += 2000;
      s.reputation += 2;
      return 'ساعدك جيرانك بسلة من الطعام والمال في وقت ضيق.';
    },
  ),
  GameEvent(
    weight: 2,
    when: (s) => s.parentsAlive > 0,
    run: (s) {
      s.money -= 6000;
      s.happiness -= 4;
      return 'مرض أحد والديك في الداخل، وأرسلت له 6000 أوقية للعلاج.';
    },
  ),
  GameEvent(
    weight: 1,
    when: (s) => s.parentsAlive > 0 && s.age >= 45,
    run: (s) {
      s.parentsAlive -= 1;
      s.money -= 15000;
      s.happiness -= 20;
      s.stress += 15;
      return 'توفي أحد والديك رحمه الله، وتكلّفت الفاتحة والعزاء 15000 أوقية.';
    },
  ),
];

// ===================== حالة اللعبة =====================

class GameState {
  GameState(this.name) {
    _r('بدأت حياتك في نواكشوط وتسكن مع أهلك في السبخة، ومعك 40000 أوقية.');
  }

  final String name;
  final Random _rnd = Random();

  int age = 18;
  int year = 2026;
  int month = 0;

  int money = 40000;
  int debt = 0;
  double priceIndex = 1.0;

  int health = 85;
  int stress = 25;
  int happiness = 55;
  int reputation = 30;

  int experience = 0;
  int lifetimeEarned = 0;
  Education edu = Education.middle;
  int studyProgress = 0;

  Career? career;
  int tier = 0;
  int tenure = 0;

  Neighborhood home = neighborhoods[1];
  bool livesWithFamily = true;
  int parentsAlive = 2;
  bool spouse = false;
  int children = 0;
  bool chronicIllness = false;

  bool over = false;
  String endReason = '';

  Activity plan = Activity.rest;
  Career? applyTarget;
  Neighborhood? moveTarget;

  List<String> lastReport = [];
  final List<String> log = [];

  // ---------- أدوات الوقت والموسم ----------

  String get monthName => monthNames[month];
  bool get isRainy => month >= 6 && month <= 8;
  bool get isMalariaSeason => month >= 6 && month <= 9;
  bool get isHarmattan => month == 10 || month == 11 || month <= 2;
  bool get isRamadan => month == 2;
  bool get isEid => month == 3;

  int get studyNeeded => switch (edu) {
        Education.middle => 100,
        Education.bac => 120,
        Education.university => 150,
        _ => 0,
      };

  Tier? get currentTier => career == null ? null : career!.tiers[tier];
  int get currentPay => currentTier?.pay ?? 0;

  int get score =>
      health + happiness + reputation + edu.index * 10 + tier * 10 + lifetimeEarned ~/ 100000 - debt ~/ 10000;

  // ---------- المصاريف ----------

  List<(String, int)> expenseItems() {
    final idx = priceIndex;
    final items = <(String, int)>[];
    if (!livesWithFamily) items.add(('إيجار ${home.name}', home.rent));

    final foodFactor = (1.0 + (spouse ? 0.8 : 0.0) + children * 0.4) *
        (livesWithFamily ? 0.7 : 1.0) *
        (isRamadan ? 1.3 : 1.0);
    items.add(('الطعام', (9000 * idx * foodFactor).round()));
    items.add(('الماء والكهرباء', (2500 * idx).round()));
    items.add(('الهاتف والإنترنت', (800 * idx).round()));
    items.add(('المواصلات', (home.transport * idx).round()));
    if (children > 0) items.add(('مدرسة الأبناء', children * 1500));
    if (chronicIllness) {
      final med = (3000 * idx).round();
      items.add(('دواء مزمن', career?.formal == true ? med ~/ 2 : med));
    }
    if (!livesWithFamily && parentsAlive > 0) {
      items.add(('مساعدة الوالدين في الداخل', 2000 * parentsAlive));
    }
    if (debt > 0) items.add(('فوائد الديون', (debt * 0.1).round()));
    if (isEid) items.add(('عيدية وهدايا العيد', 5000));
    return items;
  }

  // ---------- قواعد الإمكان ----------

  /// يعيد سببًا إن لم يكن النشاط ممكنًا، أو null إن كان ممكنًا.
  String? blockReason(Activity a, {Career? jobTarget, Neighborhood? houseTarget}) {
    switch (a) {
      case Activity.rest:
      case Activity.sideHustle:
        return null;
      case Activity.overtime:
        return career == null ? 'لا تعمل حاليًا' : null;
      case Activity.study:
        if (edu == Education.master) return 'وصلت إلى أعلى تعليم متاح';
        if (money < 2000) return 'لا تملك رسوم الدراسة الشهرية (2000 أوقية)';
        return null;
      case Activity.course:
        return money < 4000 ? 'لا تملك رسوم الدورة (4000 أوقية)' : null;
      case Activity.doctor:
        return money < 3000 ? 'لا تملك أجرة الطبيب (3000 أوقية)' : null;
      case Activity.familyVisit:
        return money < 8000 ? 'لا تملك تكلفة السفر والهدايا (8000 أوقية)' : null;
      case Activity.applyJob:
        if (jobTarget == null) return 'اختر الوظيفة التي تريد التقديم لها';
        if (jobTarget == career) return 'أنت تعمل في هذه الوظيفة بالفعل';
        if (edu.index < jobTarget.minEdu.index) return 'مؤهلك الدراسي لا يكفي لهذه الوظيفة';
        if (reputation < jobTarget.minRep) return 'سمعتك لا تكفي لهذه الوظيفة';
        return null;
      case Activity.moveHouse:
        if (houseTarget == null) return 'اختر الحي الذي تريد الانتقال إليه';
        if (houseTarget == home && !livesWithFamily) return 'أنت تسكن هناك بالفعل';
        final need = houseTarget.rent * 2 + 5000;
        if (money < need) return 'تحتاج إلى $need أوقية للإيجار المقدم والنقل';
        return null;
      case Activity.marry:
        if (age < 22) return 'العمر ما زال مبكرًا للزواج';
        if (spouse) return 'أنت متزوج بالفعل';
        if (money < 60000) return 'تحتاج إلى 60000 أوقية للمهر والعرس';
        return null;
    }
  }

  /// نسبة قبولك في وظيفة بحسب الخبرة والتعليم والسمعة وصعوبة الوظيفة.
  int applyChance(Career c) {
    final expBonus = min(experience, 120) ~/ 4;
    final raw = 50 + expBonus + edu.index * 5 + reputation ~/ 4 - c.difficulty;
    return _clampi(raw, 5, 90);
  }

  String? setPlan(Activity a, {Career? jobTarget, Neighborhood? houseTarget}) {
    if (over) return 'انتهت الحياة';
    final reason = blockReason(a, jobTarget: jobTarget, houseTarget: houseTarget);
    if (reason != null) return reason;
    plan = a;
    applyTarget = jobTarget;
    moveTarget = houseTarget;
    return null;
  }

  void quitJob() {
    if (over || career == null) return;
    log.insert(0, 'تركت عملك في ${career!.name}.');
    career = null;
    tier = 0;
    tenure = 0;
    reputation = _clampi(reputation - 2, 0, 100);
  }

  // ---------- نهاية الشهر ----------

  void endMonth() {
    if (over) return;
    lastReport = [];

    _earnSalary();
    _runPlan();
    _payExpenses();
    _healthAndStress();
    if (_rnd.nextInt(100) < 55) _rollEvent();
    _clampAll();
    _advanceTime();
    _checkEnd();

    plan = Activity.rest;
    applyTarget = null;
    moveTarget = null;
  }

  void _earnSalary() {
    final c = career;
    if (c == null) {
      stress += 3;
      _r('لا دخل لك هذا الشهر لأنك بلا عمل.');
      return;
    }

    var pay = c.tiers[tier].pay.toDouble();
    if (c.seasonal && isRainy) pay *= 0.5; // توقف أغلب أعمال البناء في الأمطار
    if (!c.formal) pay *= 0.75 + _rnd.nextDouble() * 0.5; // دخل غير مستقر

    final amount = pay.round();
    money += amount;
    lifetimeEarned += amount;
    tenure++;
    experience++;
    _r('دخلك من عملك كـ${c.tiers[tier].title}: $amount أوقية.');

    final layoffChance = (c.formal ? 0.015 : 0.06) + (stress >= 80 ? 0.05 : 0.0);
    if (_rnd.nextDouble() < layoffChance) {
      _r('فقدت عملك في ${c.name}، ولم تعد تملك مصدر دخل ثابت.');
      reputation = _clampi(reputation - 2, 0, 100);
      stress += 10;
      career = null;
      tier = 0;
      tenure = 0;
      return;
    }

    if (tier < c.maxTier && tenure >= 12) {
      final chance = 0.12 + reputation / 400;
      if (_rnd.nextDouble() < chance) {
        if (money >= c.promoteCost) {
          money -= c.promoteCost;
          tier++;
          tenure = 0;
          reputation += 3;
          happiness += 4;
          final extra = c.promoteCost > 0 ? ' واشتريت ما يلزم بـ${c.promoteCost} أوقية.' : '';
          _r('تمت ترقيتك إلى ${c.tiers[tier].title}!$extra');
        } else {
          _r('أُتيحت لك ترقية، لكن مدخراتك لا تكفي لشروطها (${c.promoteCost} أوقية).');
        }
      }
    }
  }

  void _runPlan() {
    var a = plan;
    final reason = blockReason(a, jobTarget: applyTarget, houseTarget: moveTarget);
    if (reason != null) {
      _r('لم تنفذ "${activityLabel(a)}": $reason.');
      a = Activity.rest;
    }

    switch (a) {
      case Activity.rest:
        stress -= 15;
        health += 4;
        _r('قضيت شهرك في الراحة والهدوء.');
      case Activity.overtime:
        final overtimePay = (career!.tiers[tier].pay * 0.4).round();
        money += overtimePay;
        lifetimeEarned += overtimePay;
        stress += 12;
        health -= 4;
        _r('عملت ساعات إضافية وربحت $overtimePay أوقية، لكنك أنهكت جسدك.');
      case Activity.sideHustle:
        final hustlePay = 2000 + _rnd.nextInt(5000);
        money += hustlePay;
        lifetimeEarned += hustlePay;
        stress += 5;
        health -= 2;
        _r('بعت الشاي والأكل على الرصيف في المساء وربحت $hustlePay أوقية.');
      case Activity.study:
        final scholarship = edu == Education.university && _rnd.nextInt(100) < 10;
        if (scholarship) {
          _r('حصلت على منحة جامعية هذا الشهر، فلم تدفع الرسوم.');
        } else {
          money -= 2000;
        }
        studyProgress += edu == Education.middle ? 20 : (edu == Education.bac ? 25 : 30);
        if (studyProgress >= studyNeeded) {
          edu = Education.values[edu.index + 1];
          studyProgress = 0;
          reputation += 5;
          _r('نجحت وحصلت على ${educationLabel(edu)}!');
        } else {
          _r('واصلت الدراسة، وتقدمك $studyProgress من $studyNeeded.');
        }
      case Activity.course:
        money -= 4000;
        experience += 2;
        reputation += 1;
        happiness += 2;
        _r('حضرت دورة تكوين مهني، واكتسبت خبرة إضافية في مجالك.');
      case Activity.doctor:
        final docCost = career?.formal == true ? 1500 : 3000;
        money -= docCost;
        health += 20;
        _r('ذهبت إلى الطبيب ودفعت $docCost أوقية.');
      case Activity.familyVisit:
        money -= 8000;
        happiness += 10;
        stress -= 5;
        reputation += 2;
        _r('زرت أهلك في الداخل وحملت لهم الهدايا، فارتاحت نفسك.');
      case Activity.applyJob:
        final job = applyTarget!;
        final chance = applyChance(job);
        if (_rnd.nextInt(100) < chance) {
          career = job;
          tier = 0;
          tenure = 0;
          stress += 5;
          happiness += 4;
          _r('قُبلت في وظيفة ${job.name}!');
        } else {
          stress += 4;
          _r('قدّمت على ${job.name} ولم تُقبل هذه المرة. فرصتك كانت $chance%.');
        }
      case Activity.moveHouse:
        final target = moveTarget!;
        final houseCost = target.rent * 2 + 5000;
        money -= houseCost;
        home = target;
        livesWithFamily = false;
        reputation += 1;
        _r('انتقلت إلى ${target.name} ودفعت $houseCost أوقية للإيجار المقدم والنقل.');
      case Activity.marry:
        if (_rnd.nextInt(100) < 70) {
          money -= 60000;
          spouse = true;
          happiness += 20;
          stress -= 10;
          reputation += 4;
          _r('تمت خطوبتك وزواجك، وكلّف المهر والعرس 60000 أوقية.');
        } else {
          stress += 5;
          _r('تأجل الزواج، فأهل العروس لم يوافقوا هذه المرة.');
        }
    }
  }

  void _payExpenses() {
    final items = expenseItems();
    final total = items.fold<int>(0, (sum, e) => sum + e.$2);
    _r('مصاريف الشهر: $total أوقية.');
    money -= total;

    if (money < 0) {
      debt += -money;
      money = 0;
      _r('لم يكفِ دخلك، فتراكمت عليك ديون. مجموع ديونك الآن $debt أوقية.');
    } else if (debt > 0) {
      final paid = min(money, debt);
      money -= paid;
      debt -= paid;
      _r('سددت $paid أوقية من ديونك.');
    }

    if (debt > 0) stress += 4;

    if (debt > home.rent * 3 && home.name != 'توجنين') {
      home = neighborhoods[0];
      livesWithFamily = false;
      reputation = _clampi(reputation - 5, 0, 100);
      _r('تراكمت الديون وطُلب منك إخلاء البيت، فانتقلت إلى توجنين.');
    }
  }

  void _healthAndStress() {
    final c = career;
    if (c != null) {
      health += c.healthMonthly;
      stress += c.stressMonthly;
    }
    stress -= 3;
    if (age >= 40) health -= 1;
    if (age >= 50) health -= 1;
    if (stress >= 80) {
      health -= 2;
      happiness -= 3;
    }
    if (health < 40) happiness -= 2;
    if (debt > 0) happiness -= 1;
    if (spouse) happiness += 1;

    if (!chronicIllness && age >= 45 && _rnd.nextInt(1000) < 15) {
      chronicIllness = true;
      _r('ظهرت نتائج تحاليلك: مرض مزمن يحتاج علاجًا منتظمًا كل شهر.');
    }
  }

  void _rollEvent() {
    final eligible = _events.where((e) => e.when(this)).toList();
    if (eligible.isEmpty) return;
    final total = eligible.fold<int>(0, (sum, e) => sum + e.weight);
    var roll = _rnd.nextInt(total);
    for (final e in eligible) {
      roll -= e.weight;
      if (roll < 0) {
        _r(e.run(this));
        return;
      }
    }
  }

  void _advanceTime() {
    month++;
    if (month == 12) {
      month = 0;
      age++;
      year++;
      _r('عام جديد $year، وعمرك الآن $age سنة.');
      if (spouse && children < 6 && _rnd.nextInt(100) < 12) {
        children++;
        _r('رُزقت بطفل جديد، والحياة صارت أغلى وأجمل.');
      }
    }
  }

  void _checkEnd() {
    if (health <= 0) {
      _finish('توفيت بعد صراع طويل مع المرض، وتذكّرك من حولك بالحرص على أهلك وعملك.');
    } else if (debt >= 250000) {
      _finish('انهارت حياتك تحت وطأة الديون، فصارت أيامك سدادًا لا ينتهي.');
    } else if (month == 0 && age >= 60 && _rnd.nextInt(100) < age - 55) {
      _finish('عشت حياة طويلة في نواكشوط، وتركت أثرًا طيبًا في قلوب من حولك.');
    } else if (age >= 95) {
      _finish('بلغت من العمر عتيًا، ورحلت بسلام بين أهلك وجيرانك.');
    }
  }

  void _finish(String reason) {
    over = true;
    endReason = reason;
    _r(reason);
  }

  void _clampAll() {
    health = _clampi(health, 0, 100);
    stress = _clampi(stress, 0, 100);
    happiness = _clampi(happiness, 0, 100);
    reputation = _clampi(reputation, 0, 100);
  }

  void _r(String msg) {
    lastReport.add(msg);
    log.insert(0, msg);
    if (log.length > 150) log.removeRange(150, log.length);
  }
}
