import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/sort_order.dart';

part 'customer_sort_parameter.zorphy.dart';

/// Vendure `CustomerSortParameter` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $CustomerSortParameter {
  SortOrder? get createdAt;
  SortOrder? get emailAddress;
  SortOrder? get firstName;
  SortOrder? get id;
  SortOrder? get lastName;
  SortOrder? get phoneNumber;
  SortOrder? get title;
  SortOrder? get updatedAt;
}
