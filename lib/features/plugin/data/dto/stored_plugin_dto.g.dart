// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_plugin_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredPluginDto _$StoredPluginDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StoredPluginDto', json, ($checkedConvert) {
      final val = StoredPluginDto(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
        xmlId: $checkedConvert('xmlId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        preview: $checkedConvert('preview', (v) => v as String),
        downloads: $checkedConvert('downloads', (v) => (v as num).toInt()),
        rating: $checkedConvert('rating', (v) => (v as num?)?.toDouble()),
        pricing: $checkedConvert('pricing', (v) => v as String),
        tags: $checkedConvert(
          'tags',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        vendor: $checkedConvert(
          'vendor',
          (v) => StoredVendorDto.fromJson(v as Map<String, dynamic>),
        ),
        urls: $checkedConvert(
          'urls',
          (v) => StoredUrlsDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StoredPluginDtoToJson(StoredPluginDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'xmlId': instance.xmlId,
      'name': instance.name,
      'preview': instance.preview,
      'downloads': instance.downloads,
      'rating': instance.rating,
      'pricing': instance.pricing,
      'tags': instance.tags,
      'vendor': instance.vendor.toJson(),
      'urls': instance.urls.toJson(),
    };

StoredVendorDto _$StoredVendorDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StoredVendorDto', json, ($checkedConvert) {
      final val = StoredVendorDto(
        slug: $checkedConvert('slug', (v) => v as String?),
        name: $checkedConvert('name', (v) => v as String),
        url: $checkedConvert('url', (v) => v as String),
        country: $checkedConvert('country', (v) => v as String?),
        isVerified: $checkedConvert('isVerified', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$StoredVendorDtoToJson(StoredVendorDto instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'name': instance.name,
      'url': instance.url,
      'country': instance.country,
      'isVerified': instance.isVerified,
    };

StoredUrlsDto _$StoredUrlsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StoredUrlsDto', json, ($checkedConvert) {
      final val = StoredUrlsDto(
        docUrl: $checkedConvert('docUrl', (v) => v as String),
        sourceCodeUrl: $checkedConvert('sourceCodeUrl', (v) => v as String),
        bugtrackerUrl: $checkedConvert('bugtrackerUrl', (v) => v as String),
        forumUrl: $checkedConvert('forumUrl', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$StoredUrlsDtoToJson(StoredUrlsDto instance) =>
    <String, dynamic>{
      'docUrl': instance.docUrl,
      'sourceCodeUrl': instance.sourceCodeUrl,
      'bugtrackerUrl': instance.bugtrackerUrl,
      'forumUrl': instance.forumUrl,
    };
