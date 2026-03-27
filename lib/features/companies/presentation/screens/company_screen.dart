import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';
import '../controllers/company_controller.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/models/dashboard_tab.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/localization/localization_controller.dart';
import '../../../branches/presentation/screens/branches_list_screen.dart';

// ── Sidebar Navigation Item Models ────────────────────────────────────────────

abstract class _SidebarNode {
  final String label;
  final IconData icon;

  const _SidebarNode({required this.label, required this.icon});
}

class _SidebarGroup extends _SidebarNode {
  final List<_SidebarLeaf> children;

  const _SidebarGroup({
    required super.label,
    required super.icon,
    required this.children,
  });
}

class _SidebarLeaf extends _SidebarNode {
  final String id;
  final Widget view;

  const _SidebarLeaf({
    required this.id,
    required super.label,
    required super.icon,
    required this.view,
  });
}

// ── Main Company Screen ────────────────────────────────────────────────────────

class CompanyScreen extends GetView<CompanyController> {
  const CompanyScreen({super.key});

  static const _sidebarWidth = 260.0;
  static const _sidebarColor = Color(0xFF0A1628);
  static const _sidebarAccent = Color(0xFF1565C0);
  static const _sidebarHover = Color(0xFF1E3A5F);

  @override
  Widget build(BuildContext context) {
    // Generate Sidebar Structure
    final menuStructure = <_SidebarNode>[
      _SidebarGroup(
        label: 'إعدادات الشركة',
        icon: Icons.business,
        children: [
          _SidebarLeaf(
            id: 'overview',
            label: 'نظرة عامة',
            icon: Icons.dashboard_outlined,
            view: _CompanyOverviewPanel(controller: controller),
          ),
          const _SidebarLeaf(
            id: 'branches',
            label: 'الفروع',
            icon: Icons.account_tree_outlined,
            view: BranchesListScreen(isInspectionMode: true),
          ),
          _SidebarLeaf(
            id: 'users',
            label: 'المستخدمون',
            icon: Icons.people_outline,
            view: const _PlaceholderPanel(label: 'المستخدمون', icon: Icons.people),
          ),
        ],
      ),
      _SidebarGroup(
        label: 'المبيعات',
        icon: Icons.point_of_sale,
        children: [
          _SidebarLeaf(
            id: 'add_invoice',
            label: 'إضافة فاتورة بيع',
            icon: Icons.add_shopping_cart,
            view: const _PlaceholderPanel(label: 'إضافة فاتورة بيع', icon: Icons.add_shopping_cart),
          ),
          _SidebarLeaf(
            id: 'manage_invoices',
            label: 'إدارة فواتير البيع',
            icon: Icons.receipt_long,
            view: const _PlaceholderPanel(label: 'إدارة فواتير البيع', icon: Icons.receipt_long),
          ),
          _SidebarLeaf(
            id: 'add_return',
            label: 'إضافة مرتجع مبيعات',
            icon: Icons.assignment_return,
            view: const _PlaceholderPanel(label: 'إضافة مرتجع مبيعات', icon: Icons.assignment_return),
          ),
          _SidebarLeaf(
            id: 'manage_returns',
            label: 'إدارة مرتجعات المبيعات',
            icon: Icons.history,
            view: const _PlaceholderPanel(label: 'إدارة مرتجعات المبيعات', icon: Icons.history),
          ),
        ],
      ),
    ];

    // Open "overview" tab by default if empty
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.openTabs.isEmpty) {
        controller.openTab(DashboardTab(
          id: 'overview',
          title: 'نظرة عامة',
          icon: Icons.dashboard,
          view: _CompanyOverviewPanel(controller: controller),
        ));
      }
    });

    return Scaffold(
      body: Row(
        children: [
          // ── Sidebar ────────────────────────────────────────────────────────
          Container(
            width: _sidebarWidth,
            color: _sidebarColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSidebarHeader(context),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    children: [
                      _buildSectionLabel('القائمة الرئيسية'),
                      ...menuStructure.map((node) => _buildMenuNode(context, node)),
                    ],
                  ),
                ),
                _buildSidebarFooter(context),
              ],
            ),
          ),

          // ── Main Content Area ──────────────────────────────────────────────
          Expanded(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: Obx(() {
                    if (controller.openTabs.isEmpty) {
                      return _buildEmptyWorkspace();
                    }
                    return IndexedStack(
                      index: controller.activeTabIndex.value,
                      children: controller.openTabs.map((t) => t.view).toList(),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Sidebar Rendering ────────────────────────────────────────────────────────

  Widget _buildMenuNode(BuildContext context, _SidebarNode node) {
    if (node is _SidebarLeaf) {
      return _SidebarNavTile(
        item: node,
        isSelected: false, // Could highlight if we want to sync with tabs
        onTap: () {
          controller.openTab(DashboardTab(
            id: node.id,
            title: node.label,
            icon: node.icon,
            view: node.view,
          ));
        },
        hoverColor: _sidebarHover,
        accentColor: _sidebarAccent,
      );
    } else if (node is _SidebarGroup) {
      return Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          collapsedIconColor: Colors.white70,
          iconColor: Colors.white,
          leading: Icon(node.icon, size: 20, color: Colors.blue[300]),
          title: Text(
            node.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          childrenPadding: const EdgeInsets.only(right: 16),
          children: node.children.map((child) => _buildMenuNode(context, child)).toList(),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildSidebarHeader(BuildContext context) {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0A1628)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Obx(() {
        final company = controller.myCompany.value;
        final name = company?.name ?? 'شركتي';
        final initial = name.isNotEmpty ? name[0].toUpperCase() : 'ش';

        return Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              alignment: Alignment.center,
              child: Text(initial,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                  Text(
                    company?.businessType ?? 'لوحة التحكم',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6, left: 12, right: 12),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.35),
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSidebarFooter(BuildContext context) {
    return Column(
      children: [
        const Divider(color: Colors.white12, height: 1),
        Obx(() => _SidebarActionTile(
          icon: Icons.language,
          label: LocalizationController.to.isArabic ? 'English' : 'عربي',
          color: Colors.lightBlueAccent,
          onTap: () => LocalizationController.to.toggleLanguage(),
        )),
        _SidebarActionTile(
          icon: Icons.logout_rounded,
          label: 'تسجيل الخروج',
          color: Colors.redAccent,
          onTap: () async {
            final confirm = await Get.dialog<bool>(
              AlertDialog(
                title: const Text('تأكيد تسجيل الخروج'),
                content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
                actions: [
                  TextButton(onPressed: () => Get.back(result: false), child: const Text('إلغاء')),
                  ElevatedButton(
                    onPressed: () => Get.back(result: true),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    child: const Text('خروج', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
            if (confirm == true) {
              await Get.find<AuthController>().logout();
            }
          },
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  // ── Top Bar with Tabs ────────────────────────────────────────────────────────

  Widget _buildTopBar(BuildContext context) {
    return Container(
      height: 50,
      color: Colors.grey.shade100,
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: Obx(() => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(
                  controller.openTabs.length,
                  (index) {
                    final tab = controller.openTabs[index];
                    final isActive = index == controller.activeTabIndex.value;
                    return GestureDetector(
                      onTap: () => controller.activeTabIndex.value = index,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        margin: const EdgeInsets.only(top: 8, right: 2, left: 2),
                        decoration: BoxDecoration(
                          color: isActive ? Colors.white : Colors.grey.shade300,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                          border: Border.all(color: Colors.grey.shade400, width: 0.5),
                        ),
                        child: Row(
                          children: [
                            Icon(tab.icon, size: 16, color: isActive ? Theme.of(context).primaryColor : Colors.grey.shade700),
                            const SizedBox(width: 8),
                            Text(
                              tab.title,
                              style: TextStyle(
                                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                                color: isActive ? Colors.black : Colors.black87,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 12),
                            InkWell(
                              onTap: () => controller.closeTab(tab.id),
                              hoverColor: Colors.red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(50),
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Icon(Icons.close, size: 14, color: Colors.grey.shade600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            )),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.minimize, size: 18),
                onPressed: () async => await windowManager.minimize(),
                tooltip: 'Minimize',
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () async => await windowManager.close(),
                hoverColor: Colors.red.withValues(alpha: 0.1),
                tooltip: 'Close',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWorkspace() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.workspaces_outline, size: 100, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('مساحة العمل فارغة', 
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          Text('اختر نافذة من القائمة الجانبية للبدء', 
            style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}

// ── Sidebar Nav Tile ───────────────────────────────────────────────────────────

class _SidebarNavTile extends StatefulWidget {
  final _SidebarLeaf item;
  final bool isSelected;
  final VoidCallback onTap;
  final Color hoverColor;
  final Color accentColor;

  const _SidebarNavTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.hoverColor,
    required this.accentColor,
  });

  @override
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.isSelected;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? widget.accentColor
                : _isHovered
                    ? widget.hoverColor
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                widget.item.icon,
                size: 16,
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 12),
              Text(
                widget.item.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.75),
                ),
              ),
              if (selected) ...[
                const Spacer(),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SidebarActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      hoverColor: color.withValues(alpha: 0.08),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 14),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

// ── Placeholder & Content Panels ──────────────────────────────────────────────

class _PlaceholderPanel extends StatelessWidget {
  final String label;
  final IconData icon;

  const _PlaceholderPanel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon,
                  size: 56,
                  color: const Color(0xFF1565C0).withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 24),
            Text(label,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B))),
            const SizedBox(height: 8),
            Text('هذا القسم قيد الإنشاء وسيكون متاحاً قريباً',
                style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }
}

class _CompanyOverviewPanel extends StatelessWidget {
  final CompanyController controller;

  const _CompanyOverviewPanel({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isFetching.value && controller.myCompany.value == null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.error.isNotEmpty) {
        return ErrorView(
          message: controller.error.value,
          onRetry: controller.fetchMyCompany,
        );
      }
      if (controller.myCompany.value == null) {
        return _buildEmptyState(context);
      }
      return _buildCompanyDashboard(context, controller.myCompany.value!);
    });
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('لم يتم إعداد الشركة بعد',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                Get.dialog(const Dialog(
                  child: SizedBox(
                    width: 600,
                    height: 500,
                    child: Placeholder(), // Would be CompanyFormScreen in dialog mode
                  ),
                ));
              },
              icon: const Icon(Icons.add_business),
              label: const Text('إنشاء الشركة الآن'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanyDashboard(BuildContext context, company) {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(radius: 36, backgroundColor: Colors.white24, child: Text(company.name![0].toUpperCase(), style: const TextStyle(fontSize: 32, color: Colors.white))),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(company.name ?? '', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        Text(company.businessType ?? '', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _StatCard(icon: Icons.account_tree, label: 'الفروع', value: company.hasBranches ? 'مفعّل' : 'غير مفعّل')),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(icon: Icons.inventory_2, label: 'المخزون', value: company.manageInventory ? 'مفعّل' : 'غير مفعّل')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatCard({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
      child: Row(
        children: [
          Icon(icon, size: 28, color: const Color(0xFF1565C0)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }
}
