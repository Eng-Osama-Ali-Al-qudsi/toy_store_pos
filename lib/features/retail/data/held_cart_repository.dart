import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/rbac/permission.dart';
import '../domain/retail_rules.dart';
import 'retail_repository.dart';

/// A suspended cart is not a sale, reservation, payment or inventory movement.
class HeldCartRepository {
  final db=DatabaseHelper.instance;
  Future<String> save({String? id,required String label,required List<Map<String,Object?>> lines}) async => db.transaction((tx) async {
    final actor=await RetailRepository.require(tx,Permission.createSale);
    if(lines.isEmpty||lines.length>1000||label.trim().isEmpty||label.length>100)throw ArgumentError('بيانات السلة غير صالحة');
    final seen=<int>{};
    for(final line in lines){
      final product=line['product_id'] as int, quantity=line['quantity'] as int, price=line['price_minor'] as int;
      if(!seen.add(product))throw ArgumentError('منتج مكرر');
      RetailRules.lineMinor(price,quantity);
      if((await tx.query('products',where:'id=? AND is_active=1',whereArgs:[product])).isEmpty)throw StateError('منتج غير متاح');
    }
    final data={'label':label.trim(),'payload':jsonEncode(lines)};
    if(id!=null){
      if(await tx.update('retail_held_carts',data,where:'id=? AND user_id=?',whereArgs:[id,actor])!=1)throw StateError('السلة غير متاحة');
      return id;
    }
    final newId=const Uuid().v4();
    await tx.insert('retail_held_carts',{'id':newId,'user_id':actor,...data,'created_at':DateTime.now().toIso8601String()});
    return newId;
  });
  Future<List<Map<String,Object?>>> list() async => db.transaction((tx) async {
    final actor=await RetailRepository.require(tx,Permission.createSale);
    return tx.query('retail_held_carts',where:'user_id=?',whereArgs:[actor],orderBy:'created_at DESC');
  });
  Future<void> discard(String id) async => db.transaction((tx) async {
    final actor=await RetailRepository.require(tx,Permission.createSale);
    await tx.delete('retail_held_carts',where:'id=? AND user_id=?',whereArgs:[id,actor]);
  });
}
