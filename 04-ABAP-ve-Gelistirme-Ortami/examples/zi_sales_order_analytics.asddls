@AbapCatalog.viewEnhancementCategory: [#PROJECTION_LIST]
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Satış Siparişi Analitik VDM Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
  serviceQuality: #C,
  sizeCategory: #L,
  dataClass: #TRANSACTIONAL
}
@VDM.viewType: #COMPOSITE
@Analytics.dataCategory: #CUBE

/*----------------------------------------------------------------------*
 * Modern CDS View Entity (define view entity) Örneği
 * - DDIC SQL View (@AbapCatalog.sqlViewName) gerektirmez.
 * - VDM Composite Interface katmanında temel satış sipariş başlık (VBAK)
 *   ve kalem (VBAP) verilerini birleştirir.
 * - Associations (lazy join), semantik anotasyonlar ve hesaplanmış
 *   alanlar (CASE, CAST, birim/para birimi ilişkileri) içerir.
 *----------------------------------------------------------------------*/
define view entity ZI_Sales_Order_Analytics
  as select from vbap as _Item
    inner join   vbak as _Header
      on _Item.vbeln = _Header.vbeln

  /* Tembel ilişkiler (Associations) — yalnızca tüketildiğinde JOIN edilir */
  association [0..1] to I_Customer          as _Customer
    on $projection.SoldToParty = _Customer.Customer
  association [0..1] to I_SalesOrganization as _SalesOrganization
    on $projection.SalesOrganization = _SalesOrganization.SalesOrganization
  association [0..1] to I_Product           as _Product
    on $projection.Product = _Product.Product
  association [0..1] to I_Currency          as _Currency
    on $projection.TransactionCurrency = _Currency.Currency
  association [0..1] to I_UnitOfMeasure     as _UnitOfMeasure
    on $projection.SalesUnit = _UnitOfMeasure.UnitOfMeasure

{
  key _Item.vbeln                                              as SalesOrder,
  key _Item.posnr                                              as SalesOrderItem,

      /* Boyut Alanları (Dimensions) */
      @ObjectModel.foreignKey.association: '_SalesOrganization'
      _Header.vkorg                                            as SalesOrganization,

      _Header.vtweg                                            as DistributionChannel,
      _Header.spart                                            as Division,

      @ObjectModel.foreignKey.association: '_Customer'
      _Header.kunnr                                            as SoldToParty,

      @ObjectModel.foreignKey.association: '_Product'
      _Item.matnr                                              as Product,

      _Item.werks                                              as Plant,
      _Header.erdat                                            as CreationDate,

      /* Hesaplanmış Boyut: Sipariş Büyüklük Segmenti */
      @EndUserText.label: 'Kalem Tutar Segmenti'
      case
        when _Item.netwr >= 50000 then 'HIGH'
        when _Item.netwr >= 10000 then 'MEDIUM'
        else                           'LOW'
      end                                                      as OrderValueSegment,

      /* Hesaplanmış Boyut: Reddedilme Durumu Bayrağı */
      @EndUserText.label: 'Reddedildi mi?'
      case
        when _Item.abgru is initial then cast( ''  as abap_boolean preserving type )
        else                             cast( 'X' as abap_boolean preserving type )
      end                                                      as IsRejected,

      /* Ölçü Birimi ve Para Birimi Referans Alanları */
      @Semantics.currencyCode: true
      @ObjectModel.foreignKey.association: '_Currency'
      _Item.waerk                                              as TransactionCurrency,

      @Semantics.unitOfMeasure: true
      @ObjectModel.foreignKey.association: '_UnitOfMeasure'
      _Item.vrkme                                              as SalesUnit,

      /* Ölçümler (Measures) ve Semantik Bağlantılar */
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'SalesUnit'
      _Item.kwmeng                                             as OrderQuantity,

      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Item.netwr                                              as NetAmount,

      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Item.mwsbp                                              as TaxAmount,

      /* Hesaplanmış Ölçüm: KDV Dahil Brüt Tutar */
      @EndUserText.label: 'Brüt Tutar (KDV Dahil)'
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast( _Item.netwr + _Item.mwsbp as abap.curr( 15, 2 ) )  as GrossAmount,

      /* Hesaplanmış Ölçüm: Tahmini Birim Net Fiyat (Sıfıra bölme korumalı) */
      @EndUserText.label: 'Efektif Birim Fiyat'
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
        when _Item.kwmeng > 0
          then cast( division( _Item.netwr, _Item.kwmeng, 2 ) as abap.curr( 15, 2 ) )
        else
          cast( 0 as abap.curr( 15, 2 ) )
      end                                                      as EffectiveUnitPrice,

      /* Association'ları üst katman (Consumption View / Fiori) için dışa aç */
      _Customer,
      _SalesOrganization,
      _Product,
      _Currency,
      _UnitOfMeasure
}
where
  _Header.vbtyp = 'C' -- Yalnızca standart müşteri siparişleri (Standard Sales Order)
