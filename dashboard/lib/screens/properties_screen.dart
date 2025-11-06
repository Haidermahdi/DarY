import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data_table_2/data_table_2.dart';

class PropertiesScreen extends StatelessWidget {
  const PropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Properties Management',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  FilterChip(
                    label: const Text('Pending'),
                    selected: false,
                    onSelected: (_) {},
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Featured'),
                    selected: false,
                    onSelected: (_) {},
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('properties')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final properties = snapshot.data!.docs;

                    return DataTable2(
                      columnSpacing: 12,
                      horizontalMargin: 12,
                      minWidth: 800,
                      columns: const [
                        DataColumn2(label: Text('Title'), size: ColumnSize.L),
                        DataColumn2(label: Text('Location')),
                        DataColumn2(label: Text('Price')),
                        DataColumn2(label: Text('Type')),
                        DataColumn2(label: Text('Status')),
                        DataColumn2(label: Text('Actions'), fixedWidth: 150),
                      ],
                      rows: properties.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return DataRow2(
                          cells: [
                            DataCell(Text(data['title'] ?? '')),
                            DataCell(Text('${data['city'] ?? ''}${data['area'] != null ? ' - ${data['area']}' : ''}')),
                            DataCell(Text('${data['price'] ?? 0} ${data['currency'] ?? 'IQD'}')),
                            DataCell(Text(data['propertyType'] ?? '')),
                            DataCell(
                              Chip(
                                label: Text(
                                  data['featured'] == true
                                      ? 'Featured'
                                      : data['status'] ?? 'Active',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                backgroundColor: data['featured'] == true
                                    ? Colors.amber
                                    : Colors.green,
                              ),
                            ),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      data['featured'] == true ? Icons.star : Icons.star_border,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      FirebaseFirestore.instance
                                          .collection('properties')
                                          .doc(doc.id)
                                          .update({'featured': !(data['featured'] ?? false)});
                                    },
                                    tooltip: 'Toggle Featured',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 18),
                                    onPressed: () {},
                                    tooltip: 'Edit',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, size: 18),
                                    onPressed: () {
                                      FirebaseFirestore.instance
                                          .collection('properties')
                                          .doc(doc.id)
                                          .update({'status': 'closed'});
                                    },
                                    tooltip: 'Delete',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

