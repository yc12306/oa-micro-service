package com.oa.system.service;

import com.oa.common.context.UserContext;
import com.oa.common.context.UserContextHolder;
import com.oa.system.entity.SysMenu;
import com.oa.system.mapper.SysMenuMapper;
import com.oa.system.vo.MenuVO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SysMenuService {

    private final SysMenuMapper menuMapper;

    public List<MenuVO> getUserMenuTree() {
        // ========== 调试日志 ==========
        System.out.println("=== 调试菜单 getUserMenuTree ===");
        UserContext context = UserContextHolder.get();
        System.out.println("context: " + context);

        if (context == null) {
            System.out.println("❌ context 为 null");
            return new ArrayList<>();
        }

        if (context.getUserId() == null) {
            System.out.println("❌ userId 为 null");
            return new ArrayList<>();
        }

        Long userId = context.getUserId();
        System.out.println("✅ userId: " + userId);

        List<SysMenu> menus = menuMapper.selectMenusByUserId(userId);
        System.out.println("查询到的菜单数量: " + (menus != null ? menus.size() : 0));
        if (menus != null && !menus.isEmpty()) {
            for (SysMenu menu : menus) {
                System.out.println("  - " + menu.getMenuName() + " (id: " + menu.getId() + ", parentId: " + menu.getParentId() + ")");
            }
        }
        System.out.println("=== 调试结束 ===");
        // ================================

        return buildTree(menus);
    }

    public Set<String> getUserPermissionsByUserId(Long userId) {
        List<SysMenu> menus = menuMapper.selectMenusByUserId(userId);
        return menus.stream()
                .filter(m -> m.getPermission() != null && !m.getPermission().isEmpty())
                .map(SysMenu::getPermission)
                .collect(Collectors.toSet());
    }

    public Set<String> getUserPermissions() {
        UserContext context = UserContextHolder.get();
        if (context == null || context.getUserId() == null) {
            return Collections.emptySet();
        }
        Long userId = context.getUserId();
        List<SysMenu> menus = menuMapper.selectMenusByUserId(userId);
        return menus.stream()
                .filter(m -> m.getPermission() != null && !m.getPermission().isEmpty())
                .map(SysMenu::getPermission)
                .collect(Collectors.toSet());
    }

    public List<MenuVO> getAllMenuTree() {
        List<SysMenu> menus = menuMapper.selectList(null);
        return buildTree(menus);
    }

    /**
     * 🔥 修复：使用 Map 方式构建树，确保子菜单正确挂载
     */
    private List<MenuVO> buildTree(List<SysMenu> menus) {
        List<MenuVO> roots = new ArrayList<>();
        if (menus == null || menus.isEmpty()) {
            System.out.println("❌ buildTree: menus 为空");
            return roots;
        }

        System.out.println("=== buildTree 开始，总数据: " + menus.size() + " ===");

        // 1. 按 id 建立映射
        Map<Long, MenuVO> menuMap = new HashMap<>();
        for (SysMenu menu : menus) {
            MenuVO vo = toVO(menu);
            menuMap.put(vo.getId(), vo);
            System.out.println("  ✅ 添加映射: " + vo.getMenuName() + " (id: " + vo.getId() + ", parentId: " + vo.getParentId() + ")");
        }

        // 2. 构建树
        for (MenuVO vo : menuMap.values()) {
            Long parentId = vo.getParentId();
            if (parentId == null || parentId == 0L) {
                // 顶级节点
                roots.add(vo);
                System.out.println("  📁 顶级节点: " + vo.getMenuName());
            } else {
                // 查找父节点
                MenuVO parent = menuMap.get(parentId);
                if (parent != null) {
                    parent.getChildren().add(vo);
                    System.out.println("  📄 " + vo.getMenuName() + " -> 父级: " + parent.getMenuName());
                } else {
                    // 找不到父级，作为顶级节点
                    roots.add(vo);
                    System.out.println("  ⚠️ " + vo.getMenuName() + " 找不到父级 (parentId: " + parentId + ")，作为顶级节点");
                }
            }
        }

        // 3. 排序
        roots.sort(Comparator.comparing(MenuVO::getOrderNum, Comparator.nullsLast(Integer::compareTo)));
        for (MenuVO root : roots) {
            if (root.getChildren() != null && !root.getChildren().isEmpty()) {
                root.getChildren().sort(Comparator.comparing(MenuVO::getOrderNum, Comparator.nullsLast(Integer::compareTo)));
            }
        }

        System.out.println("=== buildTree 结束，顶级节点: " + roots.size() + " ===");
        for (MenuVO root : roots) {
            System.out.println("  📁 " + root.getMenuName() + " (子菜单数: " + root.getChildren().size() + ")");
            for (MenuVO child : root.getChildren()) {
                System.out.println("      📄 " + child.getMenuName());
            }
        }

        return roots;
    }

    private MenuVO toVO(SysMenu menu) {
        MenuVO vo = new MenuVO();
        vo.setId(menu.getId());
        vo.setParentId(menu.getParentId());
        vo.setMenuName(menu.getMenuName());
        vo.setMenuType(menu.getMenuType());
        vo.setPath(menu.getPath());
        vo.setComponent(menu.getComponent());
        vo.setPermission(menu.getPermission());
        vo.setIcon(menu.getIcon());
        vo.setOrderNum(menu.getOrderNum());
        vo.setStatus(menu.getStatus());
        vo.setChildren(new ArrayList<>());  // ✅ 确保初始化
        return vo;
    }
}