using { sap.uzmanlik.siparis as db } from './schema';

/**
 * SAP CAP OData V4 Servis Tanımı
 * Varsayılan endpoint: /odata/v4/catalog
 */
@(path: '/odata/v4/catalog')
@(requires: 'authenticated-user')
service CatalogService {

    /**
     * Ürünler salt okunur (read-only) olarak dışarı açılır
     */
    @readonly
    entity Products as projection on db.Products;

    @readonly
    entity Customers as projection on db.Customers;

    @readonly
    entity OrderStatuses as projection on db.OrderStatuses;

    /**
     * Siparişler: Draft (Taslak) yönetimi ve rol bazlı yetkilendirme (XSUAA) ile açılır
     */
    @odata.draft.enabled
    @(restrict: [
        { grant: ['READ', 'CREATE', 'UPDATE'], to: 'SalesRep' },
        { grant: ['READ', 'approveOrder', 'rejectOrder'], to: 'SalesManager' },
        { grant: '*', to: 'Admin' }
    ])
    entity Orders as projection on db.Orders actions {
        /**
         * Bound Action: Seçili siparişi onaylar ve S/4HANA'ya (API_SALES_ORDER_SRV) replike eder
         */
        @(
            Common.SideEffects: { TargetProperties: ['status_code', 's4SalesOrder'] }
        )
        action approveOrder(comment : String(250)) returns Orders;

        /**
         * Bound Action: Siparişi gerekçe ile reddeder
         */
        @(
            Common.SideEffects: { TargetProperties: ['status_code'] }
        )
        action rejectOrder(reason : String(250) not null) returns Orders;
    };

    entity OrderItems as projection on db.OrderItems;

    /**
     * Unbound Function: Belirli bir müşterinin açık sipariş toplamını hesaplar
     */
    function getCustomerOpenTotal(customerId : UUID) returns Decimal(15, 2);
}

/* ============================================================================
 * SAP FIORI ELEMENTS UI ANNOTATIONS (List Report & Object Page)
 * ============================================================================ */

annotate CatalogService.Orders with @(
    UI: {
        // Object Page üst başlık bilgisi
        HeaderInfo: {
            TypeName       : 'Satış Siparişi',
            TypeNamePlural : 'Satış Siparişleri',
            Title          : { Value: orderNumber },
            Description    : { Value: customer.companyName }
        },

        // List Report filtre çubuğu (Filter Bar) alanları
        SelectionFields: [
            orderNumber,
            customer_ID,
            status_code,
            orderDate
        ],

        // List Report ana tablo kolonları ve aksiyon butonları
        LineItem: [
            {
                $Type : 'UI.DataFieldForAction',
                Action: 'CatalogService.approveOrder',
                Label : 'Onayla'
            },
            {
                $Type : 'UI.DataFieldForAction',
                Action: 'CatalogService.rejectOrder',
                Label : 'Reddet'
            },
            { Value: orderNumber,          Label: 'Sipariş No' },
            { Value: customer.companyName, Label: 'Müşteri' },
            { Value: orderDate,            Label: 'Sipariş Tarihi' },
            { Value: totalAmount,          Label: 'Toplam Tutar' },
            {
                Value       : status_code,
                Label       : 'Durum',
                Criticality : status.criticality
            },
            { Value: s4SalesOrder,         Label: 'S/4HANA Belge No' }
        ],

        // Object Page sekme / bölüm yapısı (Facets)
        Facets: [
            {
                $Type  : 'UI.ReferenceFacet',
                ID     : 'GeneralInfoFacet',
                Label  : 'Genel Bilgiler',
                Target : '@UI.FieldGroup#GeneralInfo'
            },
            {
                $Type  : 'UI.ReferenceFacet',
                ID     : 'OrderItemsFacet',
                Label  : 'Sipariş Kalemleri',
                Target : 'items/@UI.LineItem'
            }
        ],

        // Genel Bilgiler alan grubu
        FieldGroup#GeneralInfo: {
            Data: [
                { Value: orderNumber,  Label: 'Sipariş Numarası' },
                { Value: orderDate,    Label: 'Sipariş Tarihi' },
                { Value: customer_ID,  Label: 'Müşteri' },
                { Value: totalAmount,  Label: 'Toplam Tutar' },
                { Value: s4SalesOrder, Label: 'S/4HANA Satış Siparişi' },
                { Value: notes,        Label: 'Notlar' }
            ]
        }
    }
) {
    // Müşteri alanı için Value Help (F4 Arama Yardımı)
    customer @(
        Common.Text            : customer.companyName,
        Common.TextArrangement : #TextOnly,
        Common.ValueList       : {
            CollectionPath : 'Customers',
            Parameters     : [
                { $Type: 'Common.ValueListParameterInOut', LocalDataProperty: customer_ID, ValueListProperty: 'ID' },
                { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'bpNumber' },
                { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'companyName' }
            ]
        }
    );

    totalAmount @(Measures.ISOCurrency: currency_code);
};

// Sipariş Kalemleri (Child Entity) tablosu için UI Annotation
annotate CatalogService.OrderItems with @(
    UI.LineItem: [
        { Value: itemNo,       Label: 'Kalem' },
        { Value: product.name, Label: 'Ürün' },
        { Value: quantity,     Label: 'Miktar' },
        { Value: unitPrice,    Label: 'Birim Fiyat' },
        { Value: netAmount,    Label: 'Net Tutar' }
    ]
);
