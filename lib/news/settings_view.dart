import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../utils/theme_controller.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  String _fontSize  = 'Bình thường';
  String _voice     = 'Giọng Nam miền Bắc';
  String _autoPlay  = 'Bật';
  String _aiSummary = 'Tắt';

  @override
  Widget build(BuildContext context) {
    final themeCtrl = context.watch<ThemeController>();

    return Scaffold(
      backgroundColor: context.cBg,
      appBar: AppBar(
        backgroundColor: context.cBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              color: context.cTextHigh, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text('Thiết lập ứng dụng',
            style: TextStyle(
                color: context.cTextHigh,
                fontSize: 17,
                fontWeight: FontWeight.w700)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: context.cDivider),
        ),
      ),
      body: ListView(
        children: [
          _SectionHeader('Tùy chỉnh'),

          _SettingsTile(
            icon: Icons.notifications_outlined,
            label: 'Thông báo',
            onTap: () {},
          ),

          // ── Chế độ nền tối – kết nối ThemeController ──────────
          _SettingsDropTile(
            icon: Icons.nightlight_outlined,
            label: 'Chế độ nền tối',
            value: themeCtrl.displayName,
            options: const ['Bật', 'Tắt', 'Hệ thống'],
            onChanged: (v) => themeCtrl.setFromDisplayName(v),
          ),

          _SettingsDropTile(
            icon: Icons.text_fields,
            label: 'Cỡ chữ nội dung bài viết',
            value: _fontSize,
            options: const ['Nhỏ', 'Bình thường', 'Lớn', 'Rất lớn'],
            onChanged: (v) => setState(() => _fontSize = v),
          ),

          _SettingsDropTile(
            icon: Icons.mic_outlined,
            label: 'Giọng đọc báo nói',
            value: _voice,
            options: const [
              'Giọng Nam miền Bắc',
              'Giọng Nữ miền Bắc',
              'Giọng Nam miền Nam',
              'Giọng Nữ miền Nam',
            ],
            onChanged: (v) => setState(() => _voice = v),
          ),

          _SettingsDropTile(
            icon: Icons.play_arrow_outlined,
            label: 'Tự động phát video',
            value: _autoPlay,
            options: const ['Bật', 'Tắt'],
            onChanged: (v) => setState(() => _autoPlay = v),
          ),

          _SettingsDropTile(
            icon: Icons.auto_awesome_outlined,
            label: 'Tóm tắt nội dung bằng AI',
            value: _aiSummary,
            options: const ['Bật', 'Tắt'],
            onChanged: (v) => setState(() => _aiSummary = v),
          ),

          _SectionHeader('Liên hệ'),

          _SettingsTile(icon: Icons.email_outlined,   label: 'Góp ý ứng dụng',    onTap: () {}),
          _SettingsTile(icon: Icons.info_outline,     label: 'Thông tin tòa soạn', onTap: () {}),
          _SettingsTile(icon: Icons.ad_units_outlined,label: 'Liên hệ quảng cáo',  onTap: () {}),

          _SectionHeader('Ứng dụng'),

          _SettingsTile(
            icon: Icons.phone_android_outlined,
            label: 'Phiên bản',
            trailing: Text('4.6.5',
                style: TextStyle(color: context.cTextLow, fontSize: 14)),
            onTap: null,
          ),
          _SettingsTile(icon: Icons.star_outline,  label: 'Đánh giá ứng dụng',              onTap: () {}),
          _SettingsTile(icon: Icons.shield_outlined,label: 'Chính sách bảo mật thông tin',   onTap: () {}),

          _SectionHeader('Chuyên trang'),

          _SettingsTile(
            icon: Icons.language, label: 'Fica',
            trailing: Text('fica.dantri.com.vn',
                style: TextStyle(color: context.cTextLow, fontSize: 13)),
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.language, label: 'DTiNews',
            trailing: Text('dtinews.dantri.com.vn',
                style: TextStyle(color: context.cTextLow, fontSize: 13)),
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.language, label: 'Nội vụ và xã hội',
            trailing: Text('noivuxahoi.dantri.com.vn',
                style: TextStyle(color: context.cTextLow, fontSize: 13)),
            onTap: () {},
          ),

          _SectionHeader('Theo dõi Dân trí'),

          _SettingsTile(
            iconWidget: const Icon(Icons.facebook, color: Color(0xFF3B5998), size: 22),
            label: 'Facebook',
            trailing: Text('@baodantridientu',
                style: TextStyle(color: context.cTextLow, fontSize: 13)),
            onTap: () {},
          ),
          _SettingsTile(
            iconWidget: const Icon(Icons.smart_display, color: Color(0xFFDB4437), size: 22),
            label: 'Youtube',
            trailing: Text('@baodantri7941',
                style: TextStyle(color: context.cTextLow, fontSize: 13)),
            onTap: () {},
          ),
          _SettingsTile(
            iconWidget: Icon(Icons.music_note, color: context.cTextMed, size: 22),
            label: 'TikTok',
            trailing: Text('@dantri.com.vn',
                style: TextStyle(color: context.cTextLow, fontSize: 13)),
            onTap: () {},
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Container(
        color: context.cSurface,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(title,
            style: TextStyle(
                color: context.cTextLow,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
      );
}

class _SettingsTile extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    this.icon, this.iconWidget,
    required this.label,
    this.trailing, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.cDivider, width: 0.5)),
        ),
        child: Row(
          children: [
            iconWidget ?? Icon(icon, color: context.cTextMed, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(color: context.cTextHigh, fontSize: 15)),
            ),
            if (trailing != null) ...[trailing!, const SizedBox(width: 6)],
            if (onTap != null)
              Icon(Icons.chevron_right, color: context.cTextLow, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SettingsDropTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _SettingsDropTile({
    required this.icon, required this.label,
    required this.value, required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showPicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.cDivider, width: 0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: context.cTextMed, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(color: context.cTextHigh, fontSize: 15)),
            ),
            Text(value,
                style: TextStyle(color: context.cTextLow, fontSize: 14)),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down,
                color: context.cTextLow, size: 20),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cSurface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36, height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            decoration: BoxDecoration(
              color: context.cSurfaceHigh,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ...options.map((o) => ListTile(
                title: Text(o,
                    style: TextStyle(
                      color: o == value ? AppColors.primary : context.cTextHigh,
                      fontWeight: o == value ? FontWeight.w700 : FontWeight.normal,
                    )),
                trailing: o == value
                    ? const Icon(Icons.check, color: AppColors.primary, size: 18)
                    : null,
                onTap: () {
                  onChanged(o);
                  Navigator.pop(context);
                },
              )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}