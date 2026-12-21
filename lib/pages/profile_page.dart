import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/providers/auth_provider.dart';
import 'package:test1/core/utils/app_toast.dart';
import 'package:test1/providers/avatar_provider.dart';
import 'package:test1/providers/profile_provider.dart';
import 'package:test1/data/profile_model.dart';
import 'package:test1/theme/theme_extensions.dart';
import 'package:test1/widgets/profile_load_status.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  ProfileModel? get profile => ref.read(profileProvider).asData?.value;

  String get name {
    final fullName = profile?.name.trim() ?? '';

    if (fullName.isEmpty) return 'User';

    return fullName[0].toUpperCase() + fullName.substring(1);
  }

  String get email => profile?.email ?? '';

  DateTime? get createdAt => profile?.createdAt;

  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 100),
          child: Column(
            children: [
              profileAsync.when(
                skipLoadingOnReload: false,
                skipLoadingOnRefresh: false,
                data: (_) => _buildProfileHeader(),
                loading: () => const ProfileLoadStatus(),
                error: (error, _) => ProfileLoadStatus(
                  error: error,
                  onRetry: () => ref.invalidate(profileProvider),
                ),
              ),
              SizedBox(height: 20),
              if (profileAsync.asData != null) Padding(
                padding: const EdgeInsets.all(15.0),
                child: Card(
                  color: context.colors.surfaceContainer,
                  elevation: 6,
                  shadowColor: context.colors.shadow.withValues(alpha: 0.4),
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(10),
                    child: _buildUserInfoCard(),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(left: 15, right: 15, bottom: 5, child: _buildLogOutButton()),
      ],
    );
  }

  _buildProfileHeader() {
    return Container(
      clipBehavior: Clip.antiAlias,
      width: double.infinity,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      padding: EdgeInsets.all(30),
      child: Column(
        children: [
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.primary.withValues(alpha: 0.5), width: 7),
            ),
            child: ClipOval(
              child: ref
                  .watch(avatarProvider)
                  .when(
                    data: (file) => file != null
                        ? Image.file(file, fit: BoxFit.cover)
                        : Image.asset(
                            'assets/image/default_avatar.png',
                            fit: BoxFit.cover,
                          ),
                    loading: () => Image.asset(
                      'assets/image/default_avatar.png',
                      fit: BoxFit.cover,
                    ),
                    error: (_, _) => Image.asset(
                      'assets/image/default_avatar.png',
                      fit: BoxFit.cover,
                    ),
                  ),
            ),
          ),
          const SizedBox(height: 12),
          Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: context.textStyles.headlineMedium,
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      Icon(Icons.email, color: context.colors.onSurfaceVariant),
                      SizedBox(width: 10),
                      Text(
                        email,
                        style: TextStyle(fontSize: 15, color: context.colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
          ),
        ],
      ),
    );
  }

  _buildUserInfoCard() {
    return Column(
      children: [
        _buildInfoRow("Full Name", Icons.person, name),
        SizedBox(height: 15),
        _buildInfoRow("Email", Icons.email, email),
        SizedBox(height: 15),
        _buildInfoRow(
          "Joined",
          Icons.calendar_month_outlined,
          createdAt?.toLocal().toString().split(' ').first ?? '',
        ),
      ],
    );
  }

  _buildInfoRow(String label, IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 10.0, left: 10),
      child: Row(
        children: [
          Icon(icon, color: context.colors.onSurfaceVariant, size: 30),
          SizedBox(width: 15),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(fontSize: 17, color: context.colors.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.start,
              softWrap: true,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  _buildLogOutButton() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.error,
          borderRadius: BorderRadiusGeometry.circular(10),
        ),
        child: MaterialButton(
          height: 50,
          minWidth: double.infinity,
          onPressed: isLoading ? null : _logout,
          child: isLoading
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: context.colors.onError,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, color: context.colors.onError),
                    SizedBox(width: 10),
                    Text(
                      "Log Out",
                      style: TextStyle(fontSize: 17, color: context.colors.onError),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    if (isLoading) return;
    setState(() {
      isLoading = true;
    });
    try {
      await ref.read(authProvider.notifier).logout();
    } catch (error) {
      if (mounted)
        AppToast.showError(context: context, message: error.toString());
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
