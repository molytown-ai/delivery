import 'package:efood_multivendor_driver/controller/wallet_controller.dart';
import 'package:efood_multivendor_driver/helper/price_converter.dart';
import 'package:efood_multivendor_driver/util/dimensions.dart';
import 'package:efood_multivendor_driver/util/styles.dart';
import 'package:efood_multivendor_driver/view/base/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EarningReportScreen extends StatefulWidget {
  const EarningReportScreen({Key? key}) : super(key: key);

  @override
  State<EarningReportScreen> createState() => _EarningReportScreenState();
}

class _EarningReportScreenState extends State<EarningReportScreen> {
  double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse('$v');
  }

  final List<Map<String, String>> _filters = [
    {'key': 'all_time', 'label': 'all_time'},
    {'key': 'this_week', 'label': 'this_week'},
    {'key': 'this_month', 'label': 'this_month'},
    {'key': 'this_year', 'label': 'this_year'},
  ];

  @override
  void initState() {
    super.initState();
    Get.find<WalletController>().getEarningReport();
  }

  Widget _summaryCard(String title, dynamic value) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        boxShadow: [BoxShadow(color: Colors.grey[Get.isDarkMode ? 800 : 200]!, blurRadius: 5, spreadRadius: 1)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(PriceConverter.convertPrice(_toDouble(value)), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'earning_report'.tr),
      body: GetBuilder<WalletController>(builder: (walletController) {
        final report = walletController.earningReport;
        final breakdown = report?['breakdown'] is Map ? report!['breakdown'] : null;
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: _filters.map((f) {
                final selected = walletController.earningFilter == f['key'];
                return Padding(
                  padding: const EdgeInsets.only(right: Dimensions.paddingSizeExtraSmall),
                  child: ChoiceChip(
                    label: Text(f['label']!.tr),
                    selected: selected,
                    selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                    labelStyle: robotoMedium.copyWith(color: selected ? Theme.of(context).primaryColor : null),
                    onSelected: (_) => walletController.getEarningReport(filter: f['key']),
                  ),
                );
              }).toList()),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            if (walletController.isLoading && report == null)
              const Center(child: Padding(padding: EdgeInsets.all(50), child: CircularProgressIndicator()))
            else ...[
              _summaryCard('total_earnings', report?['total_earnings']),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Row(children: [
                Expanded(child: _summaryCard('delivery_charge'.tr, breakdown?['delivery_charge'])),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(child: _summaryCard('tips'.tr, breakdown?['dm_tips'])),
              ]),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Row(children: [
                Expanded(child: _summaryCard('incentives'.tr, breakdown?['incentives'])),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(child: _summaryCard('net_profit'.tr, report?['net_profit'])),
              ]),
              const SizedBox(height: Dimensions.paddingSizeDefault),

              Text('transactions'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              walletController.earningTransactions.isEmpty
                  ? Text('no_data_found'.tr, style: robotoRegular)
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: walletController.earningTransactions.length,
                      itemBuilder: (context, index) {
                        final item = walletController.earningTransactions[index];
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
                              Text('${item['order_id'] ?? ''}', style: robotoMedium),
                              Text(PriceConverter.convertPrice(_toDouble(item['net_profit'])), style: robotoBold.copyWith(color: Theme.of(context).primaryColor)),
                            ]),
                            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                            Text('${item['date'] ?? ''}', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                            Text('${'delivery_charge'.tr}: ${PriceConverter.convertPrice(_toDouble(item['delivery_charge']))}  •  ${'tips'.tr}: ${PriceConverter.convertPrice(_toDouble(item['tips']))}  •  ${'incentive'.tr}: ${PriceConverter.convertPrice(_toDouble(item['incentive']))}',
                                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                          ]),
                        );
                      },
                    ),
            ],
          ]),
        );
      }),
    );
  }
}
