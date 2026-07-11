package com.oa.system.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.oa.system.entity.SysMenu;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

public interface SysMenuMapper extends BaseMapper<SysMenu> {

    /**
     * 根据用户ID查询菜单列表
     */
    @Select("SELECT DISTINCT m.* FROM sys_menu m " +
            "INNER JOIN sys_role_menu rm ON m.id = rm.menu_id " +
            "INNER JOIN sys_user_role ur ON rm.role_id = ur.role_id " +
            "WHERE ur.user_id = #{userId} " +
            "AND m.del_flag = 0 " +
            "AND m.status IN (0, 1) " +
            "ORDER BY m.order_num ASC")
    List<SysMenu> selectMenusByUserId(@Param("userId") Long userId);

    /**
     * 查询所有权限标识
     */
    @Select("SELECT permission FROM sys_menu " +
            "WHERE del_flag = 0 " +
            "AND status = 0 " +
            "AND permission IS NOT NULL AND permission != ''")
    List<String> selectAllPermissions();

    /**
     * 根据用户ID查询权限标识
     */
    @Select("SELECT DISTINCT m.permission FROM sys_menu m " +
            "INNER JOIN sys_role_menu rm ON m.id = rm.menu_id " +
            "INNER JOIN sys_user_role ur ON rm.role_id = ur.role_id " +
            "WHERE ur.user_id = #{userId} " +
            "AND m.del_flag = 0 " +
            "AND m.status = 0 " +
            "AND m.permission IS NOT NULL AND m.permission != ''")
    List<String> selectPermsByUserId(@Param("userId") Long userId);
}