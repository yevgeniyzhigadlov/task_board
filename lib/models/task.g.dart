// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Task _$TaskFromJson(Map<String, dynamic> json) => _Task(
  id: (json['indicator_to_mo_id'] as num).toInt(),
  title: json['name'] as String,
  parentId: (json['parent_id'] as num).toInt(),
  order: (json['order'] as num).toInt(),
  description: json['description'] as String? ?? '',
);

Map<String, dynamic> _$TaskToJson(_Task instance) => <String, dynamic>{
  'indicator_to_mo_id': instance.id,
  'name': instance.title,
  'parent_id': instance.parentId,
  'order': instance.order,
  'description': instance.description,
};
