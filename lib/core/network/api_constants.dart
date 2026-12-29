class ApiConstants {
  const ApiConstants._();

  static const erpBasePath = '/v1/erp/';

  static const login = '/v1/login_u/';
  static const dashboard = '/v1/command-center/api/mobile/';
  static const logout = '/v1/auth/api/logout/';
  static const tokenRefresh = '/v1/token/refresh/';
  static const tokenVerify = '/v1/token/verify/';
  static const purchaseOrders = '${erpBasePath}purchase-orders/';
  static const purchaseOrderDetails = '${erpBasePath}purchase-order-details/';
  static const rawMaterials = '${erpBasePath}raw-materials/';
  static const products = '${erpBasePath}products/';
  static const productCategories = '${erpBasePath}category-products/';
  static const receivedRawMaterials = '${erpBasePath}received-raw-materials/';
  static const rawMaterialInventory = '${erpBasePath}inventory-raw-materials/';
  static const rawMaterialStorageSilos =
      '${erpBasePath}raw-material-storage-silos/';
  static const productInventory = '${erpBasePath}inventory-products/';
  static const rawMaterialInventoryMovements =
      '${erpBasePath}inventory-movement-raw-materials/';
  static const productInventoryMovements =
      '${erpBasePath}inventory-movement-products/';
  static const warehouses = '${erpBasePath}warehouses/';
  static const allDrivers = '${erpBasePath}all-drivers/';
  static const rawMaterialLabSamples =
      '${erpBasePath}lab-samples-of-received-raw-materials/';
  static const productQualityDecisions =
      '${erpBasePath}product-quality-decisions/';
  static const productQualityDecisionLines =
      '${erpBasePath}product-quality-decision-lines/';
  static const productionLabSamples =
      '${erpBasePath}lab-samples-of-production/';
  static const productionLabResults = '${erpBasePath}lab-results-production/';
  static const productPhysicalLabResults =
      '${erpBasePath}physical-lab-results-products/';
  static const productionAnalysisParameters =
      '${erpBasePath}analysis-parameters-production/';
  static const productPhysicalAnalysisParameters =
      '${erpBasePath}physical-lab-analysis-products/';
  static const packingSilos = '${erpBasePath}packing-silos/';
  static const productionOrders = '${erpBasePath}production-orders/';
  static const productionLines = '${erpBasePath}production-lines/';
  static const finishedGoodsBatches = '${erpBasePath}finished-goods-batches/';
  static const productPackageSpecs = '${erpBasePath}product-package-specs/';
  static const salesOrders = '${erpBasePath}sales-orders/';
  static const salesOrderDetails = '${erpBasePath}sales-order-details/';
  static const suppliers = '${erpBasePath}suppliers/';
  static const customers = '${erpBasePath}customers/';
  static const formulas = '${erpBasePath}formulas/';
  static const units = '${erpBasePath}units/';
  static const sopsLab = '${erpBasePath}sops-lab/';
  static const sopDetailsLab = '${erpBasePath}sop-details-lab/';
  static const rawMaterialCategories = '${erpBasePath}category-raw-materials/';
  static const productionRules = '${erpBasePath}production-rules/';
  static const parameterLabs = '${erpBasePath}parameter-labs/';
  static const physicalLabs = '${erpBasePath}physical-labs/';
  static const analysisParametersRawMaterials =
      '${erpBasePath}analysis-parameters-raw-materials/';
  static const referenceMethods = '${erpBasePath}reference-methods/';
  static const predictiveResults = '${erpBasePath}predictive-results/';
  static const payments = '${erpBasePath}payments/';
  static const purchaseInvoices = '${erpBasePath}purchase-invoices/';
  static const salesInvoices = '${erpBasePath}sales-invoices/';
  static const externalSalesInvoice = '${salesInvoices}record-external/';
  static const externalPurchaseInvoice = '${purchaseInvoices}record-external/';
  static const purchaseInvoicePendingReceipts = '${purchaseInvoices}pending-receipts/';
  static const purchaseInvoiceConfirmReceipt = '${purchaseInvoices}confirm-receipt/';
  static const warehouseOps = '${erpBasePath}warehouse-operations/';
  static const rawMaterialSales = '${erpBasePath}raw-material-sales/';
  static const rawMaterialQualityChecks =
      '${erpBasePath}quality-checks-raw-materials/';
  static const rawMaterialLabResults =
      '${erpBasePath}lab-results-raw-materials/';
  static const rawMaterialPhysicalLabResults =
      '${erpBasePath}physical-lab-results-raw-materials/';
  static const productionReturns = '${erpBasePath}production-returns/';
  static const reworkLots = '${erpBasePath}rework-lots/';
  static const wasteLots = '${erpBasePath}waste-lots/';
  static const productionSilos = '${erpBasePath}production-silos/';

  static String formulaAction(int id, String action) {
    return '$formulas$id/$action/';
  }

  static String productionOrderReserveMaterials(int id) {
    return '$productionOrders$id/reserve-materials/';
  }

  static String productionOrderReceiveFinishedBatch(int id) {
    return '$productionOrders$id/receive-finished-batch/';
  }

  static String productionOrderWorkflow(int id) {
    return '$productionOrders$id/workflow/';
  }

  static String productionOrderEligibleMaterialSources(int id) {
    return '$productionOrders$id/eligible-material-sources/';
  }

  static String productionOrderMaterialDeliveries(int id) {
    return '$productionOrders$id/material-deliveries/';
  }

  static String productionOrderMaterialConsumptions(int id) {
    return '$productionOrders$id/material-consumptions/';
  }

  static String productionOrderReverseConsumption(
    int orderId,
    int consumptionId,
  ) {
    return '$productionOrders$orderId/material-consumptions/'
        '$consumptionId/reverse/';
  }

  static String productionOrderQualityDecisionWorkspace(int id) {
    return '$productionOrders$id/quality-decision-workspace/';
  }

  static String productionOrderAction(int id, String action) {
    return '$productionOrders$id/$action/';
  }

  static String purchaseOrderAction(int id, String action) {
    return '$purchaseOrders$id/$action/';
  }

  static String rawMaterialAnalysisWorkspace(int sampleId) {
    return '$rawMaterialLabSamples$sampleId/analysis-workspace/';
  }

  static String receivedRawMaterialAction(int batchId, String action) {
    return '$receivedRawMaterials$batchId/$action/';
  }

  static String salesInvoice(int invoiceId) {
    return '$salesInvoices$invoiceId/';
  }

  static String salesInvoiceAction(int invoiceId, String action) {
    return '$salesInvoices$invoiceId/$action/';
  }

  static const addProductStock = '${erpBasePath}inventory-products/add-stock/';

  // Notifications
  static const notifications = '${erpBasePath}notifications/';
  static const notificationsUnreadCount =
      '${erpBasePath}notifications/unread_count/';
  static const notificationsMarkAllRead =
      '${erpBasePath}notifications/mark_all_read/';

  // Push device registration
  static const notificationDevices = '${erpBasePath}notification-devices/';
  static const notificationDevicesUnregister =
      '${erpBasePath}notification-devices/unregister/';

  static String notificationMarkRead(int id) {
    return '$notifications$id/mark_read/';
  }

  // Production Silos
  static String productionSiloMovements(int id) {
    return '$productionSilos$id/movements/';
  }

  static String productionSiloStockLayers(int id) {
    return '$productionSilos$id/stock-layers/';
  }

  static String productionSiloLoadSources(int id) => '$productionSilos$id/load-sources/';

  static String productionSiloLoadMaterial(int id) => '$productionSilos$id/load-material/';

  static String productionMaterialAvailability(int orderId) => '$productionOrders$orderId/material-availability/';

  static String productionSiloReturnToWarehouse(int id) {
    return '$productionSilos$id/return-to-warehouse/';
  }

  static String productionSiloTransfer(int id) {
    return '$productionSilos$id/transfer/';
  }

  static String productionSiloAdjustStock(int id) {
    return '$productionSilos$id/adjust-stock/';
  }
}
