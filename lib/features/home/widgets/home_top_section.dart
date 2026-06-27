import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../state/app_state.dart';
import '../../../widgets/header_notification_button.dart';
import '../../../widgets/header_pattern_background.dart';
import '../../../widgets/local_image.dart';
import '../../../widgets/shared_ui.dart';
import '../../../widgets/ux_helpers.dart';

/// Header accueil : logo, titre, recherche écrite + micro vocal.
class HomeTopSection extends StatelessWidget {
  const HomeTopSection({
    super.key,
    required this.searchController,
    this.searchFocusNode,
    this.onVoiceTap,
    this.onProfileTap,
  });

  final TextEditingController searchController;
  final FocusNode? searchFocusNode;
  final VoidCallback? onVoiceTap;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width * 0.041;
    final searchHeight = width * 0.115;
    final searchRadius = width * 0.06;
    final searchLift = searchHeight * 0.38;
    final photoUrl = context.select<AppState, String?>(
      (s) => s.clientProfile?.photoUrl,
    );
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HeaderPatternBackground(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              10,
              horizontalPadding,
              width * 0.035,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppLogo(size: width * 0.14),
                SizedBox(width: width * 0.025),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTitleText(fontSize: width * 0.042),
                      SizedBox(height: width * 0.006),
                      Text(
                        'Trouvez un artisan proche de vous !',
                        style: TextStyle(
                          fontSize: width * 0.028,
                          color: AppColors.white.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const HeaderNotificationButton(),
                SizedBox(width: width * 0.02),
                Material(
                  color: AppColors.white,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onProfileTap,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: width * 0.1,
                      height: width * 0.1,
                      child: hasPhoto
                          ? LocalImage(
                              imageUrl: photoUrl,
                              fallbackColor: AppColors.lightGreen,
                              fallbackIcon: Iconsax.profile_circle,
                              iconSize: width * 0.055,
                            )
                          : Icon(
                              Iconsax.profile_circle,
                              color: AppColors.primaryGreen,
                              size: width * 0.055,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Transform.translate(
          offset: Offset(0, -searchLift),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              0,
              horizontalPadding,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: searchHeight,
                    decoration: headerSearchBarDecoration(
                      radius: searchRadius,
                    ),
                    child: TextField(
                      controller: searchController,
                      focusNode: searchFocusNode,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Artisan, service, quartier…',
                        hintStyle: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: width * 0.034,
                        ),
                        prefixIcon: Icon(
                          Iconsax.search_normal_1,
                          color: AppColors.textMuted,
                          size: width * 0.052,
                        ),
                        suffixIcon: searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Iconsax.close_circle,
                                  color: AppColors.textMuted,
                                  size: width * 0.048,
                                ),
                                onPressed: () {
                                  searchController.clear();
                                  AppHaptics.light();
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: width * 0.032),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: width * 0.025),
                Material(
                  color: AppColors.white,
                  elevation: 4,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () {
                      AppHaptics.light();
                      onVoiceTap?.call();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: searchHeight,
                      height: searchHeight,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primaryGreen,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Iconsax.microphone_2,
                        color: AppColors.primaryGreen,
                        size: width * 0.052,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: width * 0.028),
      ],
    );
  }
}
