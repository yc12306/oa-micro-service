package com.oa.system.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.oa.common.annotation.OperLog;
import com.oa.common.constant.OperLogConstants;
import com.oa.common.exception.BusinessException;
import com.oa.system.dto.RoleSaveRequest;
import com.oa.system.entity.SysRole;
import com.oa.system.entity.SysUserRole;
import com.oa.system.mapper.SysRoleMapper;
import com.oa.system.mapper.SysUserRoleMapper;
import com.oa.system.vo.RoleVO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SysRoleService {

    private final SysRoleMapper roleMapper;
    private final SysUserRoleMapper userRoleMapper;
    private final DataScopeService dataScopeService;

    /**
     * 查询所有角色列表（显示所有角色，包括停用状态）
     * @return 角色列表
     */
    public List<RoleVO> listRoles() {
        List<SysRole> roles = roleMapper.selectList(
                new LambdaQueryWrapper<SysRole>()
                        .eq(SysRole::getDelFlag, 0)  // 只过滤删除标志
                        .orderByAsc(SysRole::getOrderNum)
        );
        return roles.stream().map(this::toVO).collect(Collectors.toList());
    }

    public RoleVO getRoleById(Long id) {
        SysRole role = roleMapper.selectById(id);
        if (role == null) {
            throw new BusinessException("角色不存在");
        }
        return toVO(role);
    }

    @OperLog(title = "角色管理", businessType = OperLogConstants.TYPE_INSERT)
    @Transactional(rollbackFor = Exception.class)
    public void createRole(RoleSaveRequest request) {
        dataScopeService.checkAdmin();
        checkRoleKeyUnique(request.getRoleKey(), null);
        SysRole role = new SysRole();
        role.setRoleName(request.getRoleName());
        role.setRoleKey(request.getRoleKey());
        role.setStatus(request.getStatus() == null ? 0 : request.getStatus());
        role.setCreateTime(LocalDateTime.now());
        role.setUpdateTime(LocalDateTime.now());
        roleMapper.insert(role);
    }

    @OperLog(title = "角色管理", businessType = OperLogConstants.TYPE_UPDATE)
    @Transactional(rollbackFor = Exception.class)
    public void updateRole(RoleSaveRequest request) {
        dataScopeService.checkAdmin();
        if (request.getId() == null) {
            throw new BusinessException("角色ID不能为空");
        }
        SysRole exist = roleMapper.selectById(request.getId());
        if (exist == null) {
            throw new BusinessException("角色不存在");
        }
        checkRoleKeyUnique(request.getRoleKey(), request.getId());
        SysRole role = new SysRole();
        role.setId(request.getId());
        role.setRoleName(request.getRoleName());
        role.setRoleKey(request.getRoleKey());
        if (request.getStatus() != null) {
            role.setStatus(request.getStatus());
        }
        role.setUpdateTime(LocalDateTime.now());
        roleMapper.updateById(role);
    }

    @OperLog(title = "角色管理", businessType = OperLogConstants.TYPE_DELETE)
    @Transactional(rollbackFor = Exception.class)
    public void deleteRole(Long id) {
        dataScopeService.checkAdmin();
        if (roleMapper.selectById(id) == null) {
            throw new BusinessException("角色不存在");
        }
        Long count = userRoleMapper.selectCount(
                new LambdaQueryWrapper<SysUserRole>()
                        .eq(SysUserRole::getRoleId, id)
        );
        if (count != null && count > 0) {
            throw new BusinessException("角色已分配给用户，无法删除");
        }
        roleMapper.deleteById(id);
    }

    private void checkRoleKeyUnique(String roleKey, Long excludeId) {
        LambdaQueryWrapper<SysRole> wrapper = new LambdaQueryWrapper<SysRole>()
                .eq(SysRole::getRoleKey, roleKey);
        if (excludeId != null) {
            wrapper.ne(SysRole::getId, excludeId);
        }
        Long count = roleMapper.selectCount(wrapper);
        if (count != null && count > 0) {
            throw new BusinessException("角色标识已存在");
        }
    }

    private RoleVO toVO(SysRole role) {
        RoleVO vo = new RoleVO();
        vo.setId(role.getId());
        vo.setRoleName(role.getRoleName());
        vo.setRoleKey(role.getRoleKey());
        vo.setStatus(role.getStatus());
        return vo;
    }
}