import 'package:flutter/material.dart';

import 'package:iconsax/iconsax.dart';

import 'package:provider/provider.dart';



import '../../core/theme/app_colors.dart';
import '../../widgets/local_image.dart';

import '../../models/user_profile.dart';

import '../../state/app_state.dart';

import '../../widgets/shared_ui.dart';

import '../profile/about_screen.dart';

import '../profile/edit_profile_screen.dart';

import '../profile/help_support_screen.dart';

import '../profile/settings_screen.dart';

import '../profile/widgets/profile_menu.dart';

import 'artisan_stats_screen.dart';

import 'widgets/artisan_sub_page_layout.dart';



class ArtisanProfileScreen extends StatelessWidget {

  const ArtisanProfileScreen({

    super.key,

    this.onBackToClient,

    this.onManageBusinesses,

    this.onLogout,

  });



  final VoidCallback? onBackToClient;

  final VoidCallback? onManageBusinesses;

  final VoidCallback? onLogout;



  @override

  Widget build(BuildContext context) {

    final width = MediaQuery.sizeOf(context).width;

    final profile = context.select<AppState, UserProfile?>(

      (s) => s.artisanProfile,

    );



    return ArtisanSubPageLayout(

      title: 'Profil',

      subtitle: 'Gérez votre compte artisan',

      onRefresh: () => context.read<AppState>().refresh(),

      child: Column(

        children: [

          _ArtisanProfileHeader(

            name: profile?.name ?? 'Artisan',

            phone: profile?.phone ?? '',

            email: profile?.email ?? '',

            location: profile?.location ?? 'Ouagadougou',

            photoUrl: profile?.photoUrl ?? '',

            onEdit: () => openProfilePage(

              context,

              const EditProfileScreen(isArtisan: true),

            ),

          ),

          SizedBox(height: width * 0.035),

          ProfileMenuGroup(

            items: [

              ProfileMenuItem(

                icon: Iconsax.user_edit,

                label: 'Modifier mon profil',

                onTap: () => openProfilePage(

                  context,

                  const EditProfileScreen(isArtisan: true),

                ),

              ),

              ProfileMenuItem(

                icon: Iconsax.chart,

                label: 'Mes statistiques',

                onTap: () => openProfilePage(context, const ArtisanStatsScreen()),

              ),

            ],

          ),

          SizedBox(height: width * 0.025),

          ProfileMenuGroup(

            items: [

              ProfileMenuItem(

                icon: Iconsax.setting_2,

                label: 'Paramètres',

                onTap: () => openProfilePage(context, const SettingsScreen(isArtisan: true)),

              ),

              ProfileMenuItem(

                icon: Iconsax.shop,

                label: 'Gérer mes commerces',

                onTap: onManageBusinesses,

              ),

              ProfileMenuItem(

                icon: Iconsax.home,

                label: 'Retour espace client',

                highlight: true,

                onTap: onBackToClient,

              ),

            ],

          ),

          SizedBox(height: width * 0.025),

          ProfileMenuGroup(

            items: [

              ProfileMenuItem(

                icon: Iconsax.message_question,

                label: 'Aide & support',

                onTap: () => openProfilePage(context, const HelpSupportScreen(isArtisan: true)),

              ),

              ProfileMenuItem(

                icon: Iconsax.info_circle,

                label: 'À propos',

                onTap: () => openProfilePage(context, const AboutScreen(isArtisan: true)),

              ),

            ],

          ),

          SizedBox(height: width * 0.025),

          ProfileMenuGroup(

            items: [

              ProfileMenuItem(

                icon: Iconsax.logout,

                label: 'Déconnexion',

                isDestructive: true,

                onTap: () => handleLogout(context, onDone: onLogout),

              ),

            ],

          ),

        ],

      ),

    );

  }

}



class _ArtisanProfileHeader extends StatelessWidget {

  const _ArtisanProfileHeader({

    required this.name,

    required this.phone,

    required this.email,

    required this.location,

    required this.photoUrl,

    required this.onEdit,

  });



  final String name;

  final String phone;

  final String email;

  final String location;

  final String photoUrl;

  final VoidCallback onEdit;



  @override

  Widget build(BuildContext context) {

    final width = MediaQuery.sizeOf(context).width;



    return Material(

      color: AppColors.white,

      borderRadius: BorderRadius.circular(16),

      child: InkWell(

        onTap: onEdit,

        borderRadius: BorderRadius.circular(16),

        child: Container(

          padding: EdgeInsets.all(width * 0.04),

          decoration: appCardDecoration(radius: 16),

          child: Row(

            children: [

              ClipOval(
                child: LocalImage(
                  imageUrl: photoUrl,
                  fallbackColor: AppColors.lightGreen,
                  fallbackIcon: Iconsax.profile_circle,
                  width: width * 0.18,
                  height: width * 0.18,
                  iconSize: width * 0.09,
                ),
              ),

              SizedBox(width: width * 0.04),

              Expanded(

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(

                      name,

                      style: TextStyle(

                        fontSize: width * 0.042,

                        fontWeight: FontWeight.w700,

                        color: AppColors.textPrimary,

                      ),

                    ),

                    SizedBox(height: width * 0.008),

                    if (phone.isNotEmpty)
                      Row(
                        children: [
                          Icon(
                            Iconsax.call,
                            color: AppColors.primaryGreen,
                            size: width * 0.034,
                          ),
                          SizedBox(width: width * 0.01),
                          Text(
                            phone,
                            style: TextStyle(
                              fontSize: width * 0.033,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),

                    if (phone.isNotEmpty) SizedBox(height: width * 0.008),

                    if (email.isNotEmpty)
                      Text(

                        email,

                        style: TextStyle(

                          fontSize: width * 0.031,

                          color: AppColors.textSecondary,

                        ),

                      ),

                    if (email.isNotEmpty) SizedBox(height: width * 0.008),

                    Row(

                      children: [

                        Icon(

                          Iconsax.location,

                          color: AppColors.primaryGreen,

                          size: width * 0.034,

                        ),

                        SizedBox(width: width * 0.01),

                        Text(

                          location,

                          style: TextStyle(

                            fontSize: width * 0.028,

                            color: AppColors.textSecondary,

                          ),

                        ),

                      ],

                    ),

                  ],

                ),

              ),

              Icon(Iconsax.edit_2, color: AppColors.primaryGreen, size: width * 0.048),

            ],

          ),

        ),

      ),

    );

  }

}

