import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/data/models/workflow_info_model.dart';

void main() {
  test('maps the WorkflowInfo shape documented by PernitAPI.yaml', () {
    final workflow = WorkflowInfoModel.fromJson(const {
      'progress_pct': '50.00',
      'available_actions': [
        {
          'code': 'record_weight',
          'method': 'post',
          'url': '/v1/erp/received-raw-materials/8/record-weight/',
          'allowed': true,
          'required_permission': 'erpsystem.record_weight_receivedrawmaterial',
          'blockers': [],
        },
        {
          'code': 'release_vehicle',
          'method': 'POST',
          'url': '/v1/erp/received-raw-materials/8/release-vehicle/',
          'allowed': false,
          'required_permission':
              'erpsystem.release_vehicle_receivedrawmaterial',
          'blockers': [
            {'code': 'storage_required', 'message': 'Storage is required.'},
          ],
        },
      ],
      'blockers': [
        {
          'code': 'storage_required',
          'message': 'Storage must be recorded first.',
        },
      ],
    }).toEntity();

    expect(workflow.progressPercent, '50.00');
    expect(workflow.allows('record_weight'), isTrue);
    expect(workflow.allows('complete'), isFalse);
    expect(workflow.allows('release_vehicle'), isFalse);
    expect(workflow.action('record_weight')?.method, 'POST');
    expect(workflow.blockers.single.code, 'storage_required');
    expect(workflow.blockers.single.message, 'Storage must be recorded first.');
  });
}
