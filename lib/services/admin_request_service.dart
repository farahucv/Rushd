import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// The first decision belongs to the request. The optional application and
/// financing stages must never overwrite it or hide a request.
class AdminRequest {
  final String id;
  final String status;
  final String? bank;
  final DateTime createdAt;
  final String? application;
  final String? offer;
  final String? agreement;

  AdminRequest.fromRow(Map<String, dynamic> row)
    : id = row['request_id'] as String,
      status = row['request_status'] as String,
      bank = row['bank_name'] as String?,
      createdAt = DateTime.parse(row['request_created_at'] as String).toLocal(),
      application = row['application_status'] as String?,
      offer = row['offer_status'] as String?,
      agreement = row['agreement_status'] as String?;
}

class AdminRequestService {
  AdminRequestService(this._client);
  final SupabaseClient _client;

  Future<List<AdminRequest>> fetch() async {
    const pageSize = 200;
    final rows = <String, AdminRequest>{};
    for (var offset = 0; ; offset += pageSize) {
      final page =
          await _client
                  .rpc('admin_get_request_statuses')
                  .order('last_change_at', ascending: false)
                  .order('request_id', ascending: false)
                  .range(offset, offset + pageSize - 1)
              as List;
      for (final item in page) {
        final request = AdminRequest.fromRow(item as Map<String, dynamic>);
        rows[request.id] = request;
      }
      if (page.length < pageSize) return rows.values.toList();
    }
  }

  /// A broadcast is only a cue to fetch the current, authorized snapshot.
  /// Re-read on every join to cover updates missed while disconnected.
  Stream<void> changes() {
    final signals = StreamController<void>();
    final channel = _client.channel(
      'rushd:admin:requests',
      opts: const RealtimeChannelConfig(private: true),
    );
    void notify() {
      if (signals.hasListener) signals.add(null);
    }

    signals.onListen = () {
      channel
          .onBroadcast(event: 'changed', callback: (_) => notify())
          .subscribe((status, _) {
            if (status == RealtimeSubscribeStatus.subscribed) notify();
          });
    };
    signals.onCancel = () async {
      await _client.removeChannel(channel);
    };
    return signals.stream;
  }
}
