import 'dart:typed_data';
import '../../../core/errors/api_result.dart';
import 'entities/sales_order_detail.dart';

enum WarehouseList { intake, history, products, raw }

enum WarehouseAction { receive, rawArrive, rawLoad, rawWeigh, rawExit }

typedef WarehouseTask = ({
  int id,
  String number,
  String name,
  String source,
  String customer,
  String status,
  String vehicle,
  String driver,
  String quantity,
  String actual,
  String receipt,
  bool blocked,
  int? invoiceId,
  String package,
  SalesOrderDetail? line,
});
typedef WarehousePage = ({List<WarehouseTask> rows, bool more});
typedef WarehouseCommand = ({
  WarehouseAction action,
  int id,
  Map<String, String> fields,
  (String, Uint8List)? photo,
});

abstract interface class WarehouseRepository {
  Future<ApiResult<WarehousePage>> fetch(WarehouseList list, int page);
  Future<ApiResult<WarehouseTask>> submit(WarehouseCommand command, String key);
}

class WarehouseWorkflow {
  final WarehouseRepository repository;
  const WarehouseWorkflow(this.repository);
  Future<ApiResult<WarehousePage>> load(WarehouseList list, int page) =>
      repository.fetch(list, page);
  Future<ApiResult<WarehouseTask>> submit(
    WarehouseCommand command,
    String key,
  ) => repository.submit(command, key);
}
