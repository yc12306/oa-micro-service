package com.oa.system.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.oa.common.context.UserContextHolder;
import com.oa.common.exception.BusinessException;
import com.oa.system.dto.ApprovalHandleDTO;
import com.oa.system.dto.ApprovalSubmitDTO;
import com.oa.system.entity.SysApproval;
import com.oa.system.entity.SysDept;
import com.oa.system.entity.SysUser;
import com.oa.system.mapper.SysApprovalMapper;
import com.oa.system.mapper.SysDeptMapper;
import com.oa.system.mapper.SysUserMapper;
import com.oa.system.service.DataScopeService;
import com.oa.system.service.SysApprovalService;
import com.oa.system.vo.ApprovalVO;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 审批管理服务实现类
 */
@Service
@RequiredArgsConstructor
public class SysApprovalServiceImpl implements SysApprovalService {

    private final SysApprovalMapper approvalMapper;
    private final SysUserMapper userMapper;
    private final SysDeptMapper deptMapper;
    private final DataScopeService dataScopeService;

    /**
     * 提交申请
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void submitApproval(ApprovalSubmitDTO dto) {
        SysApproval approval = new SysApproval();
        approval.setTitle(dto.getTitle());
        approval.setType(dto.getType());
        approval.setContent(dto.getContent());
        approval.setReason(dto.getReason());
        approval.setAmount(dto.getAmount());
        approval.setStartTime(dto.getStartTime());
        approval.setEndTime(dto.getEndTime());
        approval.setDays(dto.getDays());
        approval.setStatus(0); // 待审批
        approval.setApplicantId(UserContextHolder.require().getUserId());
        approval.setDeptId(UserContextHolder.require().getDeptId());
        approval.setCreateTime(LocalDateTime.now());
        approval.setUpdateTime(LocalDateTime.now());
        approvalMapper.insert(approval);
    }

    /**
     * 处理审批（通过/驳回）
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void handleApproval(ApprovalHandleDTO dto) {
        SysApproval approval = approvalMapper.selectById(dto.getId());
        if (approval == null) {
            throw new BusinessException("审批记录不存在");
        }
        if (approval.getStatus() != 0) {
            throw new BusinessException("该申请已处理，不可重复审批");
        }

        // 🔥 检查审批权限
        Long currentUserId = UserContextHolder.require().getUserId();

        if (dataScopeService.isAdmin()) {
            // 管理员可以审批所有
        } else if (dataScopeService.requireDeptId() != null) {
            // 部门经理只能审批本部门
            if (!approval.getDeptId().equals(dataScopeService.requireDeptId())) {
                throw new BusinessException("您无权审批其他部门的申请");
            }
        } else {
            throw new BusinessException("您没有审批权限");
        }

        // 更新审批状态
        approval.setStatus(dto.getStatus()); // 1通过 / 2驳回
        approval.setApproverId(currentUserId);
        approval.setApproveTime(LocalDateTime.now());
        approval.setApproveRemark(dto.getApproveRemark());
        approvalMapper.updateById(approval);
    }

    /**
     * 撤销申请（仅申请人可撤销，仅待审批状态）
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void revokeApproval(Long id) {
        SysApproval approval = approvalMapper.selectById(id);
        if (approval == null) {
            throw new BusinessException("审批记录不存在");
        }
        if (approval.getStatus() != 0) {
            throw new BusinessException("仅待审批状态可撤销");
        }
        if (!approval.getApplicantId().equals(UserContextHolder.require().getUserId())) {
            throw new BusinessException("仅申请人可撤销");
        }
        approval.setStatus(3); // 撤销
        approval.setUpdateTime(LocalDateTime.now());
        approvalMapper.updateById(approval);
    }

    /**
     * 获取我的申请列表（普通员工）
     */
    @Override
    public IPage<ApprovalVO> getMyApprovals(Page<SysApproval> page) {
        IPage<SysApproval> approvalPage = approvalMapper.selectPage(page,
                new LambdaQueryWrapper<SysApproval>()
                        .eq(SysApproval::getApplicantId, UserContextHolder.require().getUserId())
                        .orderByDesc(SysApproval::getCreateTime));
        return convertToVOPage(approvalPage);
    }

