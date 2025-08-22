import 'package:flutter/material.dart';

class NavItem extends StatelessWidget {
  const NavItem({
    super.key,
    required this.index,
    required this.isSelected,
    required this.onTap,
    required this.icon,
    required this.label,
  });

  final int index;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 1.0, end: isSelected ? 2.0 : 1.0),
      curve: Curves.easeInOut,
      duration: Duration(milliseconds: 400),
      builder: (context, animatedFlex, child) {
        return Expanded(
          flex: (animatedFlex * 100).round(),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 64,
              child: OverflowBox(
                maxWidth: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? colors.tertiary : colors.secondary,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        color: isSelected ? colors.secondary : colors.tertiary,
                      ),
                      if (isSelected) ...[
                        SizedBox(width: 8),
                        Text(label, style: TextStyle(color: colors.primary)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
