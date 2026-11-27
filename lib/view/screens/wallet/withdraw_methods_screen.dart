import 'package:efood_multivendor_driver/controller/wallet_controller.dart';
import 'package:efood_multivendor_driver/data/model/response/wallet_model.dart';
import 'package:efood_multivendor_driver/util/dimensions.dart';
import 'package:efood_multivendor_driver/util/images.dart';
import 'package:efood_multivendor_driver/util/styles.dart';
import 'package:efood_multivendor_driver/view/base/confirmation_dialog.dart';
import 'package:efood_multivendor_driver/view/base/custom_app_bar.dart';
import 'package:efood_multivendor_driver/view/base/custom_button.dart';
import 'package:efood_multivendor_driver/view/base/custom_snackbar.dart';
import 'package:efood_multivendor_driver/view/base/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WithdrawMethodsScreen extends StatefulWidget {
  const WithdrawMethodsScreen({Key? key}) : super(key: key);

  @override
  State<WithdrawMethodsScreen> createState() => _WithdrawMethodsScreenState();
}

class _WithdrawMethodsScreenState extends State<WithdrawMethodsScreen> {
  @override
  void initState() {
    super.initState();
    final walletController = Get.find<WalletController>();
    walletController.getSavedWithdrawMethods(reload: true);
    walletController.getWithdrawMethods();
  }

  void _showAddMethodSheet() {
    final walletController = Get.find<WalletController>();
    if (walletController.withdrawMethods.isEmpty) {
      showCustomSnackBar('no_withdraw_method_available'.tr, isError: true);
      return;
    }
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusLarge)),
        ),
        child: SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('select_method'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          ...walletController.withdrawMethods.map((method) => ListTile(
            leading: Icon(Icons.account_balance_wallet, color: Theme.of(context).primaryColor),
            title: Text(method.methodName ?? '', style: robotoMedium),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Get.back();
              _showMethodForm(method);
            },
          )),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ])),
      ),
      isScrollControlled: true,
    );
  }

  void _showMethodForm(WithdrawMethodModel method) {
    final fields = method.methodFields ?? [];
    final controllers = <String, TextEditingController>{};
    for (var field in fields) {
      controllers[field.inputName ?? ''] = TextEditingController();
    }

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
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Text(method.methodName ?? '', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge))),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          ...fields.map((field) => Padding(
            padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
            child: CustomTextField(
              titleText: field.placeholder ?? field.inputName ?? '',
              hintText: field.placeholder ?? '',
              controller: controllers[field.inputName ?? ''],
              inputType: field.inputType == 'number' || field.inputType == 'phone' ? TextInputType.number : TextInputType.text,
            ),
          )),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          CustomButton(
            buttonText: 'save'.tr,
            onPressed: () async {
              final walletController = Get.find<WalletController>();
              Map<String, dynamic> data = {};
              bool valid = true;
              for (var field in fields) {
                final name = field.inputName ?? '';
                final value = controllers[name]?.text.trim() ?? '';
                if ((field.isRequired ?? 0) == 1 && value.isEmpty) {
                  valid = false;
                  break;
                }
                if (value.isNotEmpty) data[name] = value;
              }
              if (!valid) {
                showCustomSnackBar('fill_all_required_fields'.tr, isError: true);
                return;
              }
              final success = await walletController.storeWithdrawMethod(method.id ?? 0, data);
              if (success) {
                Get.back();
                showCustomSnackBar('successfully_added'.tr, isError: false);
              }
            },
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ])),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'withdraw_methods'.tr),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: _showAddMethodSheet,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: GetBuilder<WalletController>(builder: (walletController) {
        if (walletController.savedMethods.isEmpty && walletController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (walletController.savedMethods.isEmpty) {
          return Center(child: Text('no_data_found'.tr, style: robotoRegular));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          itemCount: walletController.savedMethods.length,
          itemBuilder: (context, index) {
            final method = walletController.savedMethods[index];
            return Container(
              margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                border: Border.all(color: (method.isDefault ?? 0) == 1 ? Theme.of(context).primaryColor : Colors.transparent, width: 1.5),
                boxShadow: [BoxShadow(color: Colors.grey[Get.isDarkMode ? 800 : 200]!, blurRadius: 5, spreadRadius: 1)],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(method.methodName ?? '', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),
                  if ((method.isDefault ?? 0) == 1)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Theme.of(context).primaryColor.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                      child: Text('default'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: Theme.of(context).primaryColor)),
                    ),
                ]),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                ...method.fields.map((field) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    Expanded(child: Text('${field['user_input'] ?? ''}:', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall))),
                    Flexible(child: Text('${field['user_data'] ?? ''}', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall), textAlign: TextAlign.end)),
                  ]),
                )),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  TextButton(
                    onPressed: () => walletController.setDefaultWithdrawMethod(method.id ?? 0, (method.isDefault ?? 0) == 1 ? 0 : 1),
                    child: Text('set_default'.tr, style: robotoMedium.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeSmall)),
                  ),
                  TextButton(
                    onPressed: () => Get.dialog(ConfirmationDialog(
                      icon: Images.warning,
                      title: 'are_you_sure'.tr,
                      description: 'this_will_delete_method'.tr,
                      onYesPressed: () => walletController.deleteWithdrawMethod(method.id ?? 0),
                    )),
                    child: Text('delete'.tr, style: robotoMedium.copyWith(color: Colors.red, fontSize: Dimensions.fontSizeSmall)),
                  ),
                ]),
              ]),
            );
          },
        );
      }),
    );
  }
}
