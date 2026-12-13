import 'package:sqflite/sqflite.dart';
import '../../../../features/retail/domain/catalog_csv.dart';
import '../../../../features/retail/domain/retail_rules.dart';
import '../../../../features/retail/data/batch_repository.dart';
import '../../../../features/retail/data/retail_repository.dart';
import '../../../../core/store/store_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/database/database_constants.dart';
import '../models/product_model.dart';

class ProductRepository {
  final DatabaseHelper _dbHelper;
  final _uuid = const Uuid();

  ProductRepository(this._dbHelper);

  Future<List<ProductModel>> getAllProducts() async {
    final products = await _dbHelper.query(
      DatabaseConstants.tableProducts,
      where: 'is_active = 1',
      orderBy: 'name ASC',
    );
    return products.map((product) => ProductModel.fromMap(product)).toList();
  }

  // POS shows sellable quantity; canonical product stock remains unchanged.
  Future<List<ProductModel>> getSellableProducts() async {
    final rows=await _dbHelper.rawQuery("SELECT p.*, CASE WHEN t.product_id IS NULL THEN p.quantity ELSE COALESCE((SELECT SUM(b.remaining_quantity) FROM retail_batches b WHERE b.product_id=p.id AND b.expires_on>=?),0) END AS sellable_quantity FROM products p LEFT JOIN retail_batch_products t ON t.product_id=p.id WHERE p.is_active=1 ORDER BY p.name",[BatchRepository.today()]);
    return rows.map((r)=>ProductModel.fromMap({...r,'quantity':r['sellable_quantity']})).toList();
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final products = await _dbHelper.query(
      DatabaseConstants.tableProducts,
      where: '(name LIKE ? OR sku LIKE ? OR barcode LIKE ?) AND is_active = 1',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return products.map((product) => ProductModel.fromMap(product)).toList();
  }

  Future<ProductModel?> getProductById(int id) async {
    final products = await _dbHelper.query(
      DatabaseConstants.tableProducts,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (products.isNotEmpty) {
      return ProductModel.fromMap(products.first);
    }
    return null;
  }

  Future<ProductModel?> getProductByBarcode(String barcode) async {
    final products = await _dbHelper.query(
      DatabaseConstants.tableProducts,
      where: 'TRIM(barcode) = ? COLLATE NOCASE AND is_active = 1',
      whereArgs: [barcode.trim()],
    );
    if (products.length > 1) throw StateError('الباركود مكرر في البيانات القديمة؛ اختر المنتج بالاسم وصحح الرموز');
    if (products.isNotEmpty) {
      return ProductModel.fromMap(products.first);
    }
    return null;
  }

  Future<List<ProductModel>> getLowStockProducts() async {
    final products = await _dbHelper.query(
      DatabaseConstants.tableProducts,
      where: 'quantity <= min_quantity_alert AND is_active = 1',
      orderBy: 'quantity ASC',
    );
    return products.map((product) => ProductModel.fromMap(product)).toList();
  }

  Future<List<ProductModel>> getOutOfStockProducts() async {
    final products = await _dbHelper.query(
      DatabaseConstants.tableProducts,
      where: 'quantity <= 0 AND is_active = 1',
      orderBy: 'name ASC',
    );
    return products.map((product) => ProductModel.fromMap(product)).toList();
  }

  void _validate(ProductModel p) {
    if (p.name.trim().isEmpty || p.quantity < 0 || p.minQuantityAlert < 0 || !p.purchasePrice.isFinite || p.purchasePrice < 0 || !p.salePrice.isFinite || p.salePrice < 0) throw ArgumentError('بيانات المنتج غير صالحة');
  }

  Future<int> addProduct(ProductModel product, {Map<int,String> fields=const {}}) async {
    _validate(product);
    return _dbHelper.transaction((tx) async {
      final actor=await StoreProvider.requireManager(tx);
      return _insertProduct(tx,actor,product,fields);
    });
  }

  Future<int> _insertProduct(DatabaseExecutor tx,int actor,ProductModel product,Map<int,String> fields) async {
    _validate(product);
      final productWithUuid=product.copyWith(uuid:product.uuid.isEmpty?_uuid.v4():product.uuid,createdAt:DateTime.now(),updatedAt:DateTime.now(),createdBy:actor);
      await RetailRepository.ensureBarcodeAvailable(tx,product.barcode);
      final id=await tx.insert('products',productWithUuid.toDatabaseMap());
      await RetailRepository(_dbHelper).saveValuesInTransaction(tx,actor,id,fields);
      if(product.quantity>0)await tx.insert('inventory_movements',{'uuid':_uuid.v4(),'product_id':id,'movement_type':'MANUAL_ADD','quantity':product.quantity,'quantity_before':0,'quantity_after':product.quantity,'reason':'مخزون افتتاحي','created_by':actor});
      return id;
  }

  Future<List<String>> _catalogErrors(DatabaseExecutor tx,List<CatalogDraft> drafts) async {
    final errors=<String>[];
    final skus=<String>{}, barcodes=<String>{};
    final repo=RetailRepository(_dbHelper);
    for(final draft in drafts){
      final p=draft.product;
      try {
        _validate(p);
        if(p.quantity!=0||p.id!=null)throw StateError('الاستيراد لإنشاء منتجات دون مخزون افتتاحي فقط');
        RetailRules.minor(p.purchasePrice);RetailRules.minor(p.salePrice);
        if(p.sku!=null&&p.sku!.isNotEmpty){
          if(!skus.add(p.sku!.trim().toLowerCase())||(await tx.rawQuery('SELECT id FROM products WHERE TRIM(sku)=? COLLATE NOCASE LIMIT 1',[p.sku!.trim()])).isNotEmpty)throw StateError('SKU مكرر');
        }
        if(p.barcode!=null&&p.barcode!.isNotEmpty){
          if(!barcodes.add(p.barcode!.trim().toLowerCase()))throw StateError('باركود مكرر في الملف');
          await RetailRepository.ensureBarcodeAvailable(tx,p.barcode);
        }
        if(p.categoryId!=null&&(await tx.query('categories',where:'id=? AND is_active=1',whereArgs:[p.categoryId])).isEmpty)throw StateError('التصنيف غير نشط أو غير موجود');
        final applicable=await repo.fieldsFor(tx,p.categoryId,null);
        if(draft.fields.keys.any((id)=>!applicable.any((f)=>f['id']==id)))throw StateError('حقل مخصص غير منطبق على هذا المنتج');
        for(final f in applicable){
          final value=RetailRules.validateField(f,draft.fields[f['id']]??'');
          if(f['kind']=='image'&&value.isNotEmpty)throw StateError('الصور تضاف من بطاقة المنتج لا من CSV');
        }
      }catch(e){errors.add('السجل ${draft.row}: $e');}
    }
    return errors;
  }

  Future<List<String>> previewCatalog(List<CatalogDraft> drafts) => _dbHelper.transaction((tx) async {
    await StoreProvider.requireManager(tx);
    if(drafts.isEmpty||drafts.length>CatalogCsv.maxRows)throw ArgumentError('عدد سجلات غير صالح');
    return _catalogErrors(tx,drafts);
  });

  Future<int> importCatalog(List<CatalogDraft> drafts) => _dbHelper.transaction((tx) => importCatalogInTransaction(tx,drafts));

  Future<int> importCatalogInTransaction(DatabaseExecutor tx,List<CatalogDraft> drafts) async {
    final actor=await StoreProvider.requireManager(tx);
    if(drafts.isEmpty||drafts.length>CatalogCsv.maxRows)throw ArgumentError('عدد سجلات غير صالح');
    final errors=await _catalogErrors(tx,drafts);
    if(errors.isNotEmpty)throw FormatException(errors.join('\n'));
    for(final draft in drafts){await _insertProduct(tx,actor,draft.product,draft.fields);}
    await RetailRepository(_dbHelper).audit(tx,actor,'products',null,'catalog_import','Imported ${drafts.length} zero-stock products');
    return drafts.length;
  }

  Future<List<String>> catalogColumnReference() => _dbHelper.transaction((tx) async {
    await StoreProvider.requireManager(tx);
    final categories=await tx.query('categories',where:'is_active=1',orderBy:'id');
    final fields=await tx.query('retail_fields',where:"active=1 AND kind<>'image'",orderBy:'id');
    return [for(final c in categories)'category_id ${c['id']} — ${c['name']}',for(final f in fields)'field_${f['id']} — ${f['name']} (${f['kind']})${f['required']==1?' *':''}'];
  });

  Future<String> catalogCsv({bool template=false}) => _dbHelper.transaction((tx) async {
    await StoreProvider.requireManager(tx);
    final definitions=await tx.query('retail_fields',where:"active=1 AND kind<>'image'",orderBy:'id');
    final ids=definitions.map((f)=>f['id'] as int).toList();
    final header=[...CatalogCsv.columns,for(final id in ids)'field_$id'];
    if(template)return CatalogCsv.encode([header]);
    final products=await tx.query('products',where:'is_active=1',orderBy:'id',limit:CatalogCsv.maxRows+1);
    if(products.length>CatalogCsv.maxRows)throw StateError('أكثر من 1000 منتج؛ لا يمكن تصدير الكل في هذا المسار');
    final repo=RetailRepository(_dbHelper);
    final rows=<List<Object?>>[header];
    for(final p in products){
      final fields=await repo.fieldsFor(tx,p['category_id'] as int?,p['id'] as int);
      final values={for(final f in fields)f['id']:f['value']};
      rows.add([p['name'],p['sku'],p['barcode'],p['category_id'],p['purchase_price'],p['sale_price'],p['min_quantity_alert'],p['description'],for(final id in ids)values[id]]);
    }
    return CatalogCsv.encode(rows);
  });

  Future<int> updateProduct(ProductModel product, {Map<int,String> fields=const {}}) async {
    _validate(product);
    await StoreProvider.requireManager(await _dbHelper.database);
    final updatedProduct = product.copyWith(
      updatedAt: DateTime.now(),
      syncStatus: 'updated',
    );
    return _dbHelper.transaction((tx) async {
      final actor=await StoreProvider.requireManager(tx);
      final old=(await tx.query('products',where:'id=?',whereArgs:[product.id])).single;
      if (old['barcode'] != product.barcode) await RetailRepository.ensureBarcodeAvailable(tx,product.barcode,exceptId:product.id);
      final before=old['quantity'] as int;
      await BatchRepository.guardAdjustment(tx,product.id!,before,product.quantity);
      final count=await tx.update('products',updatedProduct.toDatabaseMap(),where:'id=?',whereArgs:[product.id]);
      await RetailRepository(_dbHelper).saveValuesInTransaction(tx,actor,product.id!,fields);
      if(before!=product.quantity){
        await tx.insert('inventory_movements',{'uuid':_uuid.v4(),'product_id':product.id,'movement_type':'ADJUSTMENT','quantity':product.quantity-before,'quantity_before':before,'quantity_after':product.quantity,'reason':'تعديل بطاقة المنتج','created_by':actor});
      }
      return count;
    });
  }

  Future<int> deleteProduct(int id) async {
    await StoreProvider.requireManager(await _dbHelper.database);
    return await _dbHelper.update(
      DatabaseConstants.tableProducts,
      {
        'is_active': 0,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 'updated',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateProductQuantity(int productId, int newQuantity) async {
    await RetailRepository(_dbHelper).adjustStock(productId,newQuantity,'تحديث الكمية');
    return 1;
  }

  Future<List<Map<String, dynamic>>> getAllCategories() async {
    return await _dbHelper.query(
      DatabaseConstants.tableCategories,
      where: 'is_active = 1',
      orderBy: 'name ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllSuppliers() async {
    return await _dbHelper.query(
      DatabaseConstants.tableSuppliers,
      where: 'is_active = 1',
      orderBy: 'name ASC',
    );
  }
}