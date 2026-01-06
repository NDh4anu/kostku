import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    
    // Web platform does not support SQLite
    if (kIsWeb) {
      throw UnsupportedError(
        'SQLite is not supported on web. Use alternative storage like shared_preferences or IndexedDB.'
      );
    }
    
    _database = await _initDB('kostku.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE tenants ADD COLUMN check_out_latitude REAL
      ''');
      await db.execute('''
        ALTER TABLE tenants ADD COLUMN check_out_longitude REAL
      ''');
      await db.execute('''
        ALTER TABLE tenants ADD COLUMN check_out_address TEXT
      ''');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';
    const textTypeNullable = 'TEXT';

    // Rooms Table
    await db.execute('''
      CREATE TABLE rooms (
        id $idType,
        number $textType,
        type $textType,
        price $realType,
        status $textType,
        facilities $textTypeNullable,
        photo_url $textTypeNullable,
        created_at $textType,
        updated_at $textType
      )
    ''');

    // Tenants Table
    await db.execute('''
      CREATE TABLE tenants (
        id $idType,
        name $textType,
        phone $textType,
        email $textTypeNullable,
        room_id $integerType,
        check_in_date $textType,
        check_out_date $textTypeNullable,
        check_out_latitude REAL,
        check_out_longitude REAL,
        check_out_address $textTypeNullable,
        ktp_photo $textTypeNullable,
        profile_photo $textTypeNullable,
        emergency_contact $textTypeNullable,
        emergency_contact_name $textTypeNullable,
        contract_end_date $textTypeNullable,
        created_at $textType,
        updated_at $textType,
        FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE CASCADE
      )
    ''');

    // Payments Table
    await db.execute('''
      CREATE TABLE payments (
        id $idType,
        tenant_id $integerType,
        month $textType,
        amount $realType,
        paid_date $textTypeNullable,
        status $textType,
        receipt_photo $textTypeNullable,
        notes $textTypeNullable,
        created_at $textType,
        updated_at $textType,
        FOREIGN KEY (tenant_id) REFERENCES tenants (id) ON DELETE CASCADE
      )
    ''');

    // Inspections Table
    await db.execute('''
      CREATE TABLE inspections (
        id $idType,
        room_id $integerType,
        date $textType,
        condition_notes $textType,
        photo_url $textTypeNullable,
        inspector_name $textTypeNullable,
        created_at $textType,
        updated_at $textType,
        FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE CASCADE
      )
    ''');

    // Monthly Stats Table
    await db.execute('''
      CREATE TABLE monthly_stats (
        id $idType,
        month $textType,
        year $integerType,
        occupancy_rate $realType,
        total_revenue $realType,
        payment_collection_rate $realType,
        total_rooms $integerType,
        occupied_rooms $integerType,
        created_at $textType,
        updated_at $textType
      )
    ''');

    // Settings Table for app configuration
    await db.execute('''
      CREATE TABLE settings (
        id $idType,
        key $textType UNIQUE,
        value $textType,
        created_at $textType,
        updated_at $textType
      )
    ''');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
