package com.oa.system.service;

import com.oa.system.dto.UserRoleAssignRequest;
import com.oa.system.dto.UserSaveRequest;
import com.oa.system.vo.UserVO;

import java.util.List;

public interface SysUserService {

    List<UserVO> listUsers(String username, Long deptId);

    UserVO getUserById(Long id);

    void createUser(UserSaveRequest request);

    void updateUser(UserSaveRequest request);

    void deleteUser(Long id);

    void assignRoles(UserRoleAssignRequest request);
    void updatePassword(Long userId, String oldPassword, String newPassword);
}
