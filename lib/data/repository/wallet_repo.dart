import 'package:efood_multivendor_driver/data/api/api_client.dart';
import 'package:efood_multivendor_driver/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WalletRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  WalletRepo({required this.apiClient, required this.sharedPreferences});

  String get _token => sharedPreferences.getString(AppConstants.token) ?? "";

  Future<Response> getEarningReport({String filter = 'all_time', String? from, String? to, String type = 'order', int limit = 25, int offset = 1, String? search}) async {
    String uri = '${AppConstants.earningReportUri}$_token&filter=$filter&type=$type&limit=$limit&offset=$offset';
    if (from != null && to != null) uri += '&from=$from&to=$to';
    if (search != null && search.isNotEmpty) uri += '&search=$search';
    return await apiClient.getData(uri);
  }

  Future<Response> getWalletPaymentList({int limit = 25, int offset = 1, String? search}) async {
    String uri = '${AppConstants.walletPaymentListUri}$_token&limit=$limit&offset=$offset';
    if (search != null && search.isNotEmpty) uri += '&search=$search';
    return await apiClient.getData(uri);
  }

  Future<Response> getWalletProvidedEarningList({int limit = 25, int offset = 1, String? search}) async {
    String uri = '${AppConstants.walletProvidedEarningListUri}$_token&limit=$limit&offset=$offset';
    if (search != null && search.isNotEmpty) uri += '&search=$search';
    return await apiClient.getData(uri);
  }

  Future<Response> getWithdrawMethodList() async {
    return await apiClient.getData('${AppConstants.withdrawMethodListUri}$_token');
  }

  Future<Response> getSavedWithdrawMethods({int limit = 25, int offset = 1, String? search}) async {
    String uri = '${AppConstants.withdrawMethodCrudUri}/list?token=$_token&limit=$limit&offset=$offset';
    if (search != null && search.isNotEmpty) uri += '&search=$search';
    return await apiClient.getData(uri);
  }

  Future<Response> storeWithdrawMethod(int withdrawMethodId, Map<String, dynamic> fields) async {
    Map<String, dynamic> body = {'withdraw_method_id': withdrawMethodId};
    body.addAll(fields);
    return await apiClient.postData('${AppConstants.withdrawMethodCrudUri}/store?token=$_token', body);
  }

  Future<Response> setDefaultWithdrawMethod(int id, int isDefault) async {
    return await apiClient.postData('${AppConstants.withdrawMethodCrudUri}/make-default?token=$_token', {'id': id, 'is_default': isDefault});
  }

  Future<Response> deleteWithdrawMethod(int id) async {
    return await apiClient.deleteData('${AppConstants.withdrawMethodCrudUri}/delete?token=$_token&id=$id');
  }

  Future<Response> getDisbursementReport({int limit = 25, int offset = 1}) async {
    return await apiClient.getData('${AppConstants.disbursementReportUri}$_token&limit=$limit&offset=$offset');
  }

  Future<Response> makeWalletAdjustment() async {
    return await apiClient.postData('${AppConstants.makeWalletAdjustmentUri}$_token', {});
  }

  Future<Response> makeCollectedCashPayment(String paymentGateway, double amount) async {
    return await apiClient.postData('${AppConstants.makeCollectedCashPaymentUri}$_token', {
      'payment_gateway': paymentGateway,
      'amount': amount,
      'callback': '',
    });
  }

  Future<Response> getDmTopic() async {
    return await apiClient.getData('${AppConstants.dmTopicUri}$_token');
  }
}
