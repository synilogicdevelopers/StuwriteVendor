import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:stuwrite_vendor/common/basewidgets/custom_snackbar_widget.dart';
import 'package:stuwrite_vendor/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:stuwrite_vendor/features/ai/controllers/ai_controller.dart';
import 'package:stuwrite_vendor/features/splash/controllers/splash_controller.dart';
import 'package:stuwrite_vendor/localization/language_constrants.dart';
import 'package:stuwrite_vendor/features/addProduct/controllers/add_product_controller.dart';
import 'package:stuwrite_vendor/utill/dimensions.dart';
import 'package:stuwrite_vendor/utill/styles.dart';
class TitleAndDescriptionWidget extends StatefulWidget {
  final AddProductController resProvider;
  final int index;
  final String langCode;
  const TitleAndDescriptionWidget({super.key, required this.resProvider, required  this.index, required  this.langCode});

  @override
  State<TitleAndDescriptionWidget> createState() => _TitleAndDescriptionWidgetState();
}

class _TitleAndDescriptionWidgetState extends State<TitleAndDescriptionWidget> {
  // One controller that lives as long as this widget, so the cursor / selection survives rebuilds
  // (the formatting toolbar needs to know what text is selected).
  final TextEditingController _descController = TextEditingController();
  bool _showPreview = false;

