namespace sap.uzmanlik.siparis;

using {
    cuid,
    managed,
    Currency,
    Country
} from '@sap/cds/common';

/**
 * Sipariş yaşam döngüsü durum kodları (Code List)
 */
type OrderStatusCode : String(1) enum {
    Draft     = 'D'; // Taslak
    Submitted = 'S'; // Onaya Gönderildi
    Approved  = 'A'; // Onaylandı
    Rejected  = 'R'; // Reddedildi
    Completed = 'C'; // Tamamlandı
}

/**
 * Sipariş Durumları (Fiori Value Help ve Criticality desteği ile)
 */
entity OrderStatuses {
    key code        : OrderStatusCode;
        name        : localized String(40);
        criticality : Integer; // 1: Negative (Kırmızı), 2: Critical (Sarı), 3: Positive (Yeşil), 0: Neutral
}

/**
 * Ürün Kataloğu (Master Data)
 * cuid    -> Otomatik UUID primary key (ID) ekler
 * managed -> createdAt, createdBy, modifiedAt, modifiedBy alanlarını ekler
 */
entity Products : cuid, managed {
    productCode  : String(20) not null;
    name         : localized String(100) not null;
    description  : localized String(500);
    category     : String(50);
    unitPrice    : Decimal(15, 2) not null;
    currency     : Currency;
    stockQty     : Integer default 0;
    isActive     : Boolean default true;
}

/**
 * Müşteri Ana Verisi (S/4HANA Business Partner ile eşleşebilir)
 */
entity Customers : cuid, managed {
    bpNumber     : String(10) not null; // S/4HANA Business Partner ID
    companyName  : String(120) not null;
    email        : String(120);
    country      : Country;
    creditLimit  : Decimal(15, 2);
    currency     : Currency;
    orders       : Association to many Orders on orders.customer = $self;
}

/**
 * Satış Siparişi Başlığı (Transactional Root Entity)
 */
entity Orders : cuid, managed {
    orderNumber  : String(16) not null;
    orderDate    : Date not null;
    customer     : Association to Customers not null;
    status       : Association to OrderStatuses default 'D';
    totalAmount  : Decimal(15, 2) default 0;
    currency     : Currency;
    notes        : String(500);
    s4SalesOrder : String(10); // S/4HANA'da oluşturulan VBAP/VBAK sipariş numarası

    /**
     * Composition: Kalemlerin yaşam döngüsü başlığa bağlıdır (Deep Insert / Cascade Delete).
     */
    items        : Composition of many OrderItems
                       on items.parent = $self;
}

/**
 * Satış Siparişi Kalemleri (Child Entity)
 */
entity OrderItems : cuid {
    parent       : Association to Orders not null;
    itemNo       : Integer not null;
    product      : Association to Products not null;
    quantity     : Integer not null;
    unitPrice    : Decimal(15, 2) not null;
    netAmount    : Decimal(15, 2) = quantity * unitPrice stored; // Hesaplanan sütun
    currency     : Currency;
}
