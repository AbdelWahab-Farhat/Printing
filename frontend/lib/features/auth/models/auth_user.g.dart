// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EmployeeServicePrice _$EmployeeServicePriceFromJson(
  Map<String, dynamic> json,
) => _EmployeeServicePrice(
  service: json['service'] as String,
  label: json['label'] as String,
  suggestedPrice: json['suggested_price'] as String?,
);

Map<String, dynamic> _$EmployeeServicePriceToJson(
  _EmployeeServicePrice instance,
) => <String, dynamic>{
  'service': instance.service,
  'label': instance.label,
  'suggested_price': instance.suggestedPrice,
};

_AuthUser _$AuthUserFromJson(Map<String, dynamic> json) => _AuthUser(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  phone: json['phone'] as String,
  email: json['email'] as String?,
  employeeCode: json['employee_code'] as String?,
  photoUrl: json['photo_url'] as String?,
  roles:
      (json['roles'] as List<dynamic>?)
          ?.map((e) => UserRole.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <UserRole>[],
  permissions: (json['permissions'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  isActive: json['is_active'] as bool? ?? true,
  salary: json['salary'] as String?,
  autoSalary: json['auto_salary'] as bool? ?? true,
  services:
      (json['services'] as List<dynamic>?)
          ?.map((e) => EmployeeServicePrice.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <EmployeeServicePrice>[],
  isAdmin: json['is_admin'] as bool? ?? false,
  isInvestor: json['is_investor'] as bool? ?? false,
);

Map<String, dynamic> _$AuthUserToJson(_AuthUser instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
  'email': instance.email,
  'employee_code': instance.employeeCode,
  'photo_url': instance.photoUrl,
  'roles': instance.roles.map((e) => e.toJson()).toList(),
  'permissions': instance.permissions,
  'is_active': instance.isActive,
  'salary': instance.salary,
  'auto_salary': instance.autoSalary,
  'services': instance.services.map((e) => e.toJson()).toList(),
  'is_admin': instance.isAdmin,
  'is_investor': instance.isInvestor,
};

_UserRole _$UserRoleFromJson(Map<String, dynamic> json) =>
    _UserRole(name: json['name'] as String, label: json['label'] as String);

Map<String, dynamic> _$UserRoleToJson(_UserRole instance) => <String, dynamic>{
  'name': instance.name,
  'label': instance.label,
};

_AuthSession _$AuthSessionFromJson(Map<String, dynamic> json) => _AuthSession(
  user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
  token: json['token'] as String,
);

Map<String, dynamic> _$AuthSessionToJson(_AuthSession instance) =>
    <String, dynamic>{'user': instance.user.toJson(), 'token': instance.token};
