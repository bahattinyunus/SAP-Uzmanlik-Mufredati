@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Travel Demo - Projection View (Fiori Elements)'
@Metadata.allowExtensions: true
@Search.searchable: true

@UI: {
  headerInfo: {
    typeName: 'Seyahat Kaydı',
    typeNamePlural: 'Seyahat Kayıtları',
    title: {
      type: #STANDARD,
      value: 'TravelID'
    },
    description: {
      value: 'Description'
    }
  },
  presentationVariant: [{
    sortOrder: [{
      by: 'TravelID',
      direction: #DESC
    }],
    visualizations: [{
      type: #AS_LINEITEM
    }]
  }]
}
define root view entity ZC_TRAVEL_DEMO
  provider contract transactional_query
  as projection on ZI_TRAVEL_DEMO
{
      @UI.facet: [
        {
          id: 'TravelGeneralInfo',
          purpose: #STANDARD,
          type: #IDENTIFICATION_REFERENCE,
          label: 'Genel Bilgiler',
          position: 10
        }
      ]

      @UI.hidden: true
  key TravelUUID,

      @Search.defaultSearchElement: true
      @UI: {
        lineItem: [
          { position: 10, importance: #HIGH },
          { type: #FOR_ACTION, dataAction: 'acceptTravel',   label: 'Onayla',      position: 10 },
          { type: #FOR_ACTION, dataAction: 'rejectTravel',   label: 'Reddet',      position: 20 },
          { type: #FOR_ACTION, dataAction: 'deductDiscount', label: 'İndirim Yap', position: 30 }
        ],
        identification: [
          { position: 10, label: 'Seyahat No' },
          { type: #FOR_ACTION, dataAction: 'acceptTravel',   label: 'Onayla' },
          { type: #FOR_ACTION, dataAction: 'rejectTravel',   label: 'Reddet' },
          { type: #FOR_ACTION, dataAction: 'deductDiscount', label: 'İndirim Yap' }
        ],
        selectionField: [{ position: 10 }]
      }
      TravelID,

      @Search.defaultSearchElement: true
      @ObjectModel.text.element: ['AgencyName']
      @Consumption.valueHelpDefinition: [{
        entity: { name: '/DMO/I_Agency_StdVH', element: 'AgencyID' },
        useForValidation: true
      }]
      @UI: {
        lineItem:       [{ position: 20, importance: #HIGH, label: 'Acenta' }],
        identification: [{ position: 20, label: 'Acenta' }],
        selectionField: [{ position: 20 }]
      }
      AgencyID,
      _Agency.Name               as AgencyName,

      @Search.defaultSearchElement: true
      @ObjectModel.text.element: ['CustomerName']
      @Consumption.valueHelpDefinition: [{
        entity: { name: '/DMO/I_Customer_StdVH', element: 'CustomerID' },
        useForValidation: true
      }]
      @UI: {
        lineItem:       [{ position: 30, importance: #HIGH, label: 'Müşteri' }],
        identification: [{ position: 30, label: 'Müşteri' }],
        selectionField: [{ position: 30 }]
      }
      CustomerID,
      _Customer.LastName         as CustomerName,

      @UI: {
        lineItem:       [{ position: 40, importance: #MEDIUM, label: 'Başlangıç Tarihi' }],
        identification: [{ position: 40, label: 'Başlangıç Tarihi' }]
      }
      BeginDate,

      @UI: {
        lineItem:       [{ position: 50, importance: #MEDIUM, label: 'Bitiş Tarihi' }],
        identification: [{ position: 50, label: 'Bitiş Tarihi' }]
      }
      EndDate,

      @Semantics.amount.currencyCode: 'CurrencyCode'
      @UI: {
        lineItem:       [{ position: 60, importance: #MEDIUM, label: 'Rezervasyon Ücreti' }],
        identification: [{ position: 60, label: 'Rezervasyon Ücreti' }]
      }
      BookingFee,

      @Semantics.amount.currencyCode: 'CurrencyCode'
      @UI: {
        lineItem:       [{ position: 70, importance: #HIGH, label: 'Toplam Tutar' }],
        identification: [{ position: 70, label: 'Toplam Tutar' }]
      }
      TotalPrice,

      @Consumption.valueHelpDefinition: [{
        entity: { name: 'I_CurrencyStdVH', element: 'Currency' },
        useForValidation: true
      }]
      CurrencyCode,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @UI: {
        lineItem:       [{ position: 80, importance: #LOW, label: 'Açıklama' }],
        identification: [{ position: 80, label: 'Açıklama' }]
      }
      Description,

      @ObjectModel.text.element: ['OverallStatusText']
      @Consumption.valueHelpDefinition: [{
        entity: { name: '/DMO/I_Overall_Status_VH', element: 'OverallStatus' },
        useForValidation: true
      }]
      @UI: {
        lineItem:       [{ position: 90, importance: #HIGH, label: 'Durum' }],
        identification: [{ position: 90, label: 'Durum' }],
        selectionField: [{ position: 40 }]
      }
      OverallStatus,
      _OverallStatus._Text.Text  as OverallStatusText : localized,

      /* Technical / ETag fields needed by OData V4 & Draft */
      @UI.hidden: true
      LocalLastChangedAt,

      @UI.hidden: true
      LastChangedAt,

      /* Redirected / Exposed Associations */
      _Agency,
      _Customer,
      _Currency,
      _OverallStatus
}
