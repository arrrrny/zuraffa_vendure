part of 'vendure_order_detail_mapping.dart';

// Part of `vendure_order_detail_mapping.dart`: the product/facet/asset/option/
// tax-rate element family of the `orderFragment` document. Shares the main
// library's imports and private namespace (no imports here).

/// One `ProductVariant` of the document. `product` is selected as `{id}` so it
/// maps to a product shell carrying that id; `taxRateApplied` is selected as
/// the `taxRateFragment` subset (mapped below); `featuredAsset` is nullable.
ProductVariant _productVariantFromWire(_Wire wire, String path) =>
    ProductVariant.fromTrusted(
      assets: <Asset>[
        for (final rawAsset in wire.objects('assets'))
          _assetFromWire(_Wire(rawAsset, '$path/assets'), '$path/assets'),
      ],
      createdAt: wire.dateTime('createdAt'),
      currencyCode: wire.currencyCode('currencyCode'),
      facetValues: <FacetValue>[
        for (final rawFacetValue in wire.objects('facetValues'))
          _facetValueFromWire(
            _Wire(rawFacetValue, '$path/facetValues'),
            '$path/facetValues',
          ),
      ],
      featuredAsset: _optionalAsset(wire, 'featuredAsset'),
      id: wire.string('id'),
      languageCode: LanguageCode.fromWire(wire.string('languageCode')),
      name: wire.string('name'),
      options: <ProductOption>[
        for (final rawOption in wire.objects('options'))
          _productOptionFromWire(
            _Wire(rawOption, '$path/options'),
            '$path/options',
          ),
      ],
      price: wire.number('price'),
      priceWithTax: wire.number('priceWithTax'),
      product: _productShell(
        _Wire(wire.object('product'), '$path/product').string('id'),
      ),
      productId: wire.string('productId'),
      sku: wire.string('sku'),
      stockLevel: wire.string('stockLevel'),
      taxCategory: _taxCategoryFromWire(
        _Wire(wire.object('taxCategory'), '$path/taxCategory'),
        '$path/taxCategory',
      ),
      taxRateApplied: _taxRateFromWire(
        _Wire(
          wire.optionalObject('taxRateApplied') ?? const {},
          '$path/taxRateApplied',
        ),
        '$path/taxRateApplied',
        present: wire.optionalObject('taxRateApplied') != null,
      ),
      translations: <ProductVariantTranslation>[
        for (final rawTranslation in wire.objects('translations'))
          _productVariantTranslationFromWire(
            _Wire(rawTranslation, '$path/translations'),
            '$path/translations',
          ),
      ],
      updatedAt: wire.dateTime('updatedAt'),
    );

ProductVariantTranslation _productVariantTranslationFromWire(
  _Wire wire,
  String path,
) => ProductVariantTranslation.fromTrusted(
  createdAt: wire.dateTime('createdAt'),
  id: wire.string('id'),
  languageCode: LanguageCode.fromWire(wire.string('languageCode')),
  name: wire.string('name'),
  updatedAt: wire.dateTime('updatedAt'),
);

/// One `ProductOption` of the document; `group` is selected as
/// `{id, name, code}` and maps to a product-option-group shell.
ProductOption _productOptionFromWire(_Wire wire, String path) {
  final group = _Wire(wire.object('group'), '$path/group');
  return ProductOption.fromTrusted(
    code: wire.string('code'),
    createdAt: wire.dateTime('createdAt'),
    group: _productOptionGroupShell(
      id: group.string('id'),
      name: group.string('name'),
      code: group.string('code'),
    ),
    groupId: wire.string('groupId'),
    id: wire.string('id'),
    languageCode: LanguageCode.fromWire(wire.string('languageCode')),
    name: wire.string('name'),
    translations: <ProductOptionTranslation>[
      for (final rawTranslation in wire.objects('translations'))
        _productOptionTranslationFromWire(
          _Wire(rawTranslation, '$path/translations'),
          '$path/translations',
        ),
    ],
    updatedAt: wire.dateTime('updatedAt'),
  );
}

ProductOptionTranslation _productOptionTranslationFromWire(
  _Wire wire,
  String path,
) => ProductOptionTranslation.fromTrusted(
  createdAt: wire.dateTime('createdAt'),
  id: wire.string('id'),
  languageCode: LanguageCode.fromWire(wire.string('languageCode')),
  name: wire.string('name'),
  updatedAt: wire.dateTime('updatedAt'),
);

/// A `ProductOptionGroup` shell carrying the selected `id`/`name`/`code` with
/// empty options/translations and epoch dates.
ProductOptionGroup _productOptionGroupShell({
  required String id,
  required String name,
  required String code,
}) => ProductOptionGroup.fromTrusted(
  code: code,
  createdAt: _epoch,
  id: id,
  languageCode: LanguageCode.en,
  name: name,
  options: const [],
  translations: const [],
  updatedAt: _epoch,
);

