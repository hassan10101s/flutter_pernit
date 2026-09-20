# Pernit ERP Backend and Flutter Integration Plan

## Document Status

- Status: Planning only
- Rule: No application-code edits are authorized until this document is reviewed and accepted.
- Backend project: `C:\Users\hassa\PycharmProjects\pernitapi`
- Flutter project: `C:\Users\hassa\PycharmProjects\flutter_pernit`
- Backend API prefix: `/v1/erp/`
- Primary goal: complete and stabilize the production workflow and production-quality sampling while preserving the proven raw-material receiving workflow.

## 1. Executive Summary

The raw-material receiving workflow is currently the most mature operational flow. It already expresses the required business sequence:

1. Select an open purchase-order line.
2. Register vehicle arrival and supplier-declared quantity.
3. Take a raw-material sample.
4. Record laboratory results.
5. Issue a quality decision.
6. Record the receiving warehouse and supplier lot.
7. Record the measured weight and scale evidence.
8. Post the accepted measured quantity to raw-material inventory.
9. Release the vehicle.

The production area is less consistent because the backend exposes both a newer workflow API and older CRUD-oriented APIs, while Flutter also contains both old and new production data sources. The most important confirmed integration problems are:

- Flutter production order creation models do not consistently expose or send `output_mode`.
- Flutter still contains legacy production-order payloads using fields such as `product_name`, `total_tons`, and `warehouse_finished_goods`, while the current workflow API uses `product`, `planned_quantity`, `planned_unit`, and `warehouse`.
- Flutter production finished-goods receiving sends bulk-style fields to the workflow endpoint `receive-finished-batch`, while the workflow endpoint requires `package_spec` and `bag_count` for packed output.
- Flutter production-quality screens support sample creation, results, and basic completion, but do not yet provide a complete batch-level quality-decision workspace with batch lines, dispositions, and revisions.
- Flutter determines that an order no longer needs a sample merely because any sample exists. The backend supports multiple samples and requires a completed sample with results for a quality decision.
- Flutter exposes manual raw-material and product inventory movement creation. These endpoints can bypass the controlled operational workflows and must be restricted or made administrative-only.
- Flutter production has no meaningful test coverage according to its project instructions, while raw-material receiving has substantially stronger coverage.

The implementation will therefore proceed in this order:

1. Protect and freeze the raw-material receiving contract.
2. Define one canonical production API contract.
3. Align backend serializers and validation with that contract.
4. Align Flutter models, remote data sources, use cases, Cubits, and screens.
5. Complete production sampling and product quality decisions.
6. Correct finished-goods receiving for bulk versus packed output.
7. Add backend and Flutter tests.
8. Regenerate and synchronize API documentation.
9. Deprecate legacy write paths only after usage and compatibility checks.

## 2. Scope

### Included

- Raw-material receiving contract verification and protection.
- Production order creation and workflow alignment.
- Formula and production-workflow API alignment.
- Production material reservation, delivery, silo loading, and consumption integration.
- Production runtime actions: start, stop, resume, cancel, abort, and complete.
- Finished-goods receipt for packed and bulk output modes.
- Production sample creation, laboratory results, sample completion, and invalidation.
- Product quality decision workspace, batch lines, dispositions, and revisions.
- Flutter production repositories, data sources, domain entities, use cases, Cubits, and screens.
- Backend OpenAPI documentation and Flutter API contract documentation.
- Markdown implementation documentation inside the backend project.
- Focused and regression tests.

### Excluded from the first implementation cycle

- Destructive deletion of historical models, migrations, or data.
- Full database redesign.
- Removal of all legacy endpoints before usage is measured.
- Changing the operational meaning of raw-material receiving.
- Mixing finished-goods receiving with customer loading discrepancies.
- Adding offline persistence or new local database infrastructure.
- Replacing the existing Flutter architecture.
- Redesigning unrelated accounting, Odoo, dashboard, or authentication workflows.

## 3. Architectural Principles

### 3.1 One owner for each business decision

