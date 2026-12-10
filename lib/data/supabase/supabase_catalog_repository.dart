import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/models/material.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'error_mapper.dart';
import 'supabase_mappers.dart';

class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._client);
  final SupabaseClient _client;
  static const _select =
      'material_id, slug, name, category, description, sort_order, '
      'price_per_kg_paisa, price_updated_at';

  @override
  Future<List<Material>> fetchMaterials() async {
    try {
      final rows = await _client
          .from('material_current_prices')
          .select(_select)
          .order('sort_order', ascending: true);
      return asMaps(rows).map(Material.fromMap).toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<Material> fetchMaterial(String id) async {
    try {
      return Material.fromMap(asMap(await _client
          .from('material_current_prices')
          .select(_select)
          .eq('material_id', id)
          .single()));
    } catch (e) {
      throw mapError(e);
    }
  }
}
