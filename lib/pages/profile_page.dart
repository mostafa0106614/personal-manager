import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/providers/auth_provider.dart';
import 'package:test1/core/utils/app_toast.dart';
import 'package:test1/providers/avatar_provider.dart';
import 'package:test1/providers/profile_provider.dart';
import 'package:test1/data/profile_model.dart';
import 'package:test1/theme/theme_extensions.dart';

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
    ref.watch(profileProvider);
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 100),
          child: Column(
            children: [
              _buildProfileHeader(),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Card(
                  color: Colors.white,
                  elevation: 6,
                  shadowColor: Colors.black.withValues(alpha: 0.4),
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
      height: 260,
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${(name)}",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      Icon(Icons.email, color: Colors.grey),
                      SizedBox(width: 10),
                      Text(
                        "${email} ",
                        style: TextStyle(fontSize: 15, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _buildUserInfoCard() {
    return Column(
      children: [
        _buildInfoRow("Full Name", Icons.person, "${(name)}"),
        SizedBox(height: 15),
        _buildInfoRow("Email", Icons.email, "${email}"),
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
          Icon(icon, color: Colors.grey, size: 30),
          SizedBox(width: 15),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(fontSize: 17, color: Colors.grey),
            ),
          ),
          SizedBox(width: 50),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.start,
              overflow: TextOverflow.ellipsis,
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
          color: Colors.red,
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
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Log Out",
                      style: TextStyle(fontSize: 17, color: Colors.white),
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
