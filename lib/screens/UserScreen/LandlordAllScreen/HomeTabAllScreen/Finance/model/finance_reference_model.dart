// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/model/finance_reference_model.dart
enum ChargeType { utility, repair, penalty, service, custom, rent }

extension ChargeTypeX on ChargeType {
  String get label => switch (this) {
        ChargeType.utility => 'Utility charge',
        ChargeType.repair => 'Repair charge',
        ChargeType.penalty => 'Penalty',
        ChargeType.service => 'Service charge',
        ChargeType.custom => 'Custom charge',
        ChargeType.rent => 'Rent',
      };

  String get apiValue => switch (this) {
        ChargeType.utility => 'utility_charge',
        ChargeType.repair => 'repair_charge',
        ChargeType.penalty => 'penalty',
        ChargeType.service => 'service_charge',
        ChargeType.custom => 'custom_charge',
        ChargeType.rent => 'rent',
      };
}

enum BilledTo { leadTenant, specificTenant, allTenantsOnUnit }

extension BilledToX on BilledTo {
  String get label => switch (this) {
        BilledTo.leadTenant => 'Lead tenant',
        BilledTo.specificTenant => 'Specific tenant',
        BilledTo.allTenantsOnUnit => 'All tenants on unit',
      };

  String get apiValue => switch (this) {
        BilledTo.leadTenant => 'lead_tenant',
        BilledTo.specificTenant => 'specific_tenant',
        BilledTo.allTenantsOnUnit => 'all_tenants_on_unit',
      };
}

enum PaymentMethod { bankTransfer, cash, cheque, directDebit, other }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
        PaymentMethod.bankTransfer => 'Bank transfer',
        PaymentMethod.cash => 'Cash',
        PaymentMethod.cheque => 'Cheque',
        PaymentMethod.directDebit => 'Direct debit',
        PaymentMethod.other => 'Other',
      };

  String get apiValue => switch (this) {
        PaymentMethod.bankTransfer => 'bank_transfer',
        PaymentMethod.cash => 'cash',
        PaymentMethod.cheque => 'cheque',
        PaymentMethod.directDebit => 'direct_debit',
        PaymentMethod.other => 'other',
      };
}
