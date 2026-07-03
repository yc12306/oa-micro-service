package com.oa.system.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.oa.common.context.UserContext;
import com.oa.common.context.UserContextHolder;
import com.oa.system.dto.OperLogRecord;
import com.oa.system.entity.SysOperLog;
import com.oa.system.mapper.SysOperLogMapper;
import com.oa.system.vo.OperLogVO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SysOperLogServiceImpl implements SysOperLogService {

    private final SysOperLogMapper operLogMapper;

    @Override
    public void saveLog(OperLogRecord record) {
        SysOperLog log = new SysOperLog();
        log.setTitle(record.getTitle());
        log.setBusinessType(record.getBusinessType());
        log.setMethod(record.getMethod());
        log.setRequestMethod(record.getRequestMethod());
        log.setOperUserId(record.getOperUserId());
        log.setOperName(record.getOperName());
        log.setDeptId(record.getDeptId());
        log.setOperUrl(record.getOperUrl());
        log.setOperIp(record.getOperIp());
        log.setOperParam(record.getOperParam());
        log.setJsonResult(record.getJsonResult());
        log.setStatus(record.getStatus());
        log.setErrorMsg(record.getErrorMsg());
        log.setOperTime(LocalDateTime.now());
        operLogMapper.insert(log);
    }

    @Override
    public List<OperLogVO> listLogs(String operName, String title) {
        LambdaQueryWrapper<SysOperLog> wrapper = new LambdaQueryWrapper<>();
        UserContext context = UserContextHolder.get();
        if (context != null && !context.isAdmin()) {
            wrapper.eq(SysOperLog::getDeptId, context.getDeptId());
        }
        if (StringUtils.hasText(operName)) {
            wrapper.like(SysOperLog::getOperName, operName);
        }
        if (StringUtils.hasText(title)) {
            wrapper.like(SysOperLog::getTitle, title);
        }
        wrapper.orderByDesc(SysOperLog::getOperTime);
        return operLogMapper.selectList(wrapper).stream().map(log -> {
            OperLogVO vo = new OperLogVO();
            vo.setId(log.getId());
            vo.setTitle(log.getTitle());
            vo.setBusinessType(log.getBusinessType());
            vo.setRequestMethod(log.getRequestMethod());
            vo.setOperUserId(log.getOperUserId());
            vo.setOperName(log.getOperName());
            vo.setDeptId(log.getDeptId());
            vo.setOperUrl(log.getOperUrl());
            vo.setOperIp(log.getOperIp());
            vo.setStatus(log.getStatus());
            vo.setOperTime(log.getOperTime());
            return vo;
        }).collect(Collectors.toList());
    }
}
