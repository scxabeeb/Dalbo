import 'dart:math';
import 'package:flutter/material.dart';
import 'api.dart';
import 'branding.dart';
import 'main.dart';
import 'services_app.dart';

class NativeAdminScreen extends StatefulWidget {
  const NativeAdminScreen({super.key});
  @override
  State<NativeAdminScreen> createState() => _NativeAdminScreenState();
}

class _NativeAdminScreenState extends State<NativeAdminScreen> {
  int selected = 0;
  dynamic data;
  String? error;
  final titles = [
    'Overview',
    'Dispatch',
    'Services',
    'Invoices',
    'People',
    'Brand settings',
  ];
  final paths = [
    '/admin/overview',
    '/service-requests',
    '/admin/services',
    '/admin/invoices',
    '/admin/users',
    '/admin/settings',
  ];
  final icons = [
    Icons.dashboard_outlined,
    Icons.assignment_outlined,
    Icons.home_repair_service_outlined,
    Icons.receipt_long_outlined,
    Icons.people_outline,
    Icons.palette_outlined,
  ];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final section = selected;
    setState(() {
      data = null;
      error = null;
    });
    try {
      final result = await api.request(paths[section]);
      if (mounted && selected == section) setState(() => data = result);
    } catch (e) {
      if (mounted && selected == section) setState(() => error = '$e');
    }
  }

  Future<void> save(String path, Map<String, dynamic> body) async {
    try {
      await api.request(path, body: body);
      if (!mounted) return;
      toast(context, 'Saved');
      await refreshBrand();
      await load();
    } catch (e) {
      if (mounted) toast(context, e);
    }
  }

  Future<void> serviceForm([Map<String, dynamic>? item]) async {
    final name = TextEditingController(text: item?['name'] ?? ''),
        description = TextEditingController(text: item?['description'] ?? ''),
        group = TextEditingController(text: item?['group'] ?? 'Guriga'),
        fee = TextEditingController(text: item?['visitFee']?.toString() ?? '');
    bool active = item?['active'] ?? true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.viewInsetsOf(c).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item == null ? 'New service' : 'Edit service',
                  style: Theme.of(c).textTheme.headlineSmall,
                ),
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Service name'),
                  maxLength: 80,
                ),
                TextField(
                  controller: group,
                  decoration: const InputDecoration(labelText: 'Group'),
                  maxLength: 30,
                ),
                TextField(
                  controller: description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLength: 300,
                ),
                TextField(
                  controller: fee,
                  decoration: const InputDecoration(
                    labelText: 'Visit fee (optional)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Available to customers'),
                  value: active,
                  onChanged: (v) => update(() => active = v),
                ),
                FilledButton(
                  onPressed: () {
                    if (name.text.trim().isEmpty) return;
                    Navigator.pop(c);
                    save('/admin/services', {
                      'id': item?['id'] ?? 0,
                      'name': name.text,
                      'description': description.text,
                      'group': group.text,
                      'icon': item?['icon'] ?? '⌘',
                      'active': active,
                      'visitFee': double.tryParse(fee.text),
                      'sortOrder': item?['sortOrder'] ?? 100,
                    });
                  },
                  child: const Text('Save service'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    name.dispose();
    description.dispose();
    group.dispose();
    fee.dispose();
  }

  Future<void> invoiceForm() async {
    final request = TextEditingController(),
        total = TextEditingController(),
        notes = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Create invoice'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: request,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Service request number',
                ),
              ),
              TextField(
                controller: total,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Agreed total (${appBrand.value.currency})',
                ),
              ),
              TextField(
                controller: notes,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final id = int.tryParse(request.text),
                  amount = double.tryParse(total.text);
              if (id == null || amount == null || amount <= 0) return;
              Navigator.pop(c);
              save('/admin/invoices', {
                'requestId': id,
                'total': amount,
                'notes': notes.text,
              });
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    request.dispose();
    total.dispose();
    notes.dispose();
  }

  Future<void> recordPayment(Map<String, dynamic> invoice) async {
    final amount = TextEditingController(), reference = TextEditingController();
    String method = 'Cash';
    final random = Random.secure();
    final hex = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final key =
        '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => AlertDialog(
          title: Text('Record payment · INV-${invoice['id']}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Balance: ${invoice['currency']} ${invoice['balance']}'),
                TextField(
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount received',
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  items:
                      [
                            'Cash',
                            'EVCPlus',
                            'ZAAD',
                            'Sahal',
                            'BankTransfer',
                            'Card',
                          ]
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                  onChanged: (v) => update(() => method = v!),
                ),
                TextField(
                  controller: reference,
                  decoration: const InputDecoration(
                    labelText: 'Transaction reference',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Confirm funds were received externally. This action records a receipt.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = double.tryParse(amount.text);
                if (value == null ||
                    value <= 0 ||
                    (method != 'Cash' && reference.text.trim().isEmpty)) {
                  return;
                }
                Navigator.pop(c);
                save('/admin/payments', {
                  'invoiceId': invoice['id'],
                  'amount': value,
                  'method': method,
                  'reference': reference.text,
                  'key': key,
                });
              },
              child: const Text('Confirm received'),
            ),
          ],
        ),
      ),
    );
    amount.dispose();
    reference.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(titles[selected]),
      actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))],
    ),
    drawer: Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const Padding(padding: EdgeInsets.all(24), child: DanxaliyeBrand()),
            const ListTile(
              title: Text(
                'ADMIN WORKSPACE',
                style: TextStyle(fontSize: 11, letterSpacing: 1.5),
              ),
            ),
            ...List.generate(
              titles.length,
              (i) => ListTile(
                leading: Icon(icons[i]),
                title: Text(titles[i]),
                selected: selected == i,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => selected = i);
                  load();
                },
              ),
            ),
          ],
        ),
      ),
    ),
    floatingActionButton: selected == 2 || selected == 3
        ? FloatingActionButton.extended(
            onPressed: () => selected == 2 ? serviceForm() : invoiceForm(),
            icon: const Icon(Icons.add),
            label: Text(selected == 2 ? 'Service' : 'Invoice'),
          )
        : null,
    body: error != null
        ? ErrorPanel(message: error!, retry: load)
        : data == null
        ? const Center(child: CircularProgressIndicator())
        : selected == 5
        ? NativeBrandForm(
            settings: Map<String, dynamic>.from(data),
            onSave: save,
          )
        : RefreshIndicator(
            onRefresh: load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              children: [
                if (selected == 0) ...[
                  Text(
                    'Your business, in your pocket.',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),
                  ...[
                    ('Service requests', 'requests', Icons.assignment_outlined),
                    ('Awaiting assignment', 'waiting', Icons.schedule),
                    (
                      'Approved professionals',
                      'professionals',
                      Icons.verified_outlined,
                    ),
                    ('Registered accounts', 'users', Icons.people_outline),
                  ].map(
                    (metric) => Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(20),
                        leading: Icon(metric.$3, color: appBrand.value.primary),
                        title: Text(metric.$1),
                        trailing: Text(
                          '${data[metric.$2]}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else if ((data as List).isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Text('Nothing here yet. Pull down to refresh.'),
                  )
                else
                  ...(data as List).map((raw) {
                    final item = Map<String, dynamic>.from(raw);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: switch (selected) {
                          1 => Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.assignment_outlined),
                                title: Text(
                                  '#${item['id']} · ${item['category']}',
                                ),
                                subtitle: Text(
                                  '${item['statusLabel']}\n${item['city']} · ${item['address']}',
                                ),
                                isThreeLine: true,
                                onTap: () => open(
                                  context,
                                  ServiceTracking(id: item['id']),
                                ),
                              ),
                              if (item['status'] == 'Received' ||
                                  item['status'] == 'Assigned')
                                TextButton.icon(
                                  onPressed: () async {
                                    try {
                                      final pros =
                                          await api.request(
                                                '/professionals?category=${item['categoryId']}&available=true',
                                              )
                                              as List;
                                      if (!context.mounted) return;
                                      final chosen =
                                          await showModalBottomSheet<int>(
                                            context: context,
                                            useSafeArea: true,
                                            builder: (c) => ListView(
                                              children: [
                                                const ListTile(
                                                  title: Text(
                                                    'Assign professional',
                                                  ),
                                                ),
                                                if (pros.isEmpty)
                                                  const ListTile(
                                                    title: Text(
                                                      'No approved professionals available.',
                                                    ),
                                                  ),
                                                ...pros
                                                    .where(
                                                      (p) => p['id'] != null,
                                                    )
                                                    .map(
                                                      (p) => ListTile(
                                                        title: Text(p['name']),
                                                        subtitle: Text(
                                                          p['city'],
                                                        ),
                                                        onTap: () =>
                                                            Navigator.pop(
                                                              c,
                                                              p['id'] as int,
                                                            ),
                                                      ),
                                                    ),
                                              ],
                                            ),
                                          );
                                      if (chosen != null) {
                                        await save(
                                          '/service-requests/${item['id']}/action',
                                          {
                                            'action': 'assign',
                                            'professionalId': chosen,
                                          },
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) toast(context, e);
                                    }
                                  },
                                  icon: const Icon(Icons.person_add_alt),
                                  label: const Text('Assign professional'),
                                ),
                            ],
                          ),
                          2 => ListTile(
                            leading: Icon(
                              item['active']
                                  ? Icons.check_circle_outline
                                  : Icons.visibility_off_outlined,
                            ),
                            title: Text(item['name']),
                            subtitle: Text(
                              '${item['group']} · ${item['visitFee'] ?? 'Quote'}',
                            ),
                            trailing: const Icon(Icons.edit_outlined),
                            onTap: () => serviceForm(item),
                          ),
                          3 => Column(
                            children: [
                              ListTile(
                                leading: const Icon(
                                  Icons.receipt_long_outlined,
                                ),
                                title: Text(
                                  'INV-${item['id']} · ${item['status']}',
                                ),
                                subtitle: Text(
                                  'Request #${item['serviceRequestId']}\n${item['currency']} ${item['balance']} outstanding',
                                ),
                                isThreeLine: true,
                              ),
                              if (item['status'] != 'Void' &&
                                  (item['balance'] as num) > 0)
                                TextButton(
                                  onPressed: () => recordPayment(item),
                                  child: const Text('Record received payment'),
                                ),
                            ],
                          ),
                          _ => ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                initials(item['displayName'] ?? 'User'),
                              ),
                            ),
                            title: Text(item['displayName'] ?? ''),
                            subtitle: Text(
                              item['email'] ??
                                  'Professional awaiting email setup',
                            ),
                          ),
                        },
                      ),
                    );
                  }),
              ],
            ),
          ),
  );
}

