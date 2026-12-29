class Permissions {
  const Permissions._();

  // Raw Materials
  static const viewReceivedRawMaterial = 'erpsystem.view_receivedrawmaterial';
  static const viewInventoryRawMaterial = 'erpsystem.view_inventoryrawmaterial';
  static const addInventoryRawMaterial = 'erpsystem.add_inventoryrawmaterial';
  static const releaseVehicleReceivedRawMaterial =
      'erpsystem.release_vehicle_receivedrawmaterial';
  static const recordWeightReceivedRawMaterial =
      'erpsystem.record_weight_receivedrawmaterial';

  // Quality
  static const changePackingSilo = 'erpsystem.change_packingsilo';
  static const printInspectionReport = 'erpsystem.print_inspection_report';
  static const viewProductQualityDecision =
      'erpsystem.view_productqualitydecision';
  static const addLabSampleOfProduct = 'erpsystem.add_labsampleofproduct';
  static const changeLabSampleOfProduct = 'erpsystem.change_labsampleofproduct';
  static const changeLabResultProduct = 'erpsystem.change_labresultproduct';
  static const changePhysicalLabResultProduct = 'erpsystem.change_physicallabresultproduct';
  static const addLabResultProduct = 'erpsystem.add_labresultproduct';
  static const addPhysicalLabResultProduct =
      'erpsystem.add_physicallabresultproduct';
  static const quarantineFinishedGoodsBatch =
      'erpsystem.quarantine_finishedgoodsbatch';
  static const decideProductQuality = 'erpsystem.decide_product_quality';

  // Production
  static const viewProductionOrder = 'erpsystem.view_productionorder';
  static const viewProductionSilo = 'erpsystem.view_productionsilo';
  static const addProductionSilo = 'erpsystem.add_productionsilo';
  static const viewSiloMovement = 'erpsystem.view_productionsilomovement';
  static const transferProductionSilo = 'erpsystem.transfer_productionsilo';
  static const returnProductionSilo = 'erpsystem.return_material_productionsilo';
  static const fillProductionSilo = 'erpsystem.record_material_delivery_productionorder';
  static const consumeProductionSilo = 'erpsystem.consume_materials_productionorder';
  static const addProductionOrder = 'erpsystem.add_productionorder';

  // Purchases
  static const viewPurchaseOrder = 'erpsystem.view_purchaseorder';
  static const addPurchaseOrder = 'erpsystem.add_purchaseorder';
  static const changePurchaseOrder = 'erpsystem.change_purchaseorder';
  static const deletePurchaseOrder = 'erpsystem.delete_purchaseorder';
  static const closePurchaseOrder = 'erpsystem.close_purchaseorder';
  static const reopenPurchaseOrder = 'erpsystem.reopen_purchaseorder';
  static const viewPurchaseOrderDetail = 'erpsystem.view_purchaseorderdetail';
  static const addPurchaseOrderDetail = 'erpsystem.add_purchaseorderdetail';
  static const changePurchaseOrderDetail =
      'erpsystem.change_purchaseorderdetail';
  static const deletePurchaseOrderDetail =
      'erpsystem.delete_purchaseorderdetail';

  // Sales
  static const viewSalesOrder = 'erpsystem.view_salesorder';
  static const completeRawMaterialSale = 'erpsystem.complete_rawmaterial_sale';
  static const addSalesOrder = 'erpsystem.add_salesorder';
  static const changeSalesOrder = 'erpsystem.change_salesorder';
  static const deleteSalesOrder = 'erpsystem.delete_salesorder';
  static const addSalesOrderDetail = 'erpsystem.add_salesorderdetail';
  static const changeSalesOrderDetail = 'erpsystem.change_salesorderdetail';
  static const deleteSalesOrderDetail = 'erpsystem.delete_salesorderdetail';
  static const viewPurchaseInvoice = 'erpsystem.view_purchaseinvoice';
  static const addPurchaseInvoice = 'erpsystem.add_purchaseinvoice';
  static const postPurchaseInvoice = 'erpsystem.post_purchaseinvoice';
  static const viewSalesInvoice = 'erpsystem.view_salesinvoice';
  static const addSalesInvoice = 'erpsystem.add_salesinvoice';
  static const changeSalesInvoice = 'erpsystem.change_salesinvoice';
  static const addPayment = 'erpsystem.add_payment';
  static const postPayment = 'erpsystem.post_payment';
  static const postSalesInvoice = 'erpsystem.post_salesinvoice';

  // Products
  static const viewProduct = 'erpsystem.view_product';
  static const addProduct = 'erpsystem.add_product';
  static const changeProduct = 'erpsystem.change_product';
  static const deleteProduct = 'erpsystem.delete_product';
  static const addProductPackageSpec = 'erpsystem.add_productpackagespec';
  static const changeProductPackageSpec = 'erpsystem.change_productpackagespec';

  // Formulas
  static const viewFormula = 'erpsystem.view_formula';
  static const addFormula = 'erpsystem.add_formula';
  static const changeFormula = 'erpsystem.change_formula';
  static const approveFormula = 'erpsystem.approve_formula';
  static const newVersionFormula = 'erpsystem.new_version_formula';
  static const setDefaultFormula = 'erpsystem.set_default_formula';
}
