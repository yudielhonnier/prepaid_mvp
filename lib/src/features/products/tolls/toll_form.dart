import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart'
    hide MustMatchValidator;

part 'toll_form.gform.dart';

@ReactiveFormAnnotation()
@FormGroupAnnotation(
  validators: [MustMatchValidator('documentId', 'confirmDocumentId')],
)
class TollDocumentPaymentData {
  TollDocumentPaymentData({
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.documentId = '',
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.confirmDocumentId = '',
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.licencePlateNumber = '',
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    required this.payAll,
  });

  String documentId;
  String confirmDocumentId;
  String licencePlateNumber;
  bool payAll = false;
}

@ReactiveFormAnnotation()
@FormGroupAnnotation(
  validators: [
    MustMatchValidator('transponderNumber', 'confirmTransponderNumber'),
  ],
)
class TollAccountReloadData {
  TollAccountReloadData({
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    required this.transponderNumber,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    required this.confirmTransponderNumber,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.amountToReplenish = 0,
  });

  String transponderNumber;
  String confirmTransponderNumber;
  double amountToReplenish;
}
