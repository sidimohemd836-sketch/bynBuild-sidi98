import 'package:flutter/material.dart';
import 'game.dart';
import 'scene3d.dart';

void main() => runApp(const LifeSimApp());

class LifeSimApp extends StatelessWidget {
  const LifeSimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'محاكي الحياة',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF00796B),
        useMaterial3: true,
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _nameCtrl = TextEditingController();
  GameState? _g;
  int _tab = 0;

  V3 _sceneTarget = const V3(0, 0, 14.5);
  int _sceneVersion = 0;

  static const _lifeChoices = [
    Activity.rest,
    Activity.overtime,
    Activity.sideHustle,
    Activity.study,
    Activity.course,
    Activity.doctor,
    Activity.familyVisit,
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _start() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _snack('اكتب اسمك أولًا');
      return;
    }
    final g = GameState(name);
    setState(() {
      _g = g;
      _tab = 0;
      _sceneTarget = placeFor(Activity.rest, g);
    });
  }

  void _choose(Activity a, {Career? job, Neighborhood? house}) {
    final err = _g!.setPlan(a, jobTarget: job, houseTarget: house);
    if (err != null) {
      _snack(err);
      return;
    }
    setState(() {});
    _snack('الخطة: ${activityLabel(a)}');
  }

  void _endMonth() {
    final g = _g!;
    // نحسب وجهة الشخص قبل أن تتغير الحالة، ثم يمشي إليها في المشهد
    _sceneTarget = placeFor(g.plan, g);
    _sceneVersion++;
    g.endMonth();
    setState(() {});
  }

  void _newLife() {
    setState(() {
      _g = null;
      _tab = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = _g;
    return Scaffold(
      appBar: AppBar(
        title: const Text('محاكي الحياة في موريتانيا'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: g == null ? _welcome() : _pageFor(g),
      ),
      bottomNavigationBar: g == null
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'حياتي',
                ),
                NavigationDestination(
                  icon: Icon(Icons.work_outline),
                  selectedIcon: Icon(Icons.work),
                  label: 'العمل',
                ),
                NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet),
                  label: 'المال',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people),
                  label: 'الأسرة',
                ),
              ],
            ),
    );
  }

  Widget _pageFor(GameState g) {
    switch (_tab) {
      case 1:
        return _workTab(g);
      case 2:
        return _moneyTab(g);
      case 3:
        return _familyTab(g);
      default:
        return _lifeTab(g);
    }
  }

  // ===================== عناصر مشتركة =====================

  Widget _card({required Widget child, Color? color}) {
    return Card(
      color: color,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: child,
      ),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _bar(String label, int value, int max, Color color) {
    double ratio = max == 0 ? 0.0 : value / max;
    if (ratio < 0) ratio = 0;
    if (ratio > 1) ratio = 1;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label),
              const Spacer(),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text('$value / $max'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            color: color,
          ),
        ],
      ),
    );
  }

  Widget _welcome() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_city, size: 72),
              const SizedBox(height: 12),
              const Text(
                'ابدأ حياتك في نواكشوط',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'كل شهر تختار نشاطًا واحدًا، وتدير فيه دخلك ومصاريفك وصحتك وعلاقاتك بأهلك وجيرانك. '
                'الأسعار ترتفع، والمرض يأتي في موسمه، والوظيفة قد تُفقد في أي وقت. '
                'وترى مدينتك في مشهد ثلاثي الأبعاد: يتعاقب فيه الليل والنهار، ويمشي الناس وتمرّ السيارات، ويتغير فيه الطقس وتكبر أسرتك معك.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسمك',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _start(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _start,
                  child: const Text('ابدأ الحياة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===================== تبويب حياتي =====================

  Widget _lifeTab(GameState g) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 260,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: City3D(
              game: g,
              target: _sceneTarget,
              version: _sceneVersion,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 6, bottom: 12),
          child: Text(
            'اسحب لتدوير المدينة، وقرّب بإصبعين لتكبيرها',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                g.name,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('العمر ${g.age} سنة - ${g.monthName} ${g.year}'),
              const SizedBox(height: 8),
              Text(
                'المال: ${g.money} أوقية',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              if (g.debt > 0)
                Text(
                  'الديون: ${g.debt} أوقية',
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
        if (g.over)
          _card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Column(
              children: [
                const Text(
                  'انتهت الحياة',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(g.endReason, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('النتيجة: ${g.score}'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _newLife,
                  child: const Text('ابدأ حياة جديدة'),
                ),
              ],
            ),
          ),
        _card(
          child: Column(
            children: [
              _bar('الصحة', g.health, 100, Colors.redAccent),
              _bar('الضغط النفسي', g.stress, 100, Colors.deepOrange),
              _bar('السعادة', g.happiness, 100, Colors.amber),
              _bar('السمعة', g.reputation, 100, Colors.purple),
              if (g.studyNeeded > 0)
                _bar('التقدم في الدراسة', g.studyProgress, g.studyNeeded, Colors.blue),
            ],
          ),
        ),
        _title('خطة هذا الشهر'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in _lifeChoices)
              ChoiceChip(
                label: Text(activityLabel(a)),
                selected: g.plan == a,
                onSelected: g.over ? null : (_) => _choose(a),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text('الخطة الحالية: ${activityLabel(g.plan)}'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: g.over ? null : _endMonth,
          icon: const Icon(Icons.skip_next),
          label: const Text('إنهاء الشهر'),
        ),
        const SizedBox(height: 16),
        _title('ماذا حدث الشهر الماضي؟'),
        _card(
          child: g.lastReport.isEmpty
              ? const Text('لم ينتهِ أي شهر بعد.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in g.lastReport)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('• $line'),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  // ===================== تبويب العمل =====================

  Widget _workTab(GameState g) {
    final job = g.career;
    final info = <Widget>[];
    if (job == null) {
      info.add(const Text(
        'أنت بلا عمل حاليًا. اختر وظيفة من القائمة أدناه وقدّم عليها، ثم أنهِ الشهر من تبويب حياتي.',
      ));
    } else {
      final t = job.tiers[g.tier];
      info.add(Text(
        job.name,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ));
      info.add(Text('المنصب: ${t.title}'));
      info.add(Text('الراتب الأساسي: ${t.pay} أوقية شهريًا'));
      info.add(Text('مدة الخدمة في هذا المنصب: ${g.tenure} شهرًا'));
      info.add(Text(job.formal ? 'عقد رسمي مع الضمان الاجتماعي' : 'عمل غير رسمي بلا ضمان'));
      if (g.tier < job.maxTier) {
        info.add(Text('الترقية التالية: ${job.tiers[g.tier + 1].title}'));
      }
      info.add(const SizedBox(height: 8));
      info.add(
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: g.over
                ? null
                : () {
                    g.quitJob();
                    setState(() {});
                  },
            child: const Text('ترك العمل'),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: info,
          ),
        ),
        if (g.plan == Activity.applyJob && g.applyTarget != null)
          _card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Text(
              'خطة التقديم: ${g.applyTarget!.name}. أنهِ الشهر من تبويب حياتي لتعرف النتيجة.',
            ),
          ),
        _title('سوق العمل'),
        for (final c in careers) _jobTile(g, c),
      ],
    );
  }

  Widget _jobTile(GameState g, Career c) {
    final reason = g.blockReason(Activity.applyJob, jobTarget: c);
    final canApply = reason == null && !g.over;
    return _card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  'الأجر: ${c.tiers.first.pay} - ${c.tiers.last.pay} أوقية - '
                  '${c.formal ? 'رسمي' : 'غير رسمي'}',
                ),
                Text(
                  'يتطلب: ${educationLabel(c.minEdu)}'
                  '${c.minRep > 0 ? ' وسمعة ${c.minRep}' : ''}',
                ),
                Text('فرصة القبول: ${g.applyChance(c)}%'),
                if (reason != null)
                  Text(reason, style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: canApply ? () => _choose(Activity.applyJob, job: c) : null,
            child: const Text('قدّم'),
          ),
        ],
      ),
    );
  }

  // ===================== تبويب المال =====================

  Widget _moneyTab(GameState g) {
    final items = g.expenseItems();
    final total = items.fold<int>(0, (sum, e) => sum + e.$2);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ملخص مالي', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('الراتب الشهري الحالي: ${g.currentPay} أوقية'),
              Text('مصاريف الشهر المقبل تقديرًا: $total أوقية'),
              Text('المال المتوفر: ${g.money} أوقية'),
              if (g.debt > 0)
                Text(
                  'الديون: ${g.debt} أوقية',
                  style: const TextStyle(color: Colors.red),
                ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('تفاصيل المصاريف', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              for (final e in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(child: Text(e.$1)),
                      Text('${e.$2}'),
                    ],
                  ),
                ),
            ],
          ),
        ),
        _title('السكن'),
        _card(
          child: Text(
            g.livesWithFamily
                ? 'تسكن مع أهلك في ${g.home.name} دون إيجار، وتساهم في الطعام.'
                : 'تسكن في ${g.home.name} بإيجار ${g.home.rent} أوقية شهريًا.',
          ),
        ),
        for (final n in neighborhoods) _houseTile(g, n),
      ],
    );
  }

  Widget _houseTile(GameState g, Neighborhood n) {
    final reason = g.blockReason(Activity.moveHouse, houseTarget: n);
    final canMove = reason == null && !g.over;
    return _card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('إيجار ${n.rent} - مواصلات ${n.transport} شهريًا'),
                Text(n.note),
                if (reason != null)
                  Text(reason, style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: canMove ? () => _choose(Activity.moveHouse, house: n) : null,
            child: const Text('انتقل'),
          ),
        ],
      ),
    );
  }

  // ===================== تبويب الأسرة =====================

  Widget _familyTab(GameState g) {
    final marryReason = g.blockReason(Activity.marry);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الأسرة', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('الوالدان على قيد الحياة: ${g.parentsAlive}'),
              Text(g.spouse ? 'أنت متزوج' : 'أنت أعزب'),
              Text('عدد الأبناء: ${g.children}'),
              Text(
                g.chronicIllness
                    ? 'لديك مرض مزمن يحتاج دواءً شهريًا'
                    : 'لا توجد أمراض مزمنة مسجلة',
              ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الزواج', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('المهر والعرس يكلّفان 60000 أوقية، ونسبة نجاح الخطوبة 70%.'),
              if (marryReason != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(marryReason, style: const TextStyle(color: Colors.red)),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: (g.over || marryReason != null)
                    ? null
                    : () => _choose(Activity.marry),
                child: const Text('اختر الخطوبة والزواج لهذا الشهر'),
              ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('المجتمع والسمعة', style: TextStyle(fontWeight: FontWeight.bold)),
              _bar('السمعة', g.reputation, 100, Colors.purple),
              const Text(
                'تزيد السمعة بحضور الأعراس والعزاء وبالعمل الجيد، '
                'وتقل بالتقصير تجاه الجيران والأهل.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
