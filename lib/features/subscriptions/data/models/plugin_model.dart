import '../../domain/entities/plugin_entity.dart';

class PluginModel extends PluginEntity {
  const PluginModel({
    required super.id,
    required super.name,
    required super.price,
  });

  factory PluginModel.fromJson(Map<String, dynamic> json) {
    return PluginModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
    };
  }

  factory PluginModel.fromEntity(PluginEntity plugin) {
    return PluginModel(
      id: plugin.id,
      name: plugin.name,
      price: plugin.price,
    );
  }
}
