import 'expression_evaluator.dart';
import 'interest_loan_engine.dart';
import 'investment_engine.dart';
import 'tax_everyday_engine.dart';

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
