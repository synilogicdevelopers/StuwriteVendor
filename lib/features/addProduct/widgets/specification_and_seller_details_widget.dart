import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stuwrite_vendor/features/addProduct/controllers/add_product_controller.dart';
import 'package:stuwrite_vendor/localization/language_constrants.dart';
import 'package:stuwrite_vendor/utill/dimensions.dart';
import 'package:stuwrite_vendor/utill/styles.dart';

/// Product specification (name / value rows) plus optional seller, manufacturer
/// and publisher details. Shown on the product page as separate tabs.
class SpecificationAndSellerDetailsWidget extends StatelessWidget {
  const SpecificationAndSellerDetailsWidget({super.key});

  InputDecoration _decoration(BuildContext context, String? hint) => InputDecoration(
    hintText: hint,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Theme.of(context).primaryColor.withValues(alpha: .25))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Theme.of(context).primaryColor.withValues(alpha: .25))),
  );

  @override
  Widget build(BuildContext context) {
    return Consumer<AddProductController>(builder: (context, c, _) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(getTranslated('specification_title', context)!, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
          const SizedBox(height: 4),
          Text(getTranslated('spec_help', context)!,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
          const SizedBox(height: 10),
          for (int i = 0; i < c.specRows.length; i++)
            Padding(
              key: ObjectKey(c.specRows[i]),
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(child: TextField(controller: c.specRows[i][0], maxLength: 80, buildCounter: _noCounter,
                    decoration: _decoration(context, getTranslated('spec_name_hint', context)))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: c.specRows[i][1], maxLength: 500, buildCounter: _noCounter,
                    decoration: _decoration(context, getTranslated('spec_value_hint', context)))),
                IconButton(
                  icon: Icon(Icons.close, color: Theme.of(context).colorScheme.error, size: 20),
                  onPressed: () => c.removeSpecRow(i),
                ),
              ]),
            ),
          if (c.specRows.length < 30)
            TextButton.icon(
              onPressed: c.addSpecRow,
              icon: const Icon(Icons.add, size: 18),
              label: Text(getTranslated('add_row', context)!),
            ),
          const SizedBox(height: 14),
          Text(getTranslated('seller_details_title', context)!, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
          const SizedBox(height: 10),
          TextField(controller: c.manufacturerNameController, maxLength: 191, buildCounter: _noCounter,
              decoration: _decoration(context, getTranslated('manufacturer_name', context))),
          const SizedBox(height: 8),
          TextField(controller: c.publisherNameController, maxLength: 191, buildCounter: _noCounter,
              decoration: _decoration(context, getTranslated('publisher_name', context))),
          const SizedBox(height: 8),
          TextField(controller: c.sellerExtraDetailsController, maxLength: 1000, maxLines: 3, buildCounter: _noCounter,
              decoration: _decoration(context, getTranslated('other_seller_details', context))),
        ]),
      );
    });
  }

  static Widget? _noCounter(BuildContext context, {required int currentLength, required bool isFocused, required int? maxLength}) => null;
}
