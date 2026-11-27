import 'package:efood_multivendor_driver/controller/splash_controller.dart';
import 'package:efood_multivendor_driver/controller/wallet_controller.dart';
import 'package:efood_multivendor_driver/data/model/response/wallet_model.dart';
import 'package:efood_multivendor_driver/helper/price_converter.dart';
import 'package:efood_multivendor_driver/util/dimensions.dart';
import 'package:efood_multivendor_driver/util/styles.dart';
import 'package:efood_multivendor_driver/util/images.dart';
import 'package:efood_multivendor_driver/view/base/confirmation_dialog.dart';
import 'package:efood_multivendor_driver/view/base/custom_app_bar.dart';
import 'package:efood_multivendor_driver/view/base/custom_button.dart';
import 'package:efood_multivendor_driver/view/base/custom_snackbar.dart';
import 'package:efood_multivendor_driver/view/base/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final walletController = Get.find<WalletController>();
    walletController.getWalletPaymentList(reload: true);
    walletController.getWalletProvidedEarningList(reload: true);
    walletController.getDisbursementReport(reload: true);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _transactionTile(WalletTransactionModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        boxShadow: [BoxShadow(color: Colors.grey[Get.isDarkMode ? 800 : 200]!, blurRadius: 5, spreadRadius: 1)],
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.ref ?? '', style: robotoMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text(item.paymentTime ?? item.createdAt ?? '', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(PriceConverter.convertPrice(item.amount ?? 0), style: robotoBold.copyWith(color: Theme.of(context).primaryColor)),
          Text(item.status ?? '', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
        ]),
      ]),
    );
  }

  void _confirmWalletAdjustment() {
    Get.dialog(ConfirmationDialog(
      icon: Images.warning,
      title: 'adjust_wallet'.tr,
      description: 'wallet_adjustment_description'.tr,
      onYesPressed: () async {
        final response = await Get.find<WalletController>().makeWalletAdjustment();
        if (response.statusCode == 200) {
          showCustomSnackBar(response.body['message']?.toString() ?? 'success', isError: false);
        } else {
          showCustomSnackBar(response.statusText ?? 'error', isError: true);
        }
      },
    ));
  }

  void _showPayCashSheet() {
    final gateways = Get.find<SplashController>().configModel?.activePaymentMethodList ?? [];
    if (gateways.isEmpty) {
      showCustomSnackBar('no_payment_method_available'.tr, isError: true);
      return;
    }
    String? selectedGateway = gateways.first['gateway']?.toString();
    final amountController = TextEditingController();
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: Dimensions.paddingSizeDefault,
          right: Dimensions.paddingSizeDefault,
          top: Dimensions.paddingSizeDefault,
          bottom: MediaQuery.of(context).viewInsets.bottom + Dimensions.paddingSizeDefault,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusLarge)),
        ),
        child: StatefulBuilder(builder: (context, setSheetState) {
          return SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Text('pay_collected_cash'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge))),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            CustomTextField(
              titleText: 'amount'.tr,
              hintText: 'enter_amount'.tr,
              controller: amountController,
              inputType: TextInputType.number,
              isAmount: true,
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            DropdownButtonFormField<String>(
              initialValue: selectedGateway,
              decoration: InputDecoration(labelText: 'payment_method'.tr),
              items: gateways.map((g) {
                final name = (g['gateway_title'] ?? g['gateway'])?.toString() ?? '';
                return DropdownMenuItem(value: g['gateway']?.toString(), child: Text(name));
              }).toList(),
              onChanged: (value) => setSheetState(() => selectedGateway = value),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            CustomButton(
              buttonText: 'pay_now'.tr,
              onPressed: () async {
                final amount = double.tryParse(amountController.text.trim()) ?? 0;
                if (amount <= 0 || selectedGateway == null) {
                  showCustomSnackBar('enter_valid_amount'.tr, isError: true);
                  return;
                }
                final response = await Get.find<WalletController>().makeCollectedCashPayment(selectedGateway!, amount);
                if (response.statusCode == 200 && response.body['redirect_link'] != null) {
                  Get.back();
                  await launchUrlString(response.body['redirect_link'].toString(), mode: LaunchMode.externalApplication);
                } else {
                  showCustomSnackBar(response.statusText ?? 'error', isError: true);
                }
              },
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
          ]));
        }),
      ),
      isScrollControlled: true,
    );
  }

  Widget _emptyView(String message) {
    return Center(child: Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      child: Text(message.tr, style: robotoRegular),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'wallet'.tr),
      body: Column(children: [
        TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).primaryColor,
          unselectedLabelColor: Theme.of(context).hintColor,
          indicatorColor: Theme.of(context).primaryColor,
          tabs: [
            Tab(text: 'wallet_payments'.tr),
            Tab(text: 'provided_earnings'.tr),
            Tab(text: 'disbursements'.tr),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(
              icon: const Icon(Icons.payments_outlined, size: 18),
              label: Text('pay_collected_cash'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
              style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).primaryColor, side: BorderSide(color: Theme.of(context).primaryColor)),
              onPressed: _showPayCashSheet,
            )),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(child: OutlinedButton.icon(
              icon: const Icon(Icons.balance_outlined, size: 18),
              label: Text('adjust_wallet'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
              style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).primaryColor, side: BorderSide(color: Theme.of(context).primaryColor)),
              onPressed: _confirmWalletAdjustment,
            )),
          ]),
        ),
        Expanded(child: TabBarView(
          controller: _tabController,
          children: [
            GetBuilder<WalletController>(builder: (c) {
              if (c.walletTransactions.isEmpty && c.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              return c.walletTransactions.isEmpty
                  ? _emptyView('no_data_found')
                  : ListView.builder(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      itemCount: c.walletTransactions.length + (c.walletTransactions.length < c.walletTotalSize ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == c.walletTransactions.length) {
                          return TextButton(
                            onPressed: () => c.getWalletPaymentList(limit: 25, offset: c.walletTransactions.length ~/ 25 + 1),
                            child: Text('load_more'.tr),
                          );
                        }
                        return _transactionTile(c.walletTransactions[index]);
                      },
                    );
            }),
            GetBuilder<WalletController>(builder: (c) {
              if (c.providedEarnings.isEmpty && c.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              return c.providedEarnings.isEmpty
                  ? _emptyView('no_data_found')
                  : ListView.builder(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      itemCount: c.providedEarnings.length,
                      itemBuilder: (context, index) => _transactionTile(c.providedEarnings[index]),
                    );
            }),
            GetBuilder<WalletController>(builder: (c) {
              if (c.disbursements.isEmpty && c.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                  child: Column(children: [
                    _summaryRow('pending'.tr, c.pendingDisbursement),
                    _summaryRow('completed'.tr, c.completedDisbursement),
                    _summaryRow('canceled'.tr, c.canceledDisbursement),
                  ]),
                ),
                Expanded(child: c.disbursements.isEmpty
                    ? _emptyView('no_data_found')
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                        itemCount: c.disbursements.length,
                        itemBuilder: (context, index) {
                          final item = c.disbursements[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                              boxShadow: [BoxShadow(color: Colors.grey[Get.isDarkMode ? 800 : 200]!, blurRadius: 5, spreadRadius: 1)],
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Text(item.methodName ?? '', style: robotoMedium),
                                Text(PriceConverter.convertPrice(item.disbursementAmount ?? 0), style: robotoBold.copyWith(color: Theme.of(context).primaryColor)),
                              ]),
                              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Text(item.createdAt ?? '', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: (item.status == 'completed' ? Colors.green : item.status == 'pending' ? Colors.orange : Colors.red).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(item.status ?? '', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall)),
                                ),
                              ]),
                            ]),
                          );
                        },
                      )),
              ]);
            }),
          ],
        )),
      ]),
    );
  }

  Widget _summaryRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: robotoRegular),
        Text(PriceConverter.convertPrice(value), style: robotoMedium),
      ]),
    );
  }
}
