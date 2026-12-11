import 'package:json_annotation/json_annotation.dart';

part 'stored_plugin_dto.g.dart';

/// Запись плагина в том виде, в каком она лежит в локальном хранилище.
///
/// Это не ответ сервера, а наш собственный формат: в нём ровно поля модели,
/// без вложенности JetBrains API. Сервер может поменять ответ, а сохранённое
/// у пользователя останется читаемым.
///
/// Запись хранится целиком, а не только номер: без сети приложение должно
/// показать название, теги и вендора, а взять их больше неоткуда.
@JsonSerializable(createToJson: true, explicitToJson: true)
class StoredPluginDto {
  const StoredPluginDto({
    required this.id,
    required this.xmlId,
    required this.name,
    required this.preview,
    required this.downloads,
    required this.rating,
    required this.pricing,
    required this.tags,
    required this.vendor,
    required this.urls,
  });

  factory StoredPluginDto.fromJson(Map<String, dynamic> json) =>
      _$StoredPluginDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredPluginDtoToJson(this);

  final int id;
  final String xmlId;
  final String name;
  final String preview;
  final int downloads;
  final double? rating;

  /// Модель распространения именем перечисления: `free`, `freemium`, `paid`.
  final String pricing;
  final List<String> tags;
  final StoredVendorDto vendor;
  final StoredUrlsDto urls;
}

@JsonSerializable(createToJson: true, explicitToJson: true)
class StoredVendorDto {
  const StoredVendorDto({
    required this.slug,
    required this.name,
    required this.url,
    required this.country,
    required this.isVerified,
  });

  factory StoredVendorDto.fromJson(Map<String, dynamic> json) =>
      _$StoredVendorDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredVendorDtoToJson(this);

  final String? slug;
  final String name;
  final String url;
  final String? country;
  final bool isVerified;
}

@JsonSerializable(createToJson: true, explicitToJson: true)
class StoredUrlsDto {
  const StoredUrlsDto({
    required this.docUrl,
    required this.sourceCodeUrl,
    required this.bugtrackerUrl,
    required this.forumUrl,
  });

  factory StoredUrlsDto.fromJson(Map<String, dynamic> json) =>
      _$StoredUrlsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredUrlsDtoToJson(this);

  final String docUrl;
  final String sourceCodeUrl;
  final String bugtrackerUrl;
  final String forumUrl;
}
