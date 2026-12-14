typedef PackingOrder = ({
  int id,
  String label,
  String product,
  int productId,
  int warehouse,
  String line,
  double kg,
});
typedef PackingLayer = ({int id, int orderId, String order, double kg});
typedef PackingSpec = ({int id, int productId, String name, String kg});
typedef PackingEvent = ({
  String order,
  int orderId,
  String at,
  String actor,
  String kind,
  String reference,
  double kg,
});
typedef PackingWarehouse = ({int id, String name});

class PackingBin {
  final int id, warehouse, revision;
  final int? productId;
  final String name, code, warehouseName, product;
  final double capacity;
  final List<PackingLayer> layers;
  const PackingBin({
    required this.id,
    required this.warehouse,
    required this.revision,
    required this.productId,
    required this.name,
    required this.code,
    required this.warehouseName,
    required this.product,
    required this.capacity,
    required this.layers,
  });
  double get kg => layers.fold<double>(0, (sum, row) => sum + row.kg);
  List<PackingOrder> eligible(List<PackingOrder> orders, {int? selected}) =>
      orders
          .where(
            (o) =>
                o.warehouse == warehouse &&
                (selected == null || selected == o.id) &&
                o.kg > 0 &&
                (productId == null || productId == o.productId),
          )
          .toList();
}

typedef PackingBoard = ({
  List<PackingBin> silos,
  List<PackingSpec> specs,
  List<PackingOrder> orders,
  List<PackingWarehouse> warehouses,
  bool create,
  bool fill,
  bool draw,
});