- `ReceivingService` owns raw-material receipt posting.
- `QualityService` owns raw-material laboratory and QC decisions.
- `ProductionOrderWorkflowService` owns production-order lifecycle decisions.
- `MaterialReservationService` owns workflow reservations.
- `MaterialDeliveryService` owns transfer from approved material sources into silos.
- `ProductionMaterialConsumptionService` owns material consumption and reversals.
- `FinishedBatchReceiptService` owns packed finished-batch receipt.
- `FinishedGoodsService` owns the separate bulk finished-goods flow until the bulk workflow is fully normalized.
- `ProductQualityDecisionService` owns product-batch quality decisions.
- `ProductDispositionService` owns accepted, rework, repack, waste, and hold dispositions.
- `LoadingService` owns sales loading, scale weight, and completion.
- `DiscrepancyService` owns loading discrepancy resolution.

### 3.2 Inventory movements are the operational record

Inventory quantities must not be changed by arbitrary frontend CRUD operations during normal operations. A controlled service must create a movement with:

- movement type
- quantity
- reference type
- reference id
- authenticated actor
- audit event

Direct inventory corrections may exist only as an explicitly privileged administrative correction process with a reason and audit record.

### 3.3 Bulk and packed output are different workflows

- Bulk output is quantity-based and does not use bag-level batch classification in the same way.
- Packed output is bag-based, creates `FinishedGoodsBatch`, and requires package specification and bag count.
- The frontend must select and display `output_mode` at production-order creation.
- The frontend must call the matching finished-goods receipt operation.

### 3.4 Product quality and loading discrepancy are separate decisions

- Product quality decides whether the finished batch is acceptable for sale or requires disposition.
- Loading discrepancy decides whether a customer loading weight differs from the planned weight.
- A loading weight difference must not automatically quarantine a finished batch.
- A batch is quarantined only after a quality decision identifies a packing or product issue.

### 3.5 Server workflow state controls frontend actions

Flutter should not duplicate complicated backend state rules. The backend workflow response should provide:

- current state
- completed steps
- available actions
- permission required
- blockers
- relevant quantities
- related records

Flutter should render and invoke actions based on this contract.

## 4. Confirmed Current Raw-Material Receiving Flow

### 4.1 Arrival creation

Backend service:

- `pernitapi/erpsystem/services/receiving_service.py`
- `ReceivingService.create_raw_material_receipt`

Backend endpoint:

- `POST /v1/erp/received-raw-materials/`

Flutter source:

- `flutter_pernit/lib/features/raw_material_entry/data/datasources/raw_material_entry_remote_data_source.dart`
- `createEntry`

Request fields:

- `purchase_order_line`
- `vehicle_no`
- `driver_name`
- `quantity_from_supplier`
- `handling_mode`

The backend derives raw material, supplier, and purchase unit from the purchase-order line. The frontend must not send independent raw-material or supplier ids for this operation.

Expected initial state:

- `status = arrived`
- `is_sampled = false`
- `is_lab_done = false`
- `is_qc_done = false`
- `is_in_stock = false`
- `vehicle_exited_at = null`

No inventory movement is created at arrival.

### 4.2 Sampling

Canonical endpoint:

- `POST /v1/erp/lab-samples-of-received-raw-materials/`

Request:

```json
{
  "received_raw_material": 123
}
```

Current concern:

- The backend also exposes `mark-sampled`, but that operation can mark the receipt without returning or creating the complete sample record expected by the laboratory screens.

Planned decision:

- The sample creation endpoint becomes the canonical operational path.
- `mark-sampled` remains a compatibility endpoint temporarily or is removed from the operational frontend after reference checks.
- A single request must not create duplicate active samples unintentionally.

### 4.3 Laboratory workspace

Endpoint:

- `GET /v1/erp/lab-samples-of-received-raw-materials/{sample_id}/analysis-workspace/`
- `POST /v1/erp/lab-samples-of-received-raw-materials/{sample_id}/analysis-workspace/`

The workspace returns the analysis parameters relevant to the received raw material. Submission contains:

```json
{
  "chemical_results": [
    {"parameter": 10, "value": "12.5"}
  ],
  "physical_results": [
    {"physical_parameter": 20, "value": "acceptable"}
  ]
}
```

The backend must continue to verify:

