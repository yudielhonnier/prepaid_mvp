import 'package:blackstone_pos_api/blackstone_pos_api.dart';

class Grouper {
  Grouper({
    required this.grouperId,
    required this.name,
    required this.carrierId,
    required this.countryName,
    required this.countryCode2,
    required this.countryCode3,
    required this.inquiryId,
    required this.status,
  });

  final int grouperId;
  final String name;
  final int carrierId;
  final String countryName;
  final String countryCode2;
  final String countryCode3;
  final String? inquiryId;
  final int status;
}

extension ProductGrouperExtensions on Grouper {
  // To ProductModel
  GrouperModel get asModel => GrouperModel(
        grouperId: grouperId,
        name: name,
        carrierId: carrierId,
        countryName: countryName,
        countryCode2: countryCode2,
        countryCode3: countryCode3,
        inquiryId: inquiryId,
        status: switch (status) {
          1 => GrouperStatus.Active,
          _ => GrouperStatus.Inactive
        },
      );

  // from ProductModel
  static Grouper fromModel(GrouperModel model) => Grouper(
        grouperId: model.grouperId,
        name: model.name,
        carrierId: model.carrierId,
        countryName: model.countryName,
        countryCode2: model.countryCode2,
        countryCode3: model.countryCode3,
        inquiryId: model.inquiryId,
        status: switch (model.status) {
          GrouperStatus.Active => 1,
          GrouperStatus.Inactive => 0,
        },
      );
}
