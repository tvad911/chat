import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:client/core/theme/app_colors.dart';
import 'package:client/presentation/auth/bloc/auth_bloc.dart';
import 'package:client/presentation/shared/widgets/user_avatar.dart';

/// Settings screen — profile info, appearance, security, about sections.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final user = state is AuthAuthenticated ? state.user : null;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ─── Profile card ───────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withAlpha(38)),
                ),
                child: Row(
                  children: [
                    UserAvatar(
                      displayName: user?.displayName ?? 'User',
                      size: 64,
                      isOnline: true,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.displayName ?? 'User',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '@${user?.username ?? 'unknown'}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.edit_outlined,
                          color: AppColors.primary),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ─── Account section ────────────────
              _buildSectionHeader('Tài khoản'),
              _buildTile(
                icon: Icons.person_outline,
                title: 'Hồ sơ',
                subtitle: 'Ảnh đại diện, tên hiển thị',
                onTap: () {},
              ),
              _buildTile(
                icon: Icons.qr_code_outlined,
                title: 'Mã QR',
                subtitle: 'Chia sẻ để kết bạn nhanh',
                onTap: () {},
              ),

              const SizedBox(height: 16),

              // ─── Privacy & Security ─────────────
              _buildSectionHeader('Bảo mật'),
              _buildTile(
                icon: Icons.lock_outline,
                title: 'Mã hóa đầu-cuối',
                subtitle: 'Quản lý khoá mã hóa',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.online.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'BẬT',
                    style: TextStyle(
                      color: AppColors.online,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                onTap: () {},
              ),
              _buildTile(
                icon: Icons.phonelink_lock_outlined,
                title: 'Xác thực hai bước',
                subtitle: 'TOTP + Recovery codes',
                onTap: () {},
              ),
              _buildTile(
                icon: Icons.devices_outlined,
                title: 'Thiết bị đăng nhập',
                subtitle: 'Quản lý phiên hoạt động',
                onTap: () {},
              ),
              _buildTile(
                icon: Icons.block_outlined,
                title: 'Chặn & Ẩn',
                subtitle: 'Quản lý danh sách chặn',
                onTap: () {},
              ),

              const SizedBox(height: 16),

              // ─── Appearance ─────────────────────
              _buildSectionHeader('Giao diện'),
              _buildTile(
                icon: Icons.dark_mode_outlined,
                title: 'Chế độ tối',
                subtitle: 'Luôn bật',
                trailing: Switch(
                  value: true,
                  onChanged: (_) {},
                  activeThumbColor: AppColors.primary,
                ),
                onTap: () {},
              ),
              _buildTile(
                icon: Icons.text_fields_outlined,
                title: 'Cỡ chữ',
                subtitle: 'Mặc định',
                onTap: () {},
              ),
              _buildTile(
                icon: Icons.wallpaper_outlined,
                title: 'Hình nền chat',
                subtitle: 'Tùy chỉnh hình nền',
                onTap: () {},
              ),

              const SizedBox(height: 16),

              // ─── Notifications ──────────────────
              _buildSectionHeader('Thông báo'),
              _buildTile(
                icon: Icons.notifications_outlined,
                title: 'Thông báo',
                subtitle: 'Âm thanh, rung, hiển thị',
                onTap: () {},
              ),

              const SizedBox(height: 16),

              // ─── Data & Storage ─────────────────
              _buildSectionHeader('Dữ liệu'),
              _buildTile(
                icon: Icons.storage_outlined,
                title: 'Dung lượng & Dữ liệu',
                subtitle: 'Quản lý bộ nhớ cache',
                onTap: () {},
              ),
              _buildTile(
                icon: Icons.backup_outlined,
                title: 'Sao lưu',
                subtitle: 'Sao lưu mã hóa trên thiết bị',
                onTap: () {},
              ),

              const SizedBox(height: 16),

              // ─── About ─────────────────────────
              _buildSectionHeader('Giới thiệu'),
              _buildTile(
                icon: Icons.info_outline,
                title: 'Về GoShield Chat',
                subtitle: 'v1.0.0 — Zero-Knowledge E2EE',
                onTap: () {},
              ),
              _buildTile(
                icon: Icons.description_outlined,
                title: 'Chính sách bảo mật',
                onTap: () {},
              ),

              const SizedBox(height: 24),

              // ─── Logout ─────────────────────────
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error.withAlpha(80)),
                ),
                child: ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.error),
                  title: const Text(
                    'Đăng xuất',
                    style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.bgCard,
                        title: const Text('Đăng xuất?'),
                        content: const Text(
                            'Bạn sẽ cần đăng nhập lại để sử dụng ứng dụng.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Hủy'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              context.read<AuthBloc>().add(const AuthLogoutRequested());
                            },
                            child: const Text('Đăng xuất',
                                style: TextStyle(color: AppColors.error)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        subtitle: subtitle != null
            ? Text(subtitle,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13))
            : null,
        trailing: trailing ??
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: onTap,
      ),
    );
  }
}
