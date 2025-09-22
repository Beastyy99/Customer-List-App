import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CustomerCard extends StatelessWidget {
  final String fullName;
  final String email;
  final String image;

  const CustomerCard(
      {super.key,
        required this.fullName,
        required this.email,
        required this.image,
        });


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 0.50, color: Color(0xFFE5E5E5)),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            height: 80,
            width: 80,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            child: CachedNetworkImage(
              memCacheHeight: 400,
              fit: BoxFit.cover,
              imageUrl: image,
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fullName,
                    style:  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.43)),
                const SizedBox(height: 12),
                Text(email,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, height: 1.50))
              ],
            ),
          )
        ],
      ),
    );
  }
}
