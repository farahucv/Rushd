import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_settings.dart';
import '../services/admin_request_service.dart';

class AdminRequestsPanel extends StatefulWidget {
  const AdminRequestsPanel({super.key, required this.service});
  final AdminRequestService service;

  @override
  State<AdminRequestsPanel> createState() => _AdminRequestsPanelState();
}

class _AdminRequestsPanelState extends State<AdminRequestsPanel>
    with WidgetsBindingObserver {
  static const _filters = {
    'all': ('All requests', Color(0xff8fd7ff)),
    'pending': ('Pending', Color(0xffffcf80)),
    'approved': ('Approved', Color(0xff78e4ba)),
    'rejected': ('Rejected', Color(0xffff9898)),
  };

  String tr(String text) => AppSettings.instance.tr(text);
  String _filter = 'all';
  List<AdminRequest>? _rows;
  String? _error;
  bool _busy = false;
  bool _queued = false;
  bool _visible = true;
  late final StreamSubscription<void> _changes;
  late final Timer _fallback;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _changes = widget.service.changes().listen((_) => _refresh());
    // Keep the list useful if a network blocks WebSockets.
    _fallback = Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
    _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A visible browser window can lose focus without being hidden.
    _visible =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fallback.cancel();
    _changes.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!mounted || !_visible) return;
    if (_busy) {
      // A decision may arrive after the in-flight query took its snapshot.
      _queued = true;
      return;
    }
    setState(() => _busy = true);
    do {
      _queued = false;
      try {
        final rows = await widget.service.fetch();
        if (!mounted) return;
        _rows = rows;
        _error = null;
      } catch (error) {
        if (!mounted) return;
        if (error is AuthException ||
            (error is PostgrestException &&
                const {'42501', 'PGRST301', 'PGRST303'}.contains(error.code))) {
          _rows = null;
          _error = 'Administrator access denied.';
        } else {
          _error = _rows == null
              ? 'Unable to load requests.'
              : 'Refresh failed. Showing the last saved results.';
        }
      }
    } while (_queued && _visible);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows ?? const <AdminRequest>[];
    final visible = _filter == 'all'
        ? rows
        : rows.where((r) => r.status == _filter).toList();
    final compact = MediaQuery.sizeOf(context).width < 650;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 16 : 36,
              vertical: 18,
            ),
            itemCount: 1 + visible.length,
            itemBuilder: (context, index) {
              if (index > 0) return _card(visible[index - 1], compact);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr('Borrower requests'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('refresh-borrower-requests'),
                        tooltip: tr('Refresh'),
                        onPressed: _busy ? null : _refresh,
                        icon: _busy
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.refresh,
                                color: Colors.lightBlueAccent,
                              ),
                      ),
                    ],
                  ),
                  Text(
                    tr('Filter by the lender’s initial decision.'),
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 18),
                  if (_rows != null)
                    LayoutBuilder(
                      builder: (_, constraints) {
                        final columns = constraints.maxWidth < 580 ? 2 : 4;
                        return Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final key in _filters.keys)
                              SizedBox(
                                width:
                                    (constraints.maxWidth -
                                        (columns - 1) * 10) /
                                    columns,
                                child: _filterButton(
                                  key,
                                  key == 'all'
                                      ? rows.length
                                      : rows
                                            .where((r) => r.status == key)
                                            .length,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  if (_error != null)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tr(_error!),
                            style: const TextStyle(color: Color(0xffffcf80)),
                          ),
                        ),
                        TextButton(
                          onPressed: _busy ? null : _refresh,
                          child: Text(tr('Try Again')),
                        ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  if (visible.isEmpty && _rows != null && _error == null)
                    Center(
                      child: Text(
                        tr('No matching requests.'),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _filterButton(String status, int count) {
    final (label, color) = _filters[status]!;
    final selected = _filter == status;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected
            ? color.withValues(alpha: .15)
            : Colors.white.withValues(alpha: .06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? color : Colors.white12),
        ),
        child: InkWell(
          key: ValueKey('filter-$status'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _filter = status),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    tr(label),
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _progress(AdminRequest row) {
    if (row.status == 'pending') return 'Awaiting lender review';
    if (row.status == 'rejected') return 'Request not approved';
    return switch (row.agreement ?? row.offer ?? row.application) {
      null => 'Awaiting borrower application',
      'submitted' => 'Application under review by the bank',
      'more_info_required' => 'The bank needs more information',
      'rejected' => 'Application not approved',
      'approved' => 'Application approved — waiting for the final offer',
      'offer_issued' => 'Final offer issued',
      'offer_declined' => 'The borrower declined the offer.',
      'offer_expired' => 'The offer expired',
      'offer_accepted' => 'Awaiting signature',
      'contract_signed' => 'Agreement signed',
      'cooling_off' => 'Cooling-off',
      'active' || 'disbursed' => 'Financing active',
      'withdrawn' => 'Borrower withdrew',
      'cancelled' => 'Cancelled',
      _ => 'Request Status',
    };
  }

  Widget _card(AdminRequest row, bool compact) {
    final (label, color) = _filters[row.status]!;
    final local = MaterialLocalizations.of(context);
    final date = local.formatMediumDate(row.createdAt);
    final time = local.formatTimeOfDay(TimeOfDay.fromDateTime(row.createdAt));
    final reference = row.id.split('-').first.toUpperCase();
    final bank = Text(
      row.bank ?? tr('Lender'),
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
    );
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        tr(label),
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final progress = Text(
      tr(_progress(row)),
      style: const TextStyle(color: Colors.white70, fontSize: 13),
    );
    return Container(
      key: ValueKey(row.id),
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(compact ? 14 : 19),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: bank),
              if (!compact) Expanded(child: progress),
              const SizedBox(width: 10),
              badge,
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Tooltip(
                message: row.id,
                child: Text(
                  '#$reference',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: Color(0xffa2dbff),
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '$date  ·  $time',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          if (compact) ...[const SizedBox(height: 10), progress],
        ],
      ),
    );
  }
}