    /**
     * 🔥 获取本部门所有申请（经理用）- 包括待审批和已审批
     */
    @Override
    public IPage<ApprovalVO> getDeptPendingApprovals(Page<SysApproval> page) {
        // 管理员：查看所有
        if (dataScopeService.isAdmin()) {
            return getAllApprovals(page);
        }

        Long deptId = dataScopeService.requireDeptId();
        if (deptId == null) {
            throw new BusinessException("您未分配部门");
        }

        // 🔥 修改：查询本部门所有申请（包括已审批），按创建时间倒序
        IPage<SysApproval> approvalPage = approvalMapper.selectPage(page,
                new LambdaQueryWrapper<SysApproval>()
                        .eq(SysApproval::getDeptId, deptId)
                        .orderByDesc(SysApproval::getCreateTime));
        return convertToVOPage(approvalPage);
    }

    /**
     * 获取所有申请（管理员用）
     */
    @Override
    public IPage<ApprovalVO> getAllApprovals(Page<SysApproval> page) {
        IPage<SysApproval> approvalPage = approvalMapper.selectPage(page,
                new LambdaQueryWrapper<SysApproval>()
                        .orderByDesc(SysApproval::getCreateTime));
        return convertToVOPage(approvalPage);
    }

    // ========== 转换方法 ==========

    /**
     * 将 SysApproval 分页转换为 ApprovalVO 分页
     */
    private IPage<ApprovalVO> convertToVOPage(IPage<SysApproval> page) {
        List<SysApproval> records = page.getRecords();
        List<ApprovalVO> voList = new ArrayList<>();

        if (records == null || records.isEmpty()) {
            // ✅ 修复：明确指定泛型类型
            Page<ApprovalVO> emptyPage = new Page<>(page.getCurrent(), page.getSize(), page.getTotal());
            emptyPage.setRecords(voList);
            return emptyPage;
        }

        // 1. 收集所有用户ID和部门ID
        Set<Long> userIds = new HashSet<>();
        Set<Long> deptIds = new HashSet<>();

        for (SysApproval approval : records) {
            if (approval.getApplicantId() != null) {
                userIds.add(approval.getApplicantId());
            }
            if (approval.getApproverId() != null) {
                userIds.add(approval.getApproverId());
            }
            if (approval.getDeptId() != null) {
                deptIds.add(approval.getDeptId());
            }
        }

        // 2. 批量查询用户信息
        Map<Long, SysUser> userMap = new HashMap<>();
        if (!userIds.isEmpty()) {
            userMap = userMapper.selectBatchIds(userIds).stream()
                    .collect(Collectors.toMap(SysUser::getId, user -> user));
        }

        // 3. 批量查询部门信息
        Map<Long, SysDept> deptMap = new HashMap<>();
        if (!deptIds.isEmpty()) {
            deptMap = deptMapper.selectBatchIds(deptIds).stream()
                    .collect(Collectors.toMap(SysDept::getId, dept -> dept));
        }

        // 4. 转换为VO
        for (SysApproval approval : records) {
            ApprovalVO vo = new ApprovalVO();
            BeanUtils.copyProperties(approval, vo);

            // 设置申请人信息
            if (approval.getApplicantId() != null) {
                SysUser applicant = userMap.get(approval.getApplicantId());
                if (applicant != null) {
                    vo.setApplicantName(applicant.getUsername());
                    vo.setApplicantNickname(applicant.getNickname());
                }
            }

            // 设置审批人信息
            if (approval.getApproverId() != null) {
                SysUser approver = userMap.get(approval.getApproverId());
                if (approver != null) {
                    vo.setApproverName(approver.getUsername());
                    vo.setApproverNickname(approver.getNickname());
                }
            }

            // 设置部门名称
            if (approval.getDeptId() != null) {
                SysDept dept = deptMap.get(approval.getDeptId());
                if (dept != null) {
                    vo.setDeptName(dept.getDeptName());
                }
            }

            // 设置类型名称
            vo.setTypeName(getTypeName(approval.getType()));

            // 设置状态文本
            vo.setStatusText(getStatusText(approval.getStatus()));

            voList.add(vo);
        }

        // ✅ 修复：明确指定泛型类型
        Page<ApprovalVO> resultPage = new Page<>(page.getCurrent(), page.getSize(), page.getTotal());
        resultPage.setRecords(voList);
        return resultPage;
    }

    /**
     * 获取类型名称
     */
    private String getTypeName(String type) {
        if (type == null) return "未知";
        switch (type) {
            case "leave": return "请假";
            case "expense": return "报销";
            default: return type;
        }
    }

    /**
     * 获取状态文本
     */
    private String getStatusText(Integer status) {
        if (status == null) return "未知";
        switch (status) {
            case 0: return "待审批";
            case 1: return "已通过";
            case 2: return "已驳回";
            case 3: return "已撤销";
            default: return "未知";
        }
    }
}