class NativeBrandForm extends StatefulWidget {
  final Map<String, dynamic> settings;
  final Future<void> Function(String, Map<String, dynamic>) onSave;
  const NativeBrandForm({
    super.key,
    required this.settings,
    required this.onSave,
  });
  @override
  State<NativeBrandForm> createState() => _NativeBrandFormState();
}

class _NativeBrandFormState extends State<NativeBrandForm> {
  late final Map<String, TextEditingController> fields;
  late bool registration, products;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    fields = {
      for (final key in [
        'appName',
        'tagline',
        'city',
        'primaryColor',
        'accentColor',
      ])
        key: TextEditingController(
          text: widget.settings[key]?.toString() ?? '',
        ),
    };
    registration = widget.settings['registrationEnabled'] ?? true;
    products = widget.settings['productsEnabled'] ?? true;
  }

  @override
  void dispose() {
    for (final field in fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const DanxaliyeBrand(),
      const SizedBox(height: 24),
      ...fields.entries.map(
        (entry) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TextField(
            controller: entry.value,
            decoration: InputDecoration(
              labelText: switch (entry.key) {
                'appName' => 'Business name',
                'tagline' => 'Tagline',
                'city' => 'Location',
                'primaryColor' => 'Primary color (#RRGGBB)',
                _ => 'Accent color (#RRGGBB)',
              },
            ),
          ),
        ),
      ),
      SwitchListTile(
        title: const Text('Allow registration'),
        value: registration,
        onChanged: (v) => setState(() => registration = v),
      ),
      SwitchListTile(
        title: const Text('Show products'),
        value: products,
        onChanged: (v) => setState(() => products = v),
      ),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: busy
            ? null
            : () async {
                setState(() => busy = true);
                await widget.onSave('/admin/settings', {
                  'name': fields['appName']!.text,
                  'tagline': fields['tagline']!.text,
                  'city': fields['city']!.text,
                  'primaryColor': fields['primaryColor']!.text,
                  'accentColor': fields['accentColor']!.text,
                  'registrationEnabled': registration,
                  'productsEnabled': products,
                });
                if (mounted) setState(() => busy = false);
              },
        child: const Text('Save settings'),
      ),
    ],
  );
}
