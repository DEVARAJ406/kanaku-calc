import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';

class LearnFinanceScreen extends StatefulWidget {
  const LearnFinanceScreen({super.key});

  @override
  State<LearnFinanceScreen> createState() => _LearnFinanceScreenState();
}

class _LearnFinanceScreenState extends State<LearnFinanceScreen> {
  final TextEditingController _glossarySearch = TextEditingController();
  int _quizIndex = 0;
  int _quizScore = 0;
  int? _selectedAnswer;
  bool _quizFinished = false;

  @override
  void dispose() {
    _glossarySearch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loc.t('learn_finance')),
          bottom: TabBar(
            tabs: [
              Tab(text: loc.t('lessons_title')),
              Tab(text: loc.t('glossary_title')),
              Tab(text: loc.t('quiz_title')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildLessonsTab(),
            _buildGlossaryTab(),
            _buildQuizTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _lessons.length,
      itemBuilder: (ctx, idx) {
        final lesson = _lessons[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: lesson.color.withOpacity(0.15),
              child: Icon(lesson.icon, color: lesson.color),
            ),
            title: Text(lesson.title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(lesson.subtitle),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lesson.body, style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: lesson.color.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Key Takeaway: ${lesson.keyTakeaway}',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, color: lesson.color),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGlossaryTab() {
    final query = _glossarySearch.text.trim().toLowerCase();
    final filtered = _glossary
        .where((g) =>
            g.term.toLowerCase().contains(query) ||
            g.definition.toLowerCase().contains(query))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            controller: _glossarySearch,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search terms (CAGR, XIRR, EMI, NAV...)',
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            itemBuilder: (_, idx) {
              final item = filtered[idx];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(item.term,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(item.definition),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuizTab() {
    if (_quizFinished) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      size: 64, color: Colors.amber),
                  const SizedBox(height: 12),
                  const Text('Quiz Completed!',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(
                    'Your Score: $_quizScore / ${_quizQuestions.length}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() {
                        _quizIndex = 0;
                        _quizScore = 0;
                        _selectedAnswer = null;
                        _quizFinished = false;
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retake Quiz'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final q = _quizQuestions[_quizIndex];
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LinearProgressIndicator(
          value: (_quizIndex + 1) / _quizQuestions.length,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 10),
        Text(
          'Question ${_quizIndex + 1} of ${_quizQuestions.length}  •  Score: $_quizScore',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q.question,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                ...q.options.asMap().entries.map((entry) {
                  final i = entry.key;
                  final opt = entry.value;
                  final isAnswered = _selectedAnswer != null;
                  final isCorrect = i == q.correctIndex;
                  final isChosen = i == _selectedAnswer;

                  Color? borderColor;
                  Color? fillColor;
                  if (isAnswered) {
                    if (isCorrect) {
                      borderColor = Colors.green;
                      fillColor = Colors.green.withOpacity(0.12);
                    } else if (isChosen) {
                      borderColor = Colors.redAccent;
                      fillColor = Colors.redAccent.withOpacity(0.12);
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: isAnswered
                          ? null
                          : () {
                              setState(() {
                                _selectedAnswer = i;
                                if (i == q.correctIndex) _quizScore++;
                              });
                            },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: fillColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: borderColor ??
                                cs.outline.withOpacity(0.3),
                            width: borderColor != null ? 1.8 : 1,
                          ),
                        ),
                        child: Text(opt,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  );
                }),
                if (_selectedAnswer != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '💡 ${q.explanation}',
                      style: const TextStyle(height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          if (_quizIndex + 1 >= _quizQuestions.length) {
                            _quizFinished = true;
                          } else {
                            _quizIndex++;
                            _selectedAnswer = null;
                          }
                        });
                      },
                      child: Text(_quizIndex + 1 >= _quizQuestions.length
                          ? 'See Final Score'
                          : 'Next Question'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static const List<({String title, String subtitle, String body, String keyTakeaway, IconData icon, Color color})> _lessons = [
    (
      title: 'How Compound Interest Works',
      subtitle: 'The 8th wonder of wealth building',
      body:
          'Compound interest means your returns begin earning their own returns. In the first few years growth looks modest, but over 15–25 years the compounding curve bends sharply upward. Starting 5 years earlier often beats investing twice as much later.',
      keyTakeaway: 'Time in the market matters more than timing the market.',
      icon: Icons.auto_graph_rounded,
      color: Color(0xFF4F46E5),
    ),
    (
      title: 'SIP & Rupee-Cost Averaging',
      subtitle: 'Why monthly investing reduces timing stress',
      body:
          'When you invest a fixed SIP every month, you automatically buy more mutual fund units when prices dip and fewer units when prices are high. Over market cycles, this lowers your average purchase cost without needing to predict highs and lows.',
      keyTakeaway: 'Keep SIPs running during market corrections.',
      icon: Icons.show_chart_rounded,
      color: Color(0xFF10B981),
    ),
    (
      title: 'Loans, EMI & Amortization',
      subtitle: 'Why early prepayments save lakhs',
      body:
          'In a reducing-balance EMI loan, early monthly payments go mostly toward interest because the outstanding principal is large. Making even one extra EMI payment per year or a small monthly top-up cuts principal directly and shrinks loan tenure dramatically.',
      keyTakeaway: 'Compare total interest paid, not just the monthly EMI.',
      icon: Icons.home_work_rounded,
      color: Color(0xFFF59E0B),
    ),
    (
      title: 'Inflation & Real Returns',
      subtitle: 'Nominal return vs purchasing power',
      body:
          'If your bank FD earns 6.5% before tax and inflation is 6%, your real purchasing power barely grows. Long-term goals (10+ years) require growth assets whose expected returns beat inflation and taxes.',
      keyTakeaway: 'Real Return ≈ ((1 + Nominal) / (1 + Inflation)) − 1.',
      icon: Icons.trending_down_rounded,
      color: Color(0xFFEF4444),
    ),
    (
      title: 'GST & Income Tax Basics',
      subtitle: 'Inclusive vs Exclusive GST & Tax Regimes',
      body:
          'Always distinguish between GST-exclusive pricing (GST added on top) and GST-inclusive MRP (base price = MRP ÷ (1 + rate)). For salaried income tax in India, compare Old Regime (after 80C/80D/HRA) against New Regime slabs every financial year.',
      keyTakeaway: 'Never subtract GST % directly from an inclusive bill.',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFFEC4899),
    ),
  ];

  static const List<({String term, String definition})> _glossary = [
    (term: 'SIP (Systematic Investment Plan)', definition: 'Investing a fixed amount at regular intervals (usually monthly) into a mutual fund.'),
    (term: 'CAGR (Compound Annual Growth Rate)', definition: 'The smoothed annualized rate of return between a beginning value and an ending value.'),
    (term: 'XIRR (Extended Internal Rate of Return)', definition: 'True annualized return across multiple cashflows occurring on different dates (ideal for SIPs).'),
    (term: 'EMI (Equated Monthly Installment)', definition: 'Fixed monthly loan payment covering both interest and principal reduction.'),
    (term: 'NAV (Net Asset Value)', definition: 'Per-unit market value of a mutual fund scheme on a given day.'),
    (term: 'PPF (Public Provident Fund)', definition: '15-year government-backed Indian savings scheme with tax-exempt maturity.'),
    (term: 'SWP (Systematic Withdrawal Plan)', definition: 'Withdrawing a fixed amount periodically from an existing mutual fund corpus.'),
    (term: 'FOIR (Fixed Obligation to Income Ratio)', definition: 'Percentage of monthly income already committed to EMIs/debt obligations.'),
    (term: 'Inflation', definition: 'General rise in prices over time that reduces what a unit of currency can buy.'),
    (term: 'DCF (Discounted Cash Flow)', definition: 'Valuation method estimating intrinsic business value from future free cash flows discounted to today.'),
  ];

  static const List<({String question, List<String> options, int correctIndex, String explanation})> _quizQuestions = [
    (
      question: 'Which metric accurately measures annualized returns for a monthly SIP?',
      options: ['Simple Interest', 'XIRR', 'GST Rate', 'FOIR'],
      correctIndex: 1,
      explanation: 'XIRR handles irregular or periodic cashflows across dates accurately.',
    ),
    (
      question: 'If an item costs ₹1,180 inclusive of 18% GST, what is the pre-tax base price?',
      options: ['₹967.60', '₹1,000.00', '₹1,020.00', '₹980.00'],
      correctIndex: 1,
      explanation: 'Base price = 1180 / 1.18 = ₹1,000.00 (and 18% GST = ₹180).',
    ),
    (
      question: 'According to the Rule of 72, money earning 12% p.a. roughly doubles in:',
      options: ['4 years', '6 years', '9 years', '12 years'],
      correctIndex: 1,
      explanation: '72 / 12 = 6 years approximately.',
    ),
    (
      question: 'What happens when you make an extra principal prepayment early in a home loan?',
      options: [
        'Nothing changes',
        'Total interest increases',
        'Both total interest and tenure drop significantly',
        'Monthly EMI must double',
      ],
      correctIndex: 2,
      explanation: 'Prepaying principal early slashes future compounding interest and reduces months remaining.',
    ),
    (
      question: 'Under India\'s PPF rules, deposits should ideally be made before which day of the month?',
      options: ['5th of the month', '15th of the month', '25th of the month', 'Last day'],
      correctIndex: 0,
      explanation: 'PPF calculates monthly interest on the lowest balance between the 5th and the end of the month.',
    ),
  ];
}
