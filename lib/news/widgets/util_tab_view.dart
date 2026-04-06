import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/util_state_controller.dart';
import '../settings_view.dart';

class UtilTabView extends StatefulWidget {
  final VoidCallback? onLoginTap;
  const UtilTabView({super.key, this.onLoginTap});

  @override
  State<UtilTabView> createState() => _UtilTabViewState();
}

class _UtilTabViewState extends State<UtilTabView> {
  bool _editMode = false;

  @override
  Widget build(BuildContext context) {
    final utilCtrl = context.watch<UtilStateController>();
    final pinned   = utilCtrl.pinned;
    final all      = utilCtrl.items;

    return Scaffold(
      backgroundColor: context.cBg,
      appBar: AppBar(
        backgroundColor: context.cBg,
        elevation: 0,
        toolbarHeight: 52,
        centerTitle: true,
        title: Text('Tiện ích',
            style: TextStyle(
                color: context.cTextHigh,
                fontSize: 17,
                fontWeight: FontWeight.w700)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: context.cDivider),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile row ─────────────────────────────────
            GestureDetector(
              onTap: widget.onLoginTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: context.cSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: context.cSurfaceHigh,
                      child: Icon(Icons.person, color: context.cTextLow, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Text('Đăng nhập',
                        style: TextStyle(
                            color: context.cTextHigh,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Icon(Icons.chevron_right, color: context.cTextLow, size: 22),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Thông báo / Tuỳ chỉnh ───────────────────────
            Row(
              children: [
                Expanded(
                  child: _ActionBtn(
                    icon: Icons.notifications_outlined,
                    label: 'Thông báo',
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionBtn(
                    icon: Icons.settings_outlined,
                    label: 'Tùy chỉnh',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsView()),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Đã ghim ─────────────────────────────────────
            Row(
              children: [
                Text('Đã ghim',
                    style: TextStyle(
                        color: context.cTextHigh,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
                const SizedBox(width: 6),
                Icon(Icons.info_outline, color: context.cTextLow, size: 16),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _editMode = !_editMode),
                  child: Text(
                    _editMode ? 'Xong' : 'Sửa',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (pinned.isEmpty)
              Container(
                height: 80,
                alignment: Alignment.center,
                child: Text('Chưa có tiện ích nào được ghim',
                    style: TextStyle(color: context.cTextLow, fontSize: 13)),
              )
            else
              _UtilGrid(
                items: pinned,
                editMode: _editMode,
                onPinToggle: utilCtrl.togglePin,
              ),

            const SizedBox(height: 24),

            // ── Tất cả tiện ích ─────────────────────────────
            Text('Tất cả tiện ích',
                style: TextStyle(
                    color: context.cTextHigh,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),

            _UtilGrid(
              items: all,
              editMode: _editMode,
              onPinToggle: utilCtrl.togglePin,
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ── Grid ──────────────────────────────────────────────────────────────────────
class _UtilGrid extends StatelessWidget {
  final List<UtilItem> items;
  final bool editMode;
  final void Function(UtilItem) onPinToggle;

  const _UtilGrid({
    required this.items,
    required this.editMode,
    required this.onPinToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 18,
        crossAxisSpacing: 12,
        childAspectRatio: 0.88,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _UtilIconTile(
        item: items[i],
        editMode: editMode,
        onTap: editMode ? () => onPinToggle(items[i]) : () {},
      ),
    );
  }
}

class _UtilIconTile extends StatelessWidget {
  final UtilItem item;
  final bool editMode;
  final VoidCallback onTap;
  const _UtilIconTile({required this.item, required this.editMode, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: context.cSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, color: item.color, size: 28),
              ),
              if (editMode)
                Positioned(
                  top: -6, right: -6,
                  child: Container(
                    width: 20, height: 20,
                    decoration: BoxDecoration(
                      color: item.pinned ? AppColors.primary : context.cSurfaceHigh,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.cBg, width: 1.5),
                    ),
                    child: Icon(
                      item.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                      color: item.pinned ? Colors.white : context.cTextLow,
                      size: 11,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.label,
            style: TextStyle(color: context.cTextMed, fontSize: 11),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Action button ─────────────────────────────────────────────────────────────
class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}