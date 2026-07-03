package com.oa.common.domain;

import lombok.Data;

import java.io.Serializable;
import java.util.Set;

@Data
public class LoginUser implements Serializable {

    private Long userId;
    private String username;
    private String nickname;
    private Long deptId;
    private Set<String> roles;
    private String token;
}
