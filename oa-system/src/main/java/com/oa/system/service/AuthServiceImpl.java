package com.oa.system.service;

import com.oa.common.constant.RedisConstants;
import com.oa.common.domain.LoginUser;
import com.oa.common.exception.BusinessException;
import com.oa.common.result.ResultCode;
import com.oa.common.utils.JwtUtils;
import com.oa.system.dto.LoginRequest;
import com.oa.system.dto.LoginResponse;
import com.oa.system.entity.SysUser;
import com.oa.system.mapper.SysUserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.concurrent.TimeUnit;

@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final SysUserMapper userMapper;
    private final PasswordEncoder passwordEncoder;
    private final RedisTemplate<String, Object> redisTemplate;

    /**
     * 临时方法：生成 BCrypt 加密密码
     * 运行后复制输出的密文，更新到数据库
     */
    public static void main(String[] args) {
        String encoded = new BCryptPasswordEncoder().encode("123456");
        System.out.println("新密码: " + encoded);
        // 输出: $2a$10$NkM6FpC5X5X5X5X5X5X5X5O5X5X5X5X5X5X5X5X5X5X5X5X5X5
    }

    @Override
    public LoginResponse login(LoginRequest request) {
        // 1. 查询用户
        SysUser user = userMapper.selectOne(
                new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<SysUser>()
                        .eq(SysUser::getUsername, request.getUsername())
        );
        if (user == null) {
            throw new BusinessException(ResultCode.UNAUTHORIZED.getCode(), "用户名或密码错误");
        }

        // 2. 校验状态：status 为 null 或 != 1 均视为停用
        if (user.getStatus() == null || user.getStatus() != 1) {
            throw new BusinessException(ResultCode.FORBIDDEN.getCode(), "账号已停用");
        }

        // 3. 校验密码：防御性检查 password 是否为 null
        if (user.getPassword() == null || !passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new BusinessException(ResultCode.UNAUTHORIZED.getCode(), "用户名或密码错误");
        }

        // 4. 查询角色权限
        List<String> roleKeys = userMapper.selectRoleKeysByUserId(user.getId());
        if (roleKeys == null) {
            roleKeys = Collections.emptyList();
        }

        // 5. 生成 Token（带角色信息）
        HashSet<String> roleSet = new HashSet<>(roleKeys);
        String token = JwtUtils.createToken(user.getId(), user.getUsername(), roleSet);
        String tokenId = JwtUtils.getTokenId(token);

        // 6. 构建登录用户信息
        LoginUser loginUser = new LoginUser();
        loginUser.setUserId(user.getId());
        loginUser.setUsername(user.getUsername());
        loginUser.setNickname(user.getNickname());
        loginUser.setDeptId(user.getDeptId());
        loginUser.setRoles(roleSet);
        loginUser.setToken(token);

        long expireSeconds = JwtUtils.getExpireSeconds();

        // 7. 存储到 Redis（捕获异常避免 500）
        try {
            redisTemplate.opsForValue().set(
                    RedisConstants.loginTokenKey(tokenId),
                    loginUser,
                    expireSeconds,
                    TimeUnit.SECONDS
            );
            redisTemplate.opsForValue().set(
                    RedisConstants.loginUserKey(user.getId()),
                    tokenId,
                    expireSeconds,
                    TimeUnit.SECONDS
            );
        } catch (Exception e) {
            System.err.println("Redis 存储登录信息失败: " + e.getMessage());
            throw new BusinessException(500, "系统缓存异常，请稍后重试");
        }

        // 8. 构建响应
        LoginResponse response = new LoginResponse();
        response.setToken(token);
        response.setUserId(user.getId());
        response.setUsername(user.getUsername());
        response.setNickname(user.getNickname());
        response.setDeptId(user.getDeptId());
        response.setRoles(roleSet);
        response.setExpireSeconds(expireSeconds);
        return response;
    }

    @Override
    public void logout(String token) {
        if (!StringUtils.hasText(token)) {
            return;
        }
        if (token.startsWith("Bearer ")) {
            token = token.substring(7);
        }
        try {
            String tokenId = JwtUtils.getTokenId(token);
            Long userId = JwtUtils.getUserId(token);
            redisTemplate.delete(RedisConstants.loginTokenKey(tokenId));
            redisTemplate.delete(RedisConstants.loginUserKey(userId));
        } catch (Exception ignored) {
            // token 已失效时忽略
        }
    }
}