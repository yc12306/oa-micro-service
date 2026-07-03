package com.oa.system.service;

import com.oa.system.dto.OperLogRecord;
import com.oa.system.vo.OperLogVO;

import java.util.List;

public interface SysOperLogService {

    void saveLog(OperLogRecord record);

    List<OperLogVO> listLogs(String operName, String title);
}
