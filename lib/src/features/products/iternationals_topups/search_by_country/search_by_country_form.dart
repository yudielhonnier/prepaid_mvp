import 'package:reactive_forms_annotations/reactive_forms_annotations.dart'
    hide MustMatchValidator;
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

part 'search_by_country_form.gform.dart';

@ReactiveFormAnnotation()
class SearchByCountryData {
  SearchByCountryData({
    @FormControlAnnotation() this.phoneNumber,
  });

  PhoneNumber? phoneNumber;
}