- parameters belong to the raw material
- duplicate parameters are rejected
- the sample is still editable
- the batch has not moved to QC or inventory
- results are saved atomically
- all required sample completion rules are respected

### 4.4 Raw-material quality decision

Canonical endpoint:

- `POST /v1/erp/received-raw-materials/{batch_id}/create-quality-check/`

The status vocabulary must be made consistent between:

- `QualityCheckRawMaterial.STATUS_CHOICES`
- `QualityService`
- serializer validation
- OpenAPI
- Flutter enums and localization

No unknown status may be accepted silently.

The decision must happen before storage and weighing.

### 4.5 Storage and supplier lot

Endpoint:

- `POST /v1/erp/received-raw-materials/{batch_id}/record-storage/`

Request:

```json
{
  "warehouse": 7,
  "supplier_lot_no": "SUP-LOT-2026-001",
  "expiry_date": "2027-09-20"
}
```

This operation identifies physical storage and lot metadata. It does not post inventory.

### 4.6 Actual weight and inventory posting

Endpoint:

- `POST /v1/erp/received-raw-materials/{batch_id}/record-weight/`

Multipart fields:

- `quantity`
- `unit`
- `measured_image`

The backend must define the unit contract precisely:

- `quantity_from_supplier`, `measured_quantity`, and `available_quantity` use the purchase-order line unit.
- `quantity_from_supplier_kg` and `measured_quantity_kg` always use kilograms.
- The submitted scale unit is converted to kilograms first.
- Kilograms are converted to the purchase-order unit for stored purchase-unit fields.
- Missing or invalid conversion factors are rejected.
- The measured amount is compared to the supplier quantity using an explicit configured tolerance.

The successful transaction must atomically:

1. Save the measurement and evidence.
2. Set accepted and available quantity.
3. Create one `InventoryMovementRawMaterial` input movement.
4. Increase inventory through the movement model.
5. Set `is_in_stock = true`.

A failure must roll back all of these changes.

### 4.7 Vehicle release

Endpoint:

- `POST /v1/erp/received-raw-materials/{batch_id}/release-vehicle/`

Release is allowed only when:

- QC is accepted.
- Warehouse is recorded.
- Supplier lot exists.
- Weight exists.
- Weight evidence exists.
- Inventory posting succeeded.

The existing strict receiving tests already cover the essential sequence and must remain green.

## 5. Raw-Material Frontend Changes

The raw-material frontend is not to be redesigned. It will receive only contract-hardening changes:

1. Keep the current workflow screens and endpoint sequence.
2. Display server-provided workflow blockers and available actions.
3. Treat the server workflow as authoritative.
4. Remove or hide manual raw-material movement creation from normal receiving screens.
5. Show manual stock correction only to explicitly authorized users if retained.
6. Display units with labels so kg and ton cannot be confused.
7. Handle HTTP 409 as a workflow blocker rather than a generic network error.
8. Add tests for payload shape and state transitions.

## 6. Canonical Production Backend Contract

### 6.1 Formula workflow

Canonical endpoints:

- `POST /v1/erp/formulas/`
- `PUT /v1/erp/formulas/{id}/`
- `POST /v1/erp/formulas/{id}/approve/`
- `POST /v1/erp/formulas/{id}/new-version/`
- `POST /v1/erp/formulas/{id}/set-default/`

A formula is created with its complete ingredient list. The sum of percentages must equal exactly 100%.

Legacy `formulas-crud` remains for compatibility and historical reads only until migrated.

### 6.2 Production order creation

Canonical endpoint:

- `POST /v1/erp/production-orders/`

Canonical request:

```json
{
  "product": 10,
  "formula": 20,
  "planned_quantity": "10000",
  "planned_unit": "kg",
  "output_mode": "packed",
  "production_line": 3,
  "warehouse": 7,
  "scheduled_start": "2026-09-20T08:00:00Z",
  "source_sales_order": 55,
  "notes": "Optional note"
}
```

The backend converts `planned_quantity` and `planned_unit` into `planned_quantity_kg` and creates formula phases and material requirements atomically.

Validation must include:

- approved formula
- formula product matches selected product
- valid mass unit
- positive quantity
- valid production line
- finished-goods warehouse
- valid output mode
- valid optional sales-order relationship

