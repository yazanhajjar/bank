import '../../core/utils/app_constants.dart';

class CalculateExchangeUseCase {
  double calculateNewAmount(double oldAmount) => oldAmount / AppConstants.exchangeDivisor;
  double calculateCommission(double oldAmount) => oldAmount * AppConstants.commissionRate;

  bool isValidOldAmount(double oldAmount) {
    return oldAmount > AppConstants.minOldAmount && oldAmount < AppConstants.maxOldAmount;
  }
}
