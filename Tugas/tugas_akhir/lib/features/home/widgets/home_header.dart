import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/models.dart';
import '../../../shared/widgets/gradient_header.dart';
import '../../../shared/widgets/role_badge.dart';
import '../home_quotes.dart';

/// Header Beranda: logo + nama agensi, lonceng notifikasi, sapaan harian.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.agency,
    required this.user,
    required this.unreadCount,
    required this.onAgencyTap,
    required this.onNotificationTap,
    this.quote,
  });

  final Agency agency;
  final AppUser user;
  final int unreadCount;
  final VoidCallback onAgencyTap;
  final VoidCallback onNotificationTap;
  final String? quote;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return AppHeaderContainer(
      variant: HeaderVariant.sky,
      padding: const EdgeInsets.fromLTRB(16, 20, 8, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onAgencyTap,
                  borderRadius: BorderRadius.circular(24),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.apartment_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              agency.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              agency.tagline,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Notifikasi',
                onPressed: onNotificationTap,
                icon: Badge(
                  isLabelVisible: unreadCount > 0,
                  smallSize: 8,
                  backgroundColor: AppColors.danger,
                  child: const Icon(
                    Icons.notifications_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Halo, ${user.firstName}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              RoleBadge(role: user.role, onDark: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Hari ${AppFormatters.dayLong(now)} yang cerah.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              quote ?? quoteOfTheDay(now),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