### 6.3 Production order workflow

Canonical endpoints:

- `GET /v1/erp/production-orders/{id}/`
- `GET /v1/erp/production-orders/{id}/workflow/`
- `GET /v1/erp/production-orders/{id}/timeline/`
- `GET /v1/erp/production-orders/{id}/eligible-material-sources/`
- `POST /v1/erp/production-orders/{id}/reserve-materials/`
- `POST /v1/erp/production-orders/{id}/material-deliveries/`
- `POST /v1/erp/production-orders/{id}/material-consumptions/`
- `POST /v1/erp/production-orders/{id}/material-consumptions/{consumption_id}/reverse/`
- `POST /v1/erp/production-orders/{id}/start-production/`
- `POST /v1/erp/production-orders/{id}/stop-production/`
- `POST /v1/erp/production-orders/{id}/resume-production/`
- `POST /v1/erp/production-orders/{id}/receive-finished-batch/`
- `POST /v1/erp/production-orders/{id}/complete/`
- `POST /v1/erp/production-orders/{id}/cancel/`
- `POST /v1/erp/production-orders/{id}/abort/`

Flutter must use this set for new operations.

### 6.4 Material reservation

The frontend must first load eligible sources for a material requirement. The response may contain:

- packaged received-material batches
- bulk warehouse FIFO sources
- rework lots

The frontend must select the correct source type and send only the fields applicable to that type.

The backend must not permit:

- source/material mismatch
- reservation over-commitment
- bulk source through packaged reservation
- inactive or non-approved source
- delivery against another order or requirement

### 6.5 Material delivery to silo

The delivery request must identify exactly one source:

- reservation
- received raw material batch
- rework lot
- bulk source warehouse

The request must include:

- material requirement
- silo
- entered quantity and unit
- source-specific fields
- weight evidence for packaged/rework delivery
- reason or notes where required

The backend creates silo layers and movement records atomically.

### 6.6 Material consumption

The frontend must record consumption only while the order is running. The backend validates:

- order state
- requirement ownership
- silo line ownership
- silo material identity
- available silo layers
- total consumption tolerance
- per-component variance

Consumption allocations must remain traceable to silo layers and source receipts.

### 6.7 Runtime actions

The frontend must use the workflow response to display:

- start
- stop
- resume
- change formula
- complete
- cancel
- abort

Each action must handle server-side 409 blockers visibly.

## 7. Finished-Goods Receipt Contract

### 7.1 Packed output

For `output_mode = packed`, the canonical endpoint is:

- `POST /v1/erp/production-orders/{id}/receive-finished-batch/`

Request:

```json
{
  "package_spec": 30,
  "bag_count": 400
}
```

The backend calculates nominal weight, creates `FinishedGoodsBatch`, adds product inventory to quality hold, and leaves the batch unavailable until product quality classification.

### 7.2 Bulk output

Bulk output must use the dedicated bulk operation and quantity fields. It must not be sent to the packed batch endpoint.

The frontend must select the endpoint based on the immutable production-order `output_mode`.

### 7.3 No automatic loading discrepancy at receipt

Finished-goods receipt is an internal production-to-finished-goods inventory event. Customer loading discrepancy belongs to `LoadingReceipt` and occurs later when product is loaded for a sales order.

## 8. Production Sampling Contract

### 8.1 Sample creation

Endpoint:

- `POST /v1/erp/lab-samples-of-production/`

Request:

```json
{
  "production_order": 123
}
```

The server generates the sample number and actor/time fields.

### 8.2 Sample states

- `pending`: sample exists and accepts results.
- `completed`: results exist and sample can support a quality decision.
- `invalidated`: the sample itself is unusable and cannot support a decision.

### 8.3 Results

Chemical results:

- `POST /v1/erp/lab-results-production/`

Physical results:

- `POST /v1/erp/physical-lab-results-products/`

Bulk operations may be used where appropriate, but the server must validate parameter/product ownership and sample editability.

### 8.4 Sample completion

Endpoint:

- `POST /v1/erp/lab-samples-of-production/{id}/complete/`

