package com.oa.system.dto;

import lombok.Data;

import java.util.Set;

@Data
public class LoginResponse {
    private String token;
    private Long userId;
    private String username;
    private String nickname;
    private Long deptId;
    private Set<String> roles;
    private Set<String> permissions;  // 新增
    private Long expireSeconds;
}