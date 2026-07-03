package com.oa.system.service;

import com.oa.system.dto.DeptSaveRequest;
import com.oa.system.vo.DeptTreeVO;

import java.util.List;

public interface SysDeptService {

    List<DeptTreeVO> getDeptTree();

    DeptTreeVO getDeptById(Long id);

    void createDept(DeptSaveRequest request);

    void updateDept(DeptSaveRequest request);

    void deleteDept(Long id);
}
