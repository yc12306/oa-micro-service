package com.oa.system.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.oa.common.context.UserContext;
import com.oa.common.context.UserContextHolder;
import com.oa.common.exception.BusinessException;
import com.oa.system.entity.SysDept;
import com.oa.system.entity.SysUser;
import com.oa.system.mapper.SysDeptMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 数据权限服务
 * 根据用户角色控制数据访问范围
 */
@Service
@RequiredArgsConstructor
public class DataScopeService {

    private final SysDeptMapper deptMapper;

    /**
     * 判断当前用户是否为管理员
     */
    public boolean isAdmin() {
        UserContext context = UserContextHolder.get();
        return context != null && context.getRoles() != null && context.getRoles().contains("admin");
    }

    /**
     * 🔥 判断当前用户是否为部门经理
     */
    public boolean isManager() {
        UserContext context = UserContextHolder.get();
        return context != null && context.getRoles() != null && context.getRoles().contains("manager");
    }

    /**
     * 检查是否为管理员，不是则抛出异常
     */
    public void checkAdmin() {
        if (!isAdmin()) {
            throw new BusinessException("无权限执行此操作");
        }
    }

    /**
     * 获取当前用户的部门ID，不存在则抛出异常
     */
    public Long requireDeptId() {
        UserContext context = UserContextHolder.require();
        if (context.getDeptId() == null) {
            throw new BusinessException("当前用户未分配部门");
        }
        return context.getDeptId();
    }

    /**
     * 检查是否有权限访问指定部门
     */
    public void checkDeptAccess(Long targetDeptId) {
        if (targetDeptId == null) {
            throw new BusinessException("部门信息不存在");
        }
        if (isAdmin()) {
            return;
        }
        Long userDeptId = requireDeptId();
        if (!userDeptId.equals(targetDeptId)) {
            throw new BusinessException("无权访问该部门数据");
        }
    }

    /**
     * 应用用户部门数据权限到查询条件
     */
    public void applyUserDeptScope(LambdaQueryWrapper<SysUser> wrapper) {
        if (!isAdmin()) {
            wrapper.eq(SysUser::getDeptId, requireDeptId());
        }
    }

    /**
     * 获取当前用户可访问的部门列表
     */
    public List<SysDept> listAccessibleDepts() {
        List<SysDept> all = deptMapper.selectList(
                new LambdaQueryWrapper<SysDept>().eq(SysDept::getStatus, 0)
        );
        if (isAdmin()) {
            return all;
        }
        Long deptId = requireDeptId();
        Set<Long> allowed = new HashSet<>();
        allowed.add(deptId);
        collectDescendants(all, deptId, allowed);
        return all.stream().filter(d -> allowed.contains(d.getId())).collect(Collectors.toList());
    }

    /**
     * 检查是否有权限管理指定部门
     */
    public void checkDeptManageable(Long deptId) {
        if (isAdmin()) {
            return;
        }
        Long userDeptId = requireDeptId();
        Set<Long> allowed = new HashSet<>();
        allowed.add(userDeptId);
        List<SysDept> all = deptMapper.selectList(new LambdaQueryWrapper<>());
        collectDescendants(all, userDeptId, allowed);
        if (!allowed.contains(deptId)) {
            throw new BusinessException("无权操作该部门");
        }
    }

    /**
     * 递归收集部门及其所有子部门
     */
    private void collectDescendants(List<SysDept> all, Long parentId, Set<Long> allowed) {
        for (SysDept dept : all) {
            if (parentId.equals(dept.getParentId())) {
                allowed.add(dept.getId());
                collectDescendants(all, dept.getId(), allowed);
            }
        }
    }
}