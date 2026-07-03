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
import java.util.stream.Collectors;  // 添加这行

@Service
@RequiredArgsConstructor
public class DataScopeService {

    private final SysDeptMapper deptMapper;

    public boolean isAdmin() {
        UserContext context = UserContextHolder.get();
        return context != null && context.getRoles() != null && context.getRoles().contains("admin");
    }

    public void checkAdmin() {
        if (!isAdmin()) {
            throw new BusinessException("无权限执行此操作");
        }
    }

    public Long requireDeptId() {
        UserContext context = UserContextHolder.require();
        if (context.getDeptId() == null) {
            throw new BusinessException("当前用户未分配部门");
        }
        return context.getDeptId();
    }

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

    public void applyUserDeptScope(LambdaQueryWrapper<SysUser> wrapper) {
        if (!isAdmin()) {
            wrapper.eq(SysUser::getDeptId, requireDeptId());
        }
    }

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

    private void collectDescendants(List<SysDept> all, Long parentId, Set<Long> allowed) {
        for (SysDept dept : all) {
            if (parentId.equals(dept.getParentId())) {
                allowed.add(dept.getId());
                collectDescendants(all, dept.getId(), allowed);
            }
        }
    }
}