No request field is required. At least one valid result must exist.

### 8.5 Sample invalidation

Endpoint:

- `POST /v1/erp/lab-samples-of-production/{id}/invalidate/`

Request:

```json
{
  "reason": "Sample container was damaged."
}
```

Invalidation is only for an unusable existing sample. It is not a required reason for normal sampling.

## 9. Product Quality Decision Contract

### 9.1 Workspace

Endpoint:

- `GET /v1/erp/production-orders/{id}/quality-decision-workspace/`

The workspace must expose:

- production order
- finished batches with quality-hold quantities
- completed and pending samples
- chemical and physical results
- existing decisions and revisions
- sales-lock status
- blockers

### 9.2 Create decision

Endpoint:

- `POST /v1/erp/product-quality-decisions/`

Request shape:

```json
{
  "production_order": 123,
  "overall_decision": "partial_rejected",
  "comments": "Quality review completed.",
  "batch_lines": [
    {
      "batch_id": 456,
      "line_decision": "partial_rejected",
      "affected_remaining_bags": 100,
      "accepted_bags": 90,
      "rejected_bags": 10,
      "rejection_reason": "Packaging damage",
      "disposition": "repack"
    }
  ],
  "excluded_pending_samples": []
}
```

Validation must enforce bag-count consistency and required rejection reasons.

### 9.3 Decision revisions

A revision must include:

- decision id
- current decision version
- affected batch lines
- comments
- optional excluded pending samples with reasons

A revision is blocked when sales loading has locked the relevant batch allocations.

### 9.4 Dispositions

The Flutter UI must support and explain:

- accepted
- rework
- repack
- waste sale
- hold

A disposition must affect inventory and batch quantities through the backend service, not through direct frontend updates.

## 10. Flutter Changes

### 10.1 Production domain

Update the Flutter production domain entities to include:

- `outputMode`
- workflow action metadata
- quality-hold batch summaries
- production sample state
- sample result state
- quality decision workspace state
- decision revision state
- blockers and permission information

### 10.2 Production order data source

Make `production_workflow_remote_data_source.dart` the only write-capable production-order data source for new operations.

The old `production_order_remote_data_source.dart` must either:

- become read-only, or
- delegate to the workflow data source, or
- be marked deprecated and removed after references are migrated.

The Flutter order creation payload must send:

- `product`
- `formula`
- `planned_quantity`
- `planned_unit`
- `output_mode`
- `production_line`
- `warehouse`
- optional `scheduled_start`
- optional `source_sales_order`
- optional `notes`

### 10.3 Production screens

Replace placeholder sections in the production screen with actual workflow navigation:

- Orders
- Order workflow detail
- Material reservation
- Material delivery
- Runtime controls
- Material consumption
- Finished-goods receipt
- Production samples
- Product-quality decision workspace
- Timeline
- Silos

Every action must show server blockers and disable duplicate submission while pending.

### 10.4 Production quality screens

The production-quality feature must support:

1. Sample queue based on actual sample state.
2. Sample detail and results.
3. Result submission.
4. Completion.
5. Invalidation.
6. Quality-decision workspace.
7. Batch-line classification.
8. Disposition selection.
9. Revision submission.
10. Decision history.

The pending-sample list must not use “any sample exists” as the only condition.

### 10.5 Raw-material entry screens

Keep the existing flow, but:

- remove normal-user access to manual inventory movement creation
- display server workflow actions
- show quantity unit labels
- preserve multipart image upload
- display 409 blockers clearly
- add response contract tests

## 11. Inventory Movement Protection

### Backend

Review and change:

- `InventoryRawMaterialViewSet`
- `InventoryMovementRawMaterialViewSet`
- `InventoryProductViewSet`
- `InventoryMovementProductViewSet`

Normal operational users should not have unrestricted create/update/delete access to movement records.

Recommended policy:

- list/retrieve: permitted according to department role
- create movement: disabled for normal workflow API users
- update/delete movement: disabled except explicit correction permission
- correction: dedicated service/action with reason, reference, actor, and audit event

### Flutter

Remove normal navigation and use cases for:

- `createRawMaterialStockMovement`
- `createProductStockMovement`