  @override
  void initState() {
    super.initState();
    _applyProviderText();
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  void _applyProviderText() {
    final String current = widget.resProvider.descriptionControllerList[widget.index].text;
    if (_descController.text != current) {
      _descController.value = TextEditingValue(text: current, selection: TextSelection.collapsed(offset: current.length));
    }
  }

  /// The description is saved as HTML (the website and the customer app render it as HTML).
  /// Keep the editor in step when the text is changed from outside (AI generate, editing an existing product).
  /// Done after the frame, because changing the controller during build is not allowed.
  void _syncFromProvider() {
    if (_descController.text != widget.resProvider.descriptionControllerList[widget.index].text) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(_applyProviderText);
      });
    }
  }

  void _commit(String newText, int cursor) {
    _descController.value = TextEditingValue(text: newText, selection: TextSelection.collapsed(offset: cursor));
    widget.resProvider.setDescription(widget.index, newText);
    setState(() {});
  }

  /// Wrap the selected text in an HTML tag pair, e.g. <b>…</b>. With nothing selected the tags are
  /// inserted around the cursor.
  void _wrapSelection(String open, String close) {
    final String text = _descController.text;
    final TextSelection sel = _descController.selection;
    final int start = sel.isValid ? sel.start : text.length;
    final int end = sel.isValid ? sel.end : text.length;
    final String inner = text.substring(start, end);
    _commit(text.replaceRange(start, end, '$open$inner$close'), start + open.length + inner.length);
  }

  /// Turn the selected lines (or an empty list item) into <ul>/<ol> with one <li> per line.
  void _makeList(String listTag) {
    final String text = _descController.text;
    final TextSelection sel = _descController.selection;
    final int start = sel.isValid ? sel.start : text.length;
    final int end = sel.isValid ? sel.end : text.length;
    final List<String> lines = text.substring(start, end).split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final String items = lines.isEmpty ? '<li></li>' : lines.map((e) => '<li>$e</li>').join();
    final String block = '<$listTag>$items</$listTag>';
    _commit(text.replaceRange(start, end, block), start + block.length);
  }

  Widget _toolButton(IconData icon, String tooltip, VoidCallback onTap) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(padding: const EdgeInsets.all(6), child: Icon(icon, size: 22, color: Theme.of(context).primaryColor)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    _syncFromProvider();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal : Dimensions.iconSizeSmall),
      // color: Colors.red,
      // Scrolls inside the fixed-height tab so the preview can never overflow.
      child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 2),
          //   child: Text('${getTranslated('inset_lang_wise_title_des', context)}',
          //     style: robotoRegular.copyWith(color: Theme.of(context).hintColor,
          //       fontSize: Dimensions.fontSizeSmall),),
          // ),
          // const SizedBox(height: Dimensions.paddingSizeSmall,),

        if(Provider.of<SplashController>(context,listen: false).configModel?.isAiFeatureActive == 1)
        Consumer<AiController>(
          builder: (context, aiController, child){
              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () {
                      if(widget.resProvider.titleControllerList[widget.index].text.isEmpty) {
                        showCustomSnackBarWidget('${getTranslated('product_name_required', context)}', context);
                      }else{
                        aiController.generateTitle(
                          title: widget.resProvider.titleControllerList[widget.index].text.trim(),
                          langCode: widget.langCode,
                        ).then((value) {
                          if(aiController.titleModel != null) {
                            widget.resProvider.titleControllerList[widget.index].text = aiController.titleModel?.data ?? '';
                            setState(() {});
                          }
                        });
                      }
                    },
                    child: !aiController.titleLoading ? Icon(Icons.auto_awesome, color: Colors.blue) : Shimmer.fromColors(
                      baseColor: Theme.of(context).primaryColor,
                      highlightColor: Colors.grey[100]!,
                      child: Row(children: [
                        Icon(Icons.auto_awesome, color: Colors.blue),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                        Text(getTranslated('generating', context) ?? '', style: robotoBold.copyWith(color: Colors.blue)),
                      ]),
                    ),
                  ),
                ],
              );
            }
          ),


          const SizedBox(height: Dimensions.paddingSizeSmall),

          CustomTextFieldWidget(
            formProduct: true,
            textInputAction: TextInputAction.next,
            controller: TextEditingController(text: widget.resProvider.titleControllerList[widget.index].text),
            textInputType: TextInputType.name,
            required: true,
            hintText: getTranslated('product_name', context),
            border: true,
            borderColor: Theme.of(context).primaryColor.withValues(alpha: .25),
            onChanged: (String text) {
              widget.resProvider.setTitle(widget.index, text);
            },
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),


          // Row(
          //   children: [
          //     Text(getTranslated('product_description',context)!,
          //       style: robotoRegular.copyWith(color:  ColorResources.titleColor(context),
          //           fontSize: Dimensions.fontSizeDefault),),
          //
          //     Text('*',style: robotoBold.copyWith(color: ColorResources.mainCardFourColor(context),
          //         fontSize: Dimensions.fontSizeDefault),),
          //   ],
          // ),

          if(Provider.of<SplashController>(context,listen: false).configModel?.isAiFeatureActive == 1)
          Consumer<AiController>(
            builder: (context, aiController, child){
              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () {
                      if(widget.resProvider.titleControllerList[widget.index].text.isEmpty) {
                        showCustomSnackBarWidget('${getTranslated('product_name_required', context)}', context);
                      }else{
                        aiController.generateDescription (
                          title: widget.resProvider.titleControllerList[widget.index].text.trim(),
                          langCode: widget.langCode,
                        ).then((value) {
                          if(aiController.description?.data != null && aiController.description!.data!.isNotEmpty) {
                            widget.resProvider.descriptionControllerList[widget.index].text = aiController.description?.data ?? '';
                            setState(() {});
                          }
                        });
                      }
                    },
                    child: !aiController.descLoading ? Icon(Icons.auto_awesome, color: Colors.blue) : Shimmer.fromColors(
                      baseColor: Theme.of(context).primaryColor,
                      highlightColor: Colors.grey[100]!,
                      child: Row(children: [
                        Icon(Icons.auto_awesome, color: Colors.blue),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                        Text(getTranslated('generating', context) ?? '', style: robotoBold.copyWith(color: Colors.blue)),
                      ]),
                    ),
                  ),
                ],
              );
            }
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          // Formatting toolbar: select text, then tap a button. Hindi, emoji and special characters can be typed as usual.
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 2, children: [
            _toolButton(Icons.format_bold, getTranslated('bold', context) ?? 'Bold', () => _wrapSelection('<b>', '</b>')),
            _toolButton(Icons.format_italic, getTranslated('italic', context) ?? 'Italic', () => _wrapSelection('<i>', '</i>')),
            _toolButton(Icons.format_underlined, getTranslated('underline', context) ?? 'Underline', () => _wrapSelection('<u>', '</u>')),
            _toolButton(Icons.title, getTranslated('heading', context) ?? 'Heading', () => _wrapSelection('<h3>', '</h3>')),
            _toolButton(Icons.format_list_bulleted, getTranslated('bullet_list', context) ?? 'Bullet list', () => _makeList('ul')),
            _toolButton(Icons.format_list_numbered, getTranslated('numbered_list', context) ?? 'Numbered list', () => _makeList('ol')),
            _toolButton(Icons.keyboard_return, getTranslated('line_break', context) ?? 'Line break', () => _wrapSelection('<br>', '')),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            InkWell(
              onTap: () => setState(() => _showPreview = !_showPreview),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Text(
                  _showPreview ? (getTranslated('hide_preview', context) ?? 'Hide preview') : (getTranslated('preview', context) ?? 'Preview'),
                  style: robotoMedium.copyWith(color: Theme.of(context).primaryColor, decoration: TextDecoration.underline),
                ),
              ),
            ),
          ]),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),

          CustomTextFieldWidget(
            formProduct: true,
            required: true,
            isDescription: true,
            controller: _descController,
            onChanged: (String text) => widget.resProvider.setDescription(widget.index, text),
            textInputType: TextInputType.multiline,
            maxLine: 6,
            border: true,
            borderColor: Theme.of(context).primaryColor.withValues(alpha: .25),
            hintText: getTranslated('product_description', context),
          ),

          // Live preview of how the description will look to customers.
          if (_showPreview)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: .25)),
              ),
              child: Html(data: _descController.text.trim().isEmpty ? '<p>&nbsp;</p>' : _descController.text),
            ),
          const SizedBox(height: Dimensions.paddingSizeSmall,),

        ],
      )),
    );
  }
}
