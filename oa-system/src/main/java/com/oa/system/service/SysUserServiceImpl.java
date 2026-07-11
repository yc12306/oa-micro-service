package com.oa.system.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.oa.common.annotation.OperLog;
import com.oa.common.constant.OperLogConstants;
import com.oa.common.exception.BusinessException;
import com.oa.system.dto.UserRoleAssignRequest;
import com.oa.system.dto.UserSaveRequest;
import com.oa.system.entity.SysDept;
import com.oa.system.entity.SysRole;
import com.oa.system.entity.SysUser;
import com.oa.system.entity.SysUserRole;
import com.oa.system.mapper.SysDeptMapper;
import com.oa.system.mapper.SysRoleMapper;
import com.oa.system.mapper.SysUserMapper;
import com.oa.system.mapper.SysUserRoleMapper;
import com.oa.system.vo.UserVO;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SysUserServiceImpl implements SysUserService {

    private final SysUserMapper userMapper;
    private final SysUserRoleMapper userRoleMapper;
    private final SysDeptMapper deptMapper;
    private final SysRoleMapper roleMapper;
    private final PasswordEncoder passwordEncoder;
    private final DataScopeService dataScopeService;

    @Override
    public List<UserVO> listUsers(String username, Long deptId) {
        LambdaQueryWrapper<SysUser> wrapper = new LambdaQueryWrapper<>();

        if (StringUtils.hasText(username)) {
            wrapper.like(SysUser::getUsername, username);
        }

        if (deptId != null) {
            if (!dataScopeService.isAdmin()) {
                dataScopeService.checkDeptAccess(deptId);
            }
            wrapper.eq(SysUser::getDeptId, deptId);
        }

        dataScopeService.applyUserDeptScope(wrapper);
        wrapper.orderByDesc(SysUser::getCreateTime);

        List<SysUser> users = userMapper.selectList(wrapper);
        if (users.isEmpty()) {
            return Collections.emptyList();
        }

        return users.stream().map(this::toUserVO).collect(Collectors.toList());
    }

    @Override
    public UserVO getUserById(Long id) {
        SysUser user = userMapper.selectById(id);
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        dataScopeService.checkDeptAccess(user.getDeptId());
        return toUserVO(user);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updatePassword(Long userId, String oldPassword, String newPassword) {
        SysUser user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        if (!passwordEncoder.matches(oldPassword, user.getPassword())) {
            throw new BusinessException("旧密码错误");
        }
        user.setPassword(passwordEncoder.encode(newPassword));
        user.setUpdateTime(LocalDateTime.now());
        userMapper.updateById(user);
    }

    @Override
    @OperLog(title = "用户管理", businessType = OperLogConstants.TYPE_INSERT)
    @Transactional(rollbackFor = Exception.class)
    public void createUser(UserSaveRequest request) {
        dataScopeService.checkDeptAccess(request.getDeptId());

        Long count = userMapper.selectCount(
                new LambdaQueryWrapper<SysUser>().eq(SysUser::getUsername, request.getUsername())
        );
        if (count != null && count > 0) {
            throw new BusinessException("用户名已存在");
        }

        SysUser user = new SysUser();
        user.setUsername(request.getUsername());
        user.setPassword(passwordEncoder.encode(
                StringUtils.hasText(request.getPassword()) ? request.getPassword() : "123456"
        ));
        user.setNickname(request.getNickname());
        user.setEmail(request.getEmail());
        user.setPhone(request.getPhone());
        user.setDeptId(request.getDeptId());
        user.setStatus(request.getStatus() == null ? 0 : request.getStatus());
        user.setCreateTime(LocalDateTime.now());
        user.setUpdateTime(LocalDateTime.now());
        userMapper.insert(user);

        if (!CollectionUtils.isEmpty(request.getRoleIds())) {
            saveUserRoles(user.getId(), request.getRoleIds());
        }
    }

    @Override
    @OperLog(title = "用户管理", businessType = OperLogConstants.TYPE_UPDATE)
    @Transactional(rollbackFor = Exception.class)
    public void updateUser(UserSaveRequest request) {
        if (request.getId() == null) {
            throw new BusinessException("用户ID不能为空");
        }

        SysUser exist = userMapper.selectById(request.getId());
        if (exist == null) {
            throw new BusinessException("用户不存在");
        }

        dataScopeService.checkDeptAccess(exist.getDeptId());
        dataScopeService.checkDeptAccess(request.getDeptId());

        Long count = userMapper.selectCount(
                new LambdaQueryWrapper<SysUser>()
                        .eq(SysUser::getUsername, request.getUsername())
                        .ne(SysUser::getId, request.getId())
        );
        if (count != null && count > 0) {
            throw new BusinessException("用户名已存在");
        }

        SysUser user = new SysUser();
        user.setId(request.getId());
        user.setUsername(request.getUsername());
        if (StringUtils.hasText(request.getPassword())) {
            user.setPassword(passwordEncoder.encode(request.getPassword()));
        }
        user.setNickname(request.getNickname());
        user.setEmail(request.getEmail());
        user.setPhone(request.getPhone());
        user.setDeptId(request.getDeptId());
        if (request.getStatus() != null) {
            user.setStatus(request.getStatus());
        }
        user.setUpdateTime(LocalDateTime.now());
        userMapper.updateById(user);

        if (request.getRoleIds() != null) {
            userRoleMapper.deleteByUserId(request.getId());
            if (!request.getRoleIds().isEmpty()) {
                saveUserRoles(request.getId(), request.getRoleIds());
            }
        }
    }

    @Override
    @OperLog(title = "用户管理", businessType = OperLogConstants.TYPE_DELETE)
    @Transactional(rollbackFor = Exception.class)
    public void deleteUser(Long id) {
        SysUser user = userMapper.selectById(id);
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        dataScopeService.checkDeptAccess(user.getDeptId());
        userMapper.deleteById(id);
        userRoleMapper.deleteByUserId(id);
    }

    @Override
    @OperLog(title = "用户管理", businessType = OperLogConstants.TYPE_GRANT)
    @Transactional(rollbackFor = Exception.class)
    public void assignRoles(UserRoleAssignRequest request) {
        SysUser user = userMapper.selectById(request.getUserId());
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        dataScopeService.checkDeptAccess(user.getDeptId());
        userRoleMapper.deleteByUserId(request.getUserId());
        if (!CollectionUtils.isEmpty(request.getRoleIds())) {
            saveUserRoles(request.getUserId(), request.getRoleIds());
        }
    }

    private void saveUserRoles(Long userId, List<Long> roleIds) {
        for (Long roleId : roleIds) {
            SysUserRole userRole = new SysUserRole();
            userRole.setUserId(userId);
            userRole.setRoleId(roleId);
            userRoleMapper.insert(userRole);
        }
    }

    /**
     * 将 SysUser 转换为 UserVO
     * 🔥 修复：增强部门名称的回退逻辑，确保部门显示正确
     */
    private UserVO toUserVO(SysUser user) {
        UserVO vo = new UserVO();
        vo.setId(user.getId());
        vo.setUsername(user.getUsername());
        vo.setNickname(user.getNickname());
        vo.setEmail(user.getEmail());
        vo.setPhone(user.getPhone());
        vo.setDeptId(user.getDeptId());
        vo.setStatus(user.getStatus());
        vo.setCreateTime(user.getCreateTime());

        // 🔥 修复：增强部门名称的回退逻辑
        if (user.getDeptId() != null) {
            SysDept dept = deptMapper.selectById(user.getDeptId());
            if (dept != null) {
                vo.setDeptName(dept.getDeptName());
            } else {
                // 部门已删除或不存在，设置默认提示
                vo.setDeptName("部门已撤销");
            }
        } else {
            // deptId 为空才是真正的未分配
            vo.setDeptName("未分配");
        }

        List<Long> roleIds = userRoleMapper.selectRoleIdsByUserId(user.getId());
        vo.setRoleIds(roleIds);
        if (!CollectionUtils.isEmpty(roleIds)) {
            List<SysRole> roles = roleMapper.selectBatchIds(roleIds);
            vo.setRoleNames(roles.stream().map(SysRole::getRoleName).collect(Collectors.toList()));
        } else {
            vo.setRoleNames(new ArrayList<>());
        }
        return vo;
    }
}