/// One `FacetValue` of the document; `facet` is selected as
/// `{id, createdAt, updatedAt, languageCode, code, name}` and maps to a facet
/// shell with empty values/translations and a null valueList.
FacetValue _facetValueFromWire(
  _Wire wire,
  String path,
) => FacetValue.fromTrusted(
  facetId: wire.string('facetId'),
  code: wire.string('code'),
  createdAt: wire.dateTime('createdAt'),
  facet: _facetShell(
    id: _Wire(wire.object('facet'), '$path/facet').string('id'),
    createdAt: _Wire(wire.object('facet'), '$path/facet').dateTime('createdAt'),
    updatedAt: _Wire(wire.object('facet'), '$path/facet').dateTime('updatedAt'),
    languageCode: LanguageCode.fromWire(
      _Wire(wire.object('facet'), '$path/facet').string('languageCode'),
    ),
    code: _Wire(wire.object('facet'), '$path/facet').string('code'),
    name: _Wire(wire.object('facet'), '$path/facet').string('name'),
  ),
  id: wire.string('id'),
  languageCode: LanguageCode.fromWire(wire.string('languageCode')),
  name: wire.string('name'),
  translations: <FacetValueTranslation>[
    for (final rawTranslation in wire.objects('translations'))
      _facetValueTranslationFromWire(
        _Wire(rawTranslation, '$path/translations'),
        '$path/translations',
      ),
  ],
  updatedAt: wire.dateTime('updatedAt'),
);

FacetValueTranslation _facetValueTranslationFromWire(_Wire wire, String path) =>
    FacetValueTranslation.fromTrusted(
      createdAt: wire.dateTime('createdAt'),
      id: wire.string('id'),
      languageCode: LanguageCode.fromWire(wire.string('languageCode')),
      name: wire.string('name'),
      updatedAt: wire.dateTime('updatedAt'),
    );

/// A `Facet` shell carrying the selected scalar fields with empty
/// values/translations and a null valueList.
Facet _facetShell({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required LanguageCode languageCode,
  required String code,
  required String name,
}) => Facet.fromTrusted(
  code: code,
  createdAt: createdAt,
  id: id,
  languageCode: languageCode,
  name: name,
  translations: const [],
  updatedAt: updatedAt,
  valueList: null,
  values: const [],
);

/// One `Asset` of the document; `focalPoint` and `tags` are optional/listed.
Asset _assetFromWire(_Wire wire, String path) => Asset.fromTrusted(
  createdAt: wire.dateTime('createdAt'),
  fileSize: wire.integer('fileSize'),
  focalPoint: _optionalCoordinate(wire, 'focalPoint', path),
  height: wire.integer('height'),
  id: wire.string('id'),
  mimeType: wire.string('mimeType'),
  name: wire.string('name'),
  preview: wire.string('preview'),
  source: wire.string('source'),
  tags: <Tag>[
    for (final rawTag in wire.objects('tags'))
      _tagFromWire(_Wire(rawTag, '$path/tags'), '$path/tags'),
  ],
  type: AssetType.fromWire(wire.string('type')),
  updatedAt: wire.dateTime('updatedAt'),
  width: wire.integer('width'),
);

Tag _tagFromWire(_Wire wire, String path) => Tag.fromTrusted(
  createdAt: wire.dateTime('createdAt'),
  id: wire.string('id'),
  updatedAt: wire.dateTime('updatedAt'),
  value: wire.string('value'),
);

/// A `TaxCategory` from the `taxCategory` subset the variant fragment selects
/// (`createdAt, updatedAt, id, name, isDefault`).
TaxCategory _taxCategoryFromWire(_Wire wire, String path) =>
    TaxCategory.fromTrusted(
      createdAt: wire.dateTime('createdAt'),
      id: wire.string('id'),
      isDefault: wire.boolean('isDefault'),
      name: wire.string('name'),
      updatedAt: wire.dateTime('updatedAt'),
    );

/// A `TaxRate` from the `taxRateFragment` subset (`id, name, enabled, value,
/// category{id, name, isDefault}, zone{id, name}, customerGroup{id, name}`).
/// `createdAt`/`updatedAt` are not selected, so they take the epoch value; the
/// category/zone/customerGroup are shells with empty members/customers. When
/// the field is absent the zero shell is used instead.
TaxRate _taxRateFromWire(_Wire wire, String path, {required bool present}) {
  if (!present) return _taxRateShell;
  final category = _Wire(wire.object('category'), '$path/category');
  final zone = _Wire(wire.object('zone'), '$path/zone');
  final customerGroup = _Wire(
    wire.object('customerGroup'),
    '$path/customerGroup',
  );
  return TaxRate.fromTrusted(
    category: _taxCategoryShell(
      id: category.string('id'),
      name: category.string('name'),
      isDefault: category.boolean('isDefault'),
    ),
    createdAt: _epoch,
    customerGroup: _customerGroupShell(
      id: customerGroup.string('id'),
      name: customerGroup.string('name'),
    ),
    enabled: wire.boolean('enabled'),
    id: wire.string('id'),
    name: wire.string('name'),
    updatedAt: _epoch,
    value: wire.number('value'),
    zone: _zoneShell(id: zone.string('id'), name: zone.string('name')),
  );
}