unless they are explicitly placed under an administrative correction screen with permission checks.

## 12. API Documentation Synchronization

Two API documents must be synchronized:

- backend generated OpenAPI or `PernitAPI.yaml`
- Flutter project `PernitAPI.yaml`

The documentation must include:

- canonical workflow endpoints
- request fields
- response fields
- status values
- `output_mode`
- packed and bulk receipt differences
- production sample lifecycle
- quality decision payloads
- 409 workflow blockers
- idempotency requirements
- permission requirements
- deprecated endpoints

The document must not describe old and new write contracts as equally recommended.

## 13. Tests Before Production Code Changes

### Backend baseline

Run from `C:\Users\hassa\PycharmProjects\pernitapi\pernitapi`:

```powershell
python manage.py check --settings=pernitapi.test_settings
python manage.py test erpsystem.tests.StrictRawMaterialReceivingWorkflowTests --settings=pernitapi.test_settings
python manage.py test erpsystem.tests.RawMaterialAnalysisWorkflowApiTests --settings=pernitapi.test_settings
python manage.py test erpsystem.tests.FinishedGoodsOutputModeTests --settings=pernitapi.test_settings
```

### Backend tests to add

- workflow order creation requires valid `output_mode`
- output mode cannot change after a finished batch exists
- packed receipt accepts `package_spec` and `bag_count`
- packed receipt rejects bulk fields
- bulk receipt rejects packed fields
- finished batch remains under quality hold
- production sample cannot complete without results
- invalidated sample cannot support quality decision
- quality decision requires a completed sample unless an explicit exclusion is recorded
- quality batch-line bag counts are consistent
- quality revision is blocked after sales allocation lock
- raw-material movement CRUD cannot bypass receiving workflow
- unit conversion for raw-material weight is correct for kg and ton
- duplicate sample/decision/weight submissions are safe and idempotent

### Flutter baseline

Run from `C:\Users\hassa\PycharmProjects\flutter_pernit`:

```powershell
flutter analyze
flutter test
```

### Flutter tests to add

- production order payload contains `output_mode`
- workflow endpoint paths are correct
- packed receipt payload contains only `package_spec` and `bag_count`
- bulk receipt payload uses the bulk contract
- sample creation payload is correct
- sample completion handles 409 and validation failures
- quality decision payload maps all batch-line fields
- pending sample filtering uses completed/invalidated state correctly
- server workflow blockers disable unavailable buttons
- manual inventory movement actions are hidden or permission protected

## 14. Implementation Order

### Phase 0: Documentation and baseline

1. Create this implementation plan.
2. Confirm workspace paths.
3. Run baseline backend and Flutter checks.
4. Record failures without changing unrelated code.
5. Confirm the canonical contract.

### Phase 1: Backend contract hardening

1. Unify raw-material QC status choices.
2. Validate QC status explicitly.
3. Unify sample creation behavior.
4. Validate raw-material weight units and conversion.
5. Restrict direct inventory movement writes.
6. Add tests.

### Phase 2: Backend production contract

1. Confirm `output_mode` is required for new workflow orders.
2. Validate formula/product and warehouse/line relationships.
3. Keep packed and bulk receipt paths distinct.
4. Add production sample and quality-decision validation.
5. Add tests.

### Phase 3: Flutter production alignment

1. Add `outputMode` to domain/entity/model/form state.
2. Remove legacy write payloads.
3. Route writes through workflow remote data source.
4. Correct finished-batch receipt payload.
5. Add order workflow action rendering.
6. Add tests.

### Phase 4: Flutter production quality

1. Correct sample queue logic.
2. Add sample detail/result completion flow.
3. Add quality-decision workspace.
4. Add batch-line and disposition forms.
5. Add revision handling.
6. Add tests.

### Phase 5: API documentation

1. Update backend schema annotations if needed.
2. Generate or edit backend OpenAPI output.
3. Synchronize Flutter `PernitAPI.yaml`.
4. Add deprecation notes.
5. Verify all documented request examples against tests.

### Phase 6: Deprecation and cleanup

