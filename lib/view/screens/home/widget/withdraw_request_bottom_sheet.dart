import 'package:efood_multivendor_driver/controller/auth_controller.dart';
import 'package:efood_multivendor_driver/util/dimensions.dart';
import 'package:efood_multivendor_driver/util/styles.dart';
import 'package:efood_multivendor_driver/view/base/custom_button.dart';
import 'package:efood_multivendor_driver/view/base/custom_snackbar.dart';
import 'package:efood_multivendor_driver/view/base/my_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';

class WithdrawRequestBottomSheet extends StatefulWidget {
  const WithdrawRequestBottomSheet({Key? key}) : super(key: key);

  @override
  State<WithdrawRequestBottomSheet> createState() => _WithdrawRequestBottomSheetState();
}

class _WithdrawRequestBottomSheetState extends State<WithdrawRequestBottomSheet> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _methodController = TextEditingController();
  final TextEditingController _infoController = TextEditingController();
  final FocusNode _amountNode = FocusNode();
  final FocusNode _methodNode = FocusNode();
  final FocusNode _infoNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusLarge)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        Text('withdraw'.tr, style: robotoMedium),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        MyTextField(
          hintText: 'method'.tr,
          controller: _methodController,
          focusNode: _methodNode,
          nextFocus: _infoNode,
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        MyTextField(
          hintText: 'info'.tr,
          controller: _infoController,
          focusNode: _infoNode,
          nextFocus: _amountNode,
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        TextField(
          controller: _amountController,
          textAlign: TextAlign.center,
          style: robotoMedium,
          focusNode: _amountNode,
          textInputAction: TextInputAction.done,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          decoration: InputDecoration(
            hintText: 'enter_amount'.tr,
            hintStyle: robotoRegular.copyWith(color: Theme.of(context).hintColor),
            prefixIcon: Text(
              Get.find<AuthController>().getCurrency(),
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        GetBuilder<AuthController>(builder: (authController) {
          return !authController.isLoading ? CustomButton(
            buttonText: 'withdraw'.tr,
            onPressed: () {
              String amount = _amountController.text.trim();
              if(amount.isEmpty) {
                showCustomSnackBar('enter_amount'.tr);
              }else {
                authController.requestWithdraw(amount, _infoController.text.trim(), _methodController.text.trim());
              }
            },
          ) : const Center(child: CircularProgressIndicator());
        }),

      ]),
    );
  }
}