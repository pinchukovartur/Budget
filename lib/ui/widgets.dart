import 'package:flutter/material.dart';

import '../services/budget_math.dart';
import '../services/fmt.dart';
import 'app_colors.dart';

BoxDecoration cardDecoration({double radius = 18}) => BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.border),
    );

Widget roundIconButton(String char,
    {required bool enabled, required VoidCallback onTap, double size = 30}) {
  return SizedBox(
    width: size,
    height: size,
    child: TextButton(
      onPressed: enabled ? onTap : null,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        backgroundColor: AppColors.inkA(.06),
        foregroundColor: AppColors.ink,
        disabledForegroundColor: AppColors.chevron,
        shape: const CircleBorder(),
      ),
      child: Text(char,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    ),
  );
}

/// Строка категории с мини-баром — используется на «Месяце» и в «Аналитике».
class CatRowTile extends StatelessWidget {
  const CatRowTile({
    super.key,
    required this.row,
    required this.trailing,
    required this.trailingColor,
    required this.onTap,
  });

  final CatRow row;
  final String trailing;
  final Color trailingColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.inkA(.07))),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: Color(row.color),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(row.name,
                      style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink)),
                ),
                Text('${money(row.amount)} $cur',
                    style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
                SizedBox(
                  width: 74,
                  child: Text(
                    trailing,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: trailingColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Padding(
              padding: const EdgeInsets.only(left: 19),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  height: 4,
                  child: Row(
                    children: [
                      Expanded(
                        flex: row.pct.clamp(1, 100),
                        child: Container(color: Color(row.color)),
                      ),
                      Expanded(
                        flex: (100 - row.pct).clamp(0, 100) + 1,
                        child: Container(color: AppColors.inkA(.07)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
