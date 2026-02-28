import 'dart:convert';

import 'package:dual_role_delivery_app/data/repositories/order_seed.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/repositories/order_repository.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class OrderRepositoryImpl implements OrderRepository {
  static const _dbName = 'priority_delivery.db';
  static const _table = 'orders';

  Database? _database;
  final OrderSeedFactory _seedFactory = OrderSeedFactory();

  Future<Database> _getDb() async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final fullPath = path.join(dbPath, _dbName);
    _database = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id TEXT PRIMARY KEY,
            data TEXT NOT NULL,
            updatedAt INTEGER NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  @override
  Future<List<Order>> getOrders() async {
    final db = await _getDb();
    final rows = await db.query(_table);
    if (rows.isEmpty) {
      final seeded = _seedFactory.createSeedOrders();
      await saveOrders(seeded);
      return seeded;
    }
    return rows
        .map((row) => Order.fromJson(json.decode(row['data'] as String)))
        .toList();
  }

  @override
  Future<void> saveOrders(List<Order> orders) async {
    final db = await _getDb();
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final order in orders) {
      batch.insert(
        _table,
        {
          'id': order.id,
          'data': json.encode(order.toJson()),
          'updatedAt': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> updateOrder(Order order) async {
    final db = await _getDb();
    await db.update(
      _table,
      {
        'data': json.encode(order.toJson()),
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [order.id],
    );
  }
}
