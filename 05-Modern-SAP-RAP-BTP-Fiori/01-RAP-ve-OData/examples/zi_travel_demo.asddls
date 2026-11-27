@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Travel Demo - Interface Root View Entity (RAP BO)'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_TRAVEL_DEMO
  as select from ztravel_demo

  /* Standard / Reference Associations (ABAP Flight Reference Scenario) */
  association [0..1] to /DMO/I_Agency            as _Agency        on $projection.AgencyID      = _Agency.AgencyID
  association [0..1] to /DMO/I_Customer          as _Customer      on $projection.CustomerID    = _Customer.CustomerID
  association [0..1] to I_Currency               as _Currency      on $projection.CurrencyCode  = _Currency.Currency
  association [1..1] to /DMO/I_Overall_Status_VH as _OverallStatus on $projection.OverallStatus = _OverallStatus.OverallStatus
{
  key travel_uuid           as TravelUUID,

      travel_id             as TravelID,
      agency_id             as AgencyID,
      customer_id           as CustomerID,
      begin_date            as BeginDate,
      end_date              as EndDate,

      @Semantics.amount.currencyCode: 'CurrencyCode'
      booking_fee           as BookingFee,

      @Semantics.amount.currencyCode: 'CurrencyCode'
      total_price           as TotalPrice,

      currency_code         as CurrencyCode,
      description           as Description,
      overall_status        as OverallStatus,

      /* Administrative Fields - Managed by RAP Framework */
      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,

      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,

      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,

      /* Local ETag - Used for Optimistic Locking on Active/Draft Instance */
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      /* Total ETag - Used for Draft Locking & Cross-Entity ETag Check */
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      /* Exposed Associations */
      _Agency,
      _Customer,
      _Currency,
      _OverallStatus
}