1. Search all references to legacy services and endpoints.
2. Mark legacy writes as deprecated.
3. Monitor usage or logs.
4. Migrate remaining callers.
5. Remove only confirmed-unused wrappers and imports.
6. Never remove historical migrations or records.

## 15. Acceptance Criteria

The implementation is acceptable only when:

- raw-material receiving still follows the strict sequence without regression
- no raw material enters usable inventory before accepted QC and measured weight
- no vehicle is released before inventory posting
- Flutter creates production orders with the canonical workflow payload
- every new production order has an immutable output mode after output receipt
- packed output can be received from Flutter successfully
- bulk output cannot accidentally enter the packed endpoint
- production samples can be created, completed, invalidated, and queried
- product quality decisions can classify finished batches with correct bag counts
- quality dispositions affect batches through backend services
- production workflow actions are driven by server blockers
- manual inventory movements cannot bypass operational workflow for normal users
- backend tests pass
- Flutter analysis passes
- Flutter tests pass
- both API YAML documents describe the same recommended contract
- legacy endpoints are clearly documented as compatibility paths

## 16. Rollback Strategy

Each phase must be independently deployable.

- Keep database migrations additive.
- Do not delete old records.
- Keep legacy read endpoints.
- Keep compatibility adapters while Flutter is being migrated.
- Use feature flags or permission restrictions for new UI actions if required.
- Roll back a frontend feature independently from backend additive validation.
- If a new strict validation blocks valid historical data, scope it to new workflow records and preserve legacy reconciliation flags.

## 17. Files Expected to Change

### Backend

- `pernitapi/erpsystem/models/quality_raw_material.py`
- `pernitapi/erpsystem/services/receiving_service.py`
- `pernitapi/erpsystem/services/quality_service.py`
- `pernitapi/erpsystem/views/inventory.py`
- `pernitapi/erpsystem/views/production.py`
- `pernitapi/erpsystem/views/production_workflow.py`
- `pernitapi/erpsystem/serializers/production_workflow.py`
- `pernitapi/erpsystem/serializers/production.py`
- `pernitapi/erpsystem/services/workflow/production_order.py`
- `pernitapi/erpsystem/services/workflow/finished_batch.py`
- `pernitapi/erpsystem/services/workflow/quality_decision.py`
- `pernitapi/erpsystem/services/workflow/disposition.py`
- `pernitapi/erpsystem/urls.py`
- `pernitapi/erpsystem/tests.py`
- additive migrations as required
- API schema/documentation files

### Flutter

- `lib/features/production/domain/entities/production_create_draft.dart`
- `lib/features/production/data/models/production_workflow_mappers.dart`
- `lib/features/production/data/datasources/production_workflow_remote_data_source.dart`
- `lib/features/production/data/datasources/production_order_remote_data_source.dart`
- `lib/features/production/presentation/bloc/*`
- `lib/features/production/presentation/screens/*`
- `lib/features/quality/data/datasources/production_quality_remote_data_source.dart`
- `lib/features/quality/domain/*`
- `lib/features/quality/presentation/*`
- `lib/features/raw_material_entry/data/datasources/raw_material_entry_remote_data_source.dart`
- relevant Flutter tests
- Flutter `PernitAPI.yaml`
- an in-app project plan or documentation page if requested by product requirements

## 18. Explicit Non-Goals

- Do not redesign raw-material receiving while production is incomplete.
- Do not merge product receipt and customer loading.
- Do not let Flutter infer business state independently from backend truth.
- Do not make a quality decision based only on the existence of a sample.
- Do not use direct inventory movement creation as a normal workflow.
- Do not remove legacy APIs before the Flutter migration is complete.
- Do not add complexity to solve a contract mismatch that can be fixed by one canonical payload.

## 19. First Implementation Slice After Approval

The first code slice should be intentionally narrow:

1. Add/confirm `output_mode` in the Flutter production-order draft and canonical payload.
2. Confirm backend workflow serializer and service expose and validate it.
3. Correct Flutter packed finished-batch receipt to send `package_spec` and `bag_count`.
4. Add focused backend tests for packed/bulk contract separation.
5. Add focused Flutter payload tests.
6. Run validation before touching the quality-decision UI.

No other code should be changed in that slice unless required to make these tests pass.
