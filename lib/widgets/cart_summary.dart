import 'package:flutter/material.dart';

import '../models/cart_model.dart';

class CartSummary extends StatelessWidget {
  final CartModel cart;

  const CartSummary({super.key, required this.cart});

  static const Color purple = Color(0xFF7952D6);

  Widget buildSummaryRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ),

        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: Color(0x15000000),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildSummaryRow('Jenis produk', '${cart.itemCount}'),

            const SizedBox(height: 8),

            buildSummaryRow('Jumlah barang', '${cart.totalQuantity}'),

            const Divider(height: 24),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Estimasi Total Belanja',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),

                Flexible(
                  child: Text(
                    cart.formattedTotalPrice,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: purple,
                    ),
                  ),
                ),
              ],
            ),

            if (!cart.hasCompletePrices)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Sebagian harga produk belum tersedia. '
                  'Silakan refresh keranjang.',
                  style: TextStyle(color: Colors.orange, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
