package com.oa.system.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.oa.system.dto.ApprovalHandleDTO;
import com.oa.system.dto.ApprovalSubmitDTO;
import com.oa.system.entity.SysApproval;
import com.oa.system.vo.ApprovalVO;

/**
 * 审批管理服务接口
 */
public interface SysApprovalService {

    /**
     * 提交申请
     * @param dto 申请提交参数
     */
    void submitApproval(ApprovalSubmitDTO dto);

    /**
     * 处理审批（通过/驳回）
     * @param dto 审批处理参数
     */
    void handleApproval(ApprovalHandleDTO dto);

    /**
     * 撤销申请
     * @param id 申请ID
     */
    void revokeApproval(Long id);

    /**
     * 获取我的申请列表（普通员工）
     * @param page 分页参数
     * @return 申请分页数据
     */
    IPage<ApprovalVO> getMyApprovals(Page<SysApproval> page);

    /**
     * 获取本部门待审批申请列表（部门经理）
     * @param page 分页参数
     * @return 申请分页数据
     */
    IPage<ApprovalVO> getDeptPendingApprovals(Page<SysApproval> page);

    /**
     * 获取所有申请列表（管理员）
     * @param page 分页参数
     * @return 申请分页数据
     */
    IPage<ApprovalVO> getAllApprovals(Page<SysApproval> page);
}