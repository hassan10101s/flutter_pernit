class UserGroups {
  const UserGroups._();

  // System
  static const systemAdmin = 'System Admin';
  static const auditor = 'Auditor';
  static const standardUser = 'Standard User';
  static const nutritionist = 'Nutritionist';

  // Sales
  static const salesManager = 'Sales Manager';
  static const salesOperator = 'Sales Operator';
  static const salesViewer = 'Sales Viewer';

  // Purchases
  static const purchasesManager = 'Purchases Manager';
  static const purchasesOperator = 'Purchases Operator';
  static const purchasesViewer = 'Purchases Viewer';

  // Inventory
  static const inventoryManager = 'Inventory Manager';
  static const inventoryOperator = 'Inventory Operator';
  static const inventoryViewer = 'Inventory Viewer';

  // Quality
  static const qualityManager = 'Quality Manager';
  static const qualityOperator = 'Quality Operator';
  static const qualityViewer = 'Quality Viewer';

  // Production
  static const productionManager = 'Production Manager';
  static const productionOperator = 'Production Operator';
  static const productionViewer = 'Production Viewer';

  // Accounting
  static const accountingManager = 'Accounting Manager';
  static const accountingOperator = 'Accounting Operator';
  static const accountingViewer = 'Accounting Viewer';

  // Convenience lists
  static const inventoryRoles = [
    inventoryManager,
    inventoryOperator,
    inventoryViewer,
  ];
  static const salesRoles = [
    salesManager,
    salesOperator,
    salesViewer,
  ];
  static const purchasesRoles = [
    purchasesManager,
    purchasesOperator,
    purchasesViewer,
  ];
  static const qualityRoles = [
    qualityManager,
    qualityOperator,
    qualityViewer,
  ];
  static const productionRoles = [
    productionManager,
    productionOperator,
    productionViewer,
  ];
  static const accountingRoles = [
    accountingManager,
    accountingOperator,
    accountingViewer,
  ];
  static const commercialRoles = [
    ...salesRoles,
    ...purchasesRoles,
    ...accountingRoles,
  ];
}
