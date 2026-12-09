export 'expression_evaluator.dart';
export 'investment_engine.dart';
export 'interest_loan_engine.dart';
export 'tax_everyday_engine.dart';

class CalculationEngine {
  CalculationEngine._();
  static final CalculationEngine instance = CalculationEngine._();

  final expression = const ExpressionEvaluator();
  final investment = const InvestmentEngine();
  final interestLoan = const InterestLoanEngine();
  final taxEveryday = const TaxEverydayEngine();
}
