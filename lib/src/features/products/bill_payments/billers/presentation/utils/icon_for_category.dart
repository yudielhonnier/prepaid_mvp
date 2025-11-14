// Add the values to the map

import 'package:flutter/material.dart';

IconData? iconForCategory(String tag) {
  final category = tag.toUpperCase();
  if (_categoryToIcon.containsKey(category)) {
    return _categoryToIcon[category];
  }

  return Icons.category;
}

final _categoryToIcon = {
  'AUTO FINANCING': Icons.currency_exchange,
  'CREDIT CARDS': Icons.credit_card,
  'CABLE TV': Icons.tv,
  'CELLULAR': Icons.phone_in_talk,
  'GASOLINE CARDS': Icons.local_gas_station,
  'INSURANCE': Icons.local_hospital,
  'MORTGAGE': Icons.home,
  'TELEPHONE': Icons.phone,
  'WATER': Icons.water,
  'GAS': Icons.local_gas_station,
  'ELEC': Icons.electrical_services,
  'RETAIL CREDIT': Icons.point_of_sale,
  'STUDENT LOANS': Icons.school,
  'SUBSCRIPTIONS': Icons.subscriptions,
  'HOME SECURITY': Icons.security,
  'CONSUMER CREDIT': Icons.money,
  'MASTERCARD': Icons.credit_score,
  'VISA': Icons.add_card,
  'PROFESSIONAL ORGANIZATIONS': Icons.group,
  'HOME SERVICES': Icons.bed,
  'OFFICE EQUIPMENT': Icons.home_work,
  'MILITARY ORGANIZATIONS': Icons.military_tech,
  'DELIVERY SERVICES': Icons.local_shipping,
  'DOCTORS': Icons.vaccines,
  'MEDICAL FACILITIES': Icons.medical_services,
  'DENTAL FACILITIES': Icons.local_hospital,
  'PAGING': Icons.sync_alt,
  'TAX AUTHORITIES': Icons.payments,
  'FITNESS (HEALTH CLUBS)': Icons.fitness_center,
  'EDUCATIONAL GROUPS': Icons.school,
  'MISCELLANEOUS': Icons.shopping_bag,
  'RELIGIOUS ORGANIZATIONS': Icons.church,
  'STORAGE UNITS': Icons.inventory_2,
  'HOME OWNERS ASSOCIATIONS': Icons.home,
  'INTERNET COMPANIES': Icons.language,
  'HOME EQUITY': Icons.holiday_village,
  'LINE OF CREDIT': Icons.monetization_on,
  'RADD': Icons.radio,
  'VANTIVE': Icons.vpn_key,
  'RETAIL CARD': Icons.store,
  'NONABT': Icons.comment_bank,
  'OIL': Icons.local_fire_department,
  'GAS CARD': Icons.local_gas_station,
  'FINANCIAL INSTITUTION': Icons.business_center,
  'NON-ABT CREDIT CARDS': Icons.comment_bank,
  'AMERICAN EXPRESS': Icons.account_balance_wallet,
  'ELECTRIC': Icons.electric_bike,
  'GARBAGE': Icons.delete_forever,
  'RECYCLE': Icons.restore_from_trash,
  'NATURAL GAS': Icons.local_fire_department,
  'SEWER': Icons.water_damage,
  'CHILDCARE': Icons.child_care,
  'HOSPITAL': Icons.local_hospital,
  'LAWN CARE': Icons.landscape,
  'LEISURE': Icons.sports_esports,
  'MEMBERSHIP FEES': Icons.card_membership,
  'PARTS': Icons.car_repair,
  'SUPPLIES': Icons.shopping_bag,
  'RENT': Icons.bedroom_parent,
  'TRANSPORTATION': Icons.airport_shuttle,
  'GIFT CARDS': Icons.redeem,
  'GOVERNMENT': Icons.verified_user,
  'INMATE PAYMENT': Icons.payment,
};
