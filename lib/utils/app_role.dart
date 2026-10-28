enum AppUserType { landlord, tenant, contractor }

AppUserType selectedUserRole = AppUserType.landlord;

AppUserType appUserTypeFromString(String role) {
  switch (role.toLowerCase().trim()) {
    case 'tenant':
      return AppUserType.tenant;
    case 'contractor':
      return AppUserType.contractor;
    case 'landlord':
    default:
      return AppUserType.landlord;
  }
}
