-- =====================================================================
-- common:upload 权限菜单 初始化脚本
-- 项目：RuoYi-Points 权益平台
-- 用途：为 /common/upload、/common/uploads 上传接口的
--       @PreAuthorize("@ss.hasPermi('common:upload')") 权限标识提供可分配项
-- 说明：
--   1. 本脚本针对 quanyi_system.sys_menu（主键自增，19 列，不含 menu_id）
--   2. 超级管理员(admin, role_id=1) 因逻辑豁免(*:*:*) 无需分配，天然可用
--   3. 其他角色如需上传，需按文末示例为其分配 role_menu
-- 执行方式：整段复制到数据库客户端执行（建议先 SELECT 预览，再执行 INSERT）
-- 日期：2026-11-20
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0. 预览：确认要挂载的父目录（"系统工具"）存在，并查看其 menu_id
--    （若系统工具目录已被移除/改名，可将下方 menu_name/path 替换为实际父级）
-- ---------------------------------------------------------------------
SELECT menu_id, menu_name, parent_id, path, perms
FROM quanyi_system.sys_menu
WHERE menu_name = '系统工具' AND component = 'tool' AND perms = '';

-- ---------------------------------------------------------------------
-- 1. 插入 common:upload 权限按钮（挂在"系统工具"目录下，自增主键）
--    通过子查询定位父级 menu_id，避免写死主键。
-- ---------------------------------------------------------------------
INSERT INTO quanyi_system.sys_menu
    (menu_name, parent_id, order_num, `path`, component, query, route_name,
     is_frame, is_cache, menu_type, visible, status, perms, icon,
     create_by, create_time, update_by, update_time, remark)
SELECT '文件上传', menu_id, 999, '', '', '', '', 1, 0, 'F', '0', '0',
       'common:upload', '#', 'admin', NOW(), '', NULL,
       '文件上传权限（/common/upload、/common/uploads）'
FROM quanyi_system.sys_menu
WHERE menu_name = '系统工具' AND component = 'tool' AND perms = ''
LIMIT 1;

-- ---------------------------------------------------------------------
-- 2. 校验：确认已插入（记录数应为 1）
-- ---------------------------------------------------------------------
SELECT menu_id, menu_name, parent_id, perms
FROM quanyi_system.sys_menu
WHERE perms = 'common:upload';

-- =====================================================================
-- 3.（可选）给指定角色分配该权限
--    将 <role_id> 替换为实际 role_id（如 2=普通角色）
--    admin(role_id=1) 无需执行本段
-- =====================================================================
-- INSERT INTO quanyi_system.sys_role_menu (role_id, menu_id)
-- SELECT <role_id>, menu_id FROM quanyi_system.sys_menu WHERE perms = 'common:upload';
