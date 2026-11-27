import 'package:efood_multivendor_driver/data/api/api_checker.dart';
import 'package:efood_multivendor_driver/data/model/response/wallet_model.dart';
import 'package:efood_multivendor_driver/data/repository/wallet_repo.dart';
import 'package:get/get.dart';

class WalletController extends GetxController implements GetxService {
  final WalletRepo walletRepo;
  WalletController({required this.walletRepo});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Earning report
  Map<String, dynamic>? _earningReport;
  List<dynamic> _earningTransactions = [];
  int _earningTotalSize = 0;
  String _earningFilter = 'all_time';
  Map<String, dynamic>? get earningReport => _earningReport;
  List<dynamic> get earningTransactions => _earningTransactions;
  int get earningTotalSize => _earningTotalSize;
  String get earningFilter => _earningFilter;

  // Wallet transactions
  List<WalletTransactionModel> _walletTransactions = [];
  List<WalletTransactionModel> _providedEarnings = [];
  int _walletTotalSize = 0;
  int _providedTotalSize = 0;
  List<WalletTransactionModel> get walletTransactions => _walletTransactions;
  List<WalletTransactionModel> get providedEarnings => _providedEarnings;
  int get walletTotalSize => _walletTotalSize;
  int get providedTotalSize => _providedTotalSize;

  // Withdraw methods
  List<WithdrawMethodModel> _withdrawMethods = [];
  List<SavedWithdrawMethodModel> _savedMethods = [];
  int _savedMethodsTotalSize = 0;
  List<WithdrawMethodModel> get withdrawMethods => _withdrawMethods;
  List<SavedWithdrawMethodModel> get savedMethods => _savedMethods;
  int get savedMethodsTotalSize => _savedMethodsTotalSize;

  // Disbursement report
  List<DisbursementModel> _disbursements = [];
  int _disbursementTotalSize = 0;
  double _pendingDisbursement = 0;
  double _completedDisbursement = 0;
  double _canceledDisbursement = 0;
  List<DisbursementModel> get disbursements => _disbursements;
  int get disbursementTotalSize => _disbursementTotalSize;
  double get pendingDisbursement => _pendingDisbursement;
  double get completedDisbursement => _completedDisbursement;
  double get canceledDisbursement => _canceledDisbursement;

  Future<void> getEarningReport({String? filter, String type = 'order', int limit = 25, int offset = 1}) async {
    _earningFilter = filter ?? _earningFilter;
    _isLoading = true;
    update();
    Response response = await walletRepo.getEarningReport(filter: _earningFilter, type: type, limit: limit, offset: offset);
    _isLoading = false;
    if (response.statusCode == 200) {
      _earningReport = response.body['summary'] is Map ? Map<String, dynamic>.from(response.body['summary']) : null;
      _earningTransactions = response.body['transactions'] is Map && response.body['transactions']['data'] is List
          ? response.body['transactions']['data'] : [];
      _earningTotalSize = response.body['transactions'] is Map ? (response.body['transactions']['total_size'] ?? 0) : 0;
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> getWalletPaymentList({int limit = 25, int offset = 1, String? search, bool reload = false}) async {
    if (reload) _walletTransactions = [];
    _isLoading = true;
    update();
    Response response = await walletRepo.getWalletPaymentList(limit: limit, offset: offset, search: search);
    _isLoading = false;
    if (response.statusCode == 200) {
      _walletTotalSize = response.body['total_size'] ?? 0;
      final list = response.body['transactions'] is List ? response.body['transactions'] : [];
      for (var item in list) {
        _walletTransactions.add(WalletTransactionModel.fromJson(item));
      }
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> getWalletProvidedEarningList({int limit = 25, int offset = 1, String? search, bool reload = false}) async {
    if (reload) _providedEarnings = [];
    _isLoading = true;
    update();
    Response response = await walletRepo.getWalletProvidedEarningList(limit: limit, offset: offset, search: search);
    _isLoading = false;
    if (response.statusCode == 200) {
      _providedTotalSize = response.body['total_size'] ?? 0;
      final list = response.body['transactions'] is List ? response.body['transactions'] : [];
      for (var item in list) {
        _providedEarnings.add(WalletTransactionModel.fromJson(item));
      }
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> getWithdrawMethods() async {
    _isLoading = true;
    update();
    Response response = await walletRepo.getWithdrawMethodList();
    _isLoading = false;
    if (response.statusCode == 200) {
      _withdrawMethods = [];
      if (response.body is List) {
        for (var item in response.body) {
          _withdrawMethods.add(WithdrawMethodModel.fromJson(item));
        }
      }
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> getSavedWithdrawMethods({int limit = 25, int offset = 1, String? search, bool reload = false}) async {
    if (reload) _savedMethods = [];
    _isLoading = true;
    update();
    Response response = await walletRepo.getSavedWithdrawMethods(limit: limit, offset: offset, search: search);
    _isLoading = false;
    if (response.statusCode == 200) {
      _savedMethodsTotalSize = response.body['total_size'] ?? 0;
      final list = response.body['methods'] is List ? response.body['methods'] : [];
      for (var item in list) {
        _savedMethods.add(SavedWithdrawMethodModel.fromJson(item));
      }
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<bool> storeWithdrawMethod(int withdrawMethodId, Map<String, dynamic> fields) async {
    _isLoading = true;
    update();
    Response response = await walletRepo.storeWithdrawMethod(withdrawMethodId, fields);
    _isLoading = false;
    if (response.statusCode == 200) {
      await getSavedWithdrawMethods(reload: true);
      return true;
    }
    ApiChecker.checkApi(response);
    update();
    return false;
  }

  Future<bool> setDefaultWithdrawMethod(int id, int isDefault) async {
    Response response = await walletRepo.setDefaultWithdrawMethod(id, isDefault);
    if (response.statusCode == 200) {
      await getSavedWithdrawMethods(reload: true);
      return true;
    }
    ApiChecker.checkApi(response);
    update();
    return false;
  }

  Future<bool> deleteWithdrawMethod(int id) async {
    Response response = await walletRepo.deleteWithdrawMethod(id);
    if (response.statusCode == 200) {
      await getSavedWithdrawMethods(reload: true);
      return true;
    }
    ApiChecker.checkApi(response);
    update();
    return false;
  }

  Future<void> getDisbursementReport({int limit = 25, int offset = 1, bool reload = false}) async {
    if (reload) _disbursements = [];
    _isLoading = true;
    update();
    Response response = await walletRepo.getDisbursementReport(limit: limit, offset: offset);
    _isLoading = false;
    if (response.statusCode == 200) {
      _disbursementTotalSize = response.body['total_size'] ?? 0;
      _pendingDisbursement = double.tryParse('${response.body['pending']}') ?? 0;
      _completedDisbursement = double.tryParse('${response.body['completed']}') ?? 0;
      _canceledDisbursement = double.tryParse('${response.body['canceled']}') ?? 0;
      final list = response.body['disbursements'] is List ? response.body['disbursements'] : [];
      for (var item in list) {
        _disbursements.add(DisbursementModel.fromJson(item));
      }
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<Response> makeWalletAdjustment() async {
    return await walletRepo.makeWalletAdjustment();
  }

  Future<Response> makeCollectedCashPayment(String paymentGateway, double amount) async {
    return await walletRepo.makeCollectedCashPayment(paymentGateway, amount);
  }

  Future<List<String>> getDmTopics() async {
    Response response = await walletRepo.getDmTopic();
    if (response.statusCode == 200 && response.body is Map && response.body['topic'] is List) {
      return (response.body['topic'] as List).map((e) => e.toString()).toList();
    }
    return [];
  }
}
