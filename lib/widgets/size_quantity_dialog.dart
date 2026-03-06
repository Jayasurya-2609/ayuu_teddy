import 'package:flutter/material.dart';
import '../constant.dart';

class SizeQuantityInfo {
  final String size;
  final int quantity;

  SizeQuantityInfo({required this.size, required this.quantity});
}

class SizeQuantityDialog extends StatefulWidget {
  const SizeQuantityDialog({super.key});

  @override
  State<SizeQuantityDialog> createState() => _SizeQuantityDialogState();
}

class _SizeQuantityDialogState extends State<SizeQuantityDialog> {
  final Map<String, int> sizeQuantities = {};

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Sizes & Quantities',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select sizes and specify quantity for each:',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: commonSizesList.length,
                itemBuilder: (context, index) {
                  final size = commonSizesList[index];
                  final quantity = sizeQuantities[size] ?? 0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            size,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: quantity > 0
                                  ? () {
                                      setState(() {
                                        sizeQuantities[size] = quantity - 1;
                                        if (sizeQuantities[size] == 0) {
                                          sizeQuantities.remove(size);
                                        }
                                      });
                                    }
                                  : null,
                            ),
                            Container(
                              width: 50,
                              alignment: Alignment.center,
                              child: Text(
                                quantity.toString(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () {
                                setState(() {
                                  sizeQuantities[size] = quantity + 1;
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: sizeQuantities.isEmpty
                      ? null
                      : () {
                          final result = sizeQuantities.entries
                              .map((e) => SizeQuantityInfo(
                                    size: e.key,
                                    quantity: e.value,
                                  ))
                              .toList();
                          Navigator.of(context).pop(result);
                        },
                  child: const Text('Add to Cart'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

