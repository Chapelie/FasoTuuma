import 'package:flutter/material.dart';

import 'package:iconsax/iconsax.dart';

import 'package:provider/provider.dart';



import '../../core/theme/app_colors.dart';

import '../../models/user_profile.dart';

import '../../state/app_state.dart';

import '../../widgets/shared_ui.dart';

import '../home/widgets/artisan_cta_banner.dart';

import '../client/widgets/client_page_header.dart';

import 'about_screen.dart';

import 'edit_profile_screen.dart';

import 'help_support_screen.dart';

import 'login_screen.dart';
import 'settings_screen.dart';

import 'widgets/profile_menu.dart';



class ProfileScreen extends StatelessWidget {

  const ProfileScreen({

    super.key,

    this.onBecomeArtisan,

    this.onLogout,

  });



  final VoidCallback? onBecomeArtisan;

  final VoidCallback? onLogout;



  @override

  Widget build(BuildContext context) {

    final width = MediaQuery.sizeOf(context).width;

    final profile = context.select<AppState, UserProfile?>(

      (s) => s.clientProfile,

    );

    final isArtisan = profile?.isArtisan == true;



    return ClientSubPageLayout(

      title: 'Profil',

      subtitle: 'Gérez votre compte',

      onRefresh: () => context.read<AppState>().refresh(),

      child: Column(

        children: [

          _ProfileHeader(

            name: profile?.name ?? 'Utilisateur',

            phone: profile?.phone ?? '',

            email: profile?.email ?? '',

            location: profile?.location ?? 'Ouagadougou',

            onEdit: () => openProfilePage(

              context,

              const EditProfileScreen(isArtisan: false),

            ),

          ),

          SizedBox(height: width * 0.035),

          if (!isArtisan)
            ArtisanCtaBanner(

              inProfile: true,

              onAddBusiness: onBecomeArtisan,

            ),

          if (!isArtisan) SizedBox(height: width * 0.035),

          ProfileMenuGroup(

            items: [

              ProfileMenuItem(

                icon: Iconsax.user_edit,

                label: 'Modifier mon profil',

                onTap: () => openProfilePage(

                  context,

                  const EditProfileScreen(isArtisan: false),

                ),

              ),

              ProfileMenuItem(

                icon: Iconsax.setting_2,

                label: 'Paramètres',

                onTap: () => openProfilePage(context, const SettingsScreen()),

              ),

            ],

          ),

          SizedBox(height: width * 0.025),

          ProfileMenuGroup(

            items: [

              ProfileMenuItem(

                icon: Iconsax.shop,

                label: isArtisan ? 'Accéder à l\'espace artisan' : 'Devenir artisan',

                highlight: true,

                onTap: onBecomeArtisan,

              ),

              ProfileMenuItem(

                icon: Iconsax.message_question,

                label: 'Aide & support',

                onTap: () => openProfilePage(context, const HelpSupportScreen()),

              ),

              ProfileMenuItem(

                icon: Iconsax.info_circle,

                label: 'À propos',

                onTap: () => openProfilePage(context, const AboutScreen()),

              ),

            ],

          ),

          SizedBox(height: width * 0.025),

          Selector<AppState, bool>(
            selector: (_, s) => s.isLoggedIn,
            builder: (context, loggedIn, _) {
              return ProfileMenuGroup(
                items: [
                  if (!loggedIn)
                    ProfileMenuItem(
                      icon: Iconsax.login,
                      label: 'Se connecter',
                      highlight: true,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LoginScreen(
                            onSuccess: () => context.read<AppState>().refresh(),
                          ),
                        ),
                      ),
                    )
                  else
                    ProfileMenuItem(
                      icon: Iconsax.logout,
                      label: 'Déconnexion',
                      isDestructive: true,
                      onTap: () => handleLogout(context, onDone: onLogout),
                    ),
                ],
              );
            },
          ),

        ],

      ),

    );

  }

}



class _ProfileHeader extends StatelessWidget {

  const _ProfileHeader({

    required this.name,

    required this.phone,

    required this.email,

    required this.location,

    required this.onEdit,

  });



  final String name;

  final String phone;

  final String email;

  final String location;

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

              Container(

                width: width * 0.18,

                height: width * 0.18,

                decoration: BoxDecoration(

                  shape: BoxShape.circle,

                  color: AppColors.lightGreen,

                  border: Border.all(color: AppColors.primaryGreen, width: 2),

                ),

                child: Icon(

                  Iconsax.profile_circle,

                  color: AppColors.primaryGreen,

                  size: width * 0.09,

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

