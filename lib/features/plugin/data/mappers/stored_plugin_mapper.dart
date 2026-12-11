import 'package:jetbrains_plugins/features/plugin/data/dto/stored_plugin_dto.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_model.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_pricing.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_urls.dart';
import 'package:jetbrains_plugins/features/plugin/domain/vendor_model.dart';

/// Модель → формат хранилища. Нужен при записи.
extension PluginModelStoredMapper on PluginModel {
  StoredPluginDto toStored() => StoredPluginDto(
    id: id,
    xmlId: xmlId,
    name: name,
    preview: preview,
    downloads: downloads,
    rating: rating,
    pricing: pricing.name,
    tags: tags,
    vendor: StoredVendorDto(
      slug: vendor.slug,
      name: vendor.name,
      url: vendor.url,
      country: vendor.country,
      isVerified: vendor.isVerified,
    ),
    urls: StoredUrlsDto(
      docUrl: urls.docUrl,
      sourceCodeUrl: urls.sourceCodeUrl,
      bugtrackerUrl: urls.bugtrackerUrl,
      forumUrl: urls.forumUrl,
    ),
  );
}

/// Формат хранилища → модель. Нужен при чтении.
extension StoredPluginDtoMapper on StoredPluginDto {
  PluginModel toModel() => PluginModel(
    id: id,
    xmlId: xmlId,
    name: name,
    preview: preview,
    downloads: downloads,
    rating: rating,
    // В хранилище мог остаться неизвестный модели распространения: после
    // обновления приложения такая запись не должна ломать список.
    pricing: _pricingByName[pricing] ?? PluginPricing.free,
    tags: tags,
    vendor: VendorModel(
      slug: vendor.slug,
      name: vendor.name,
      url: vendor.url,
      country: vendor.country,
      isVerified: vendor.isVerified,
    ),
    urls: PluginUrls(
      docUrl: urls.docUrl,
      sourceCodeUrl: urls.sourceCodeUrl,
      bugtrackerUrl: urls.bugtrackerUrl,
      forumUrl: urls.forumUrl,
    ),
  );
}

final Map<String, PluginPricing> _pricingByName = PluginPricing.values
    .asNameMap();
