package com.oa.system.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.oa.common.annotation.OperLog;
import com.oa.common.constant.OperLogConstants;
import com.oa.common.exception.BusinessException;
import com.oa.system.dto.DeptSaveRequest;
import com.oa.system.entity.SysDept;
import com.oa.system.entity.SysUser;
import com.oa.system.mapper.SysDeptMapper;
import com.oa.system.mapper.SysUserMapper;
import com.oa.system.vo.DeptTreeVO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SysDeptServiceImpl implements SysDeptService {

    private final SysDeptMapper deptMapper;
    private final SysUserMapper userMapper;
    private final DataScopeService dataScopeService;

    @Override
    public List<DeptTreeVO> getDeptTree() {
        // 获取当前用户可访问的部门列表
        List<SysDept> accessibleDepts = dataScopeService.listAccessibleDepts();

        // 如果用户没有部门权限，返回空
        if (accessibleDepts == null || accessibleDepts.isEmpty()) {
            return new ArrayList<>();
        }

        // 按排序号排序
        accessibleDepts.sort(Comparator.comparing(SysDept::getOrderNum, Comparator.nullsLast(Integer::compareTo)));

        // 转换为树节点
        List<DeptTreeVO> nodes = accessibleDepts.stream().map(this::toTreeVO).collect(Collectors.toList());

        // 构建树形结构
        return buildTree(nodes);
    }

    private List<DeptTreeVO> buildTree(List<DeptTreeVO> nodes) {
        if (CollectionUtils.isEmpty(nodes)) {
            return new ArrayList<>();
        }

        Map<Long, DeptTreeVO> nodeMap = nodes.stream()
                .collect(Collectors.toMap(DeptTreeVO::getId, node -> node));

        List<DeptTreeVO> roots = new ArrayList<>();
        for (DeptTreeVO node : nodes) {
            Long parentId = node.getParentId();
            if (parentId == null || parentId == 0L) {
                roots.add(node);
            } else {
                DeptTreeVO parent = nodeMap.get(parentId);
                if (parent != null) {
                    parent.getChildren().add(node);
                } else {
                    roots.add(node);
                }
            }
        }
        sortTree(roots);
        return roots;
    }

    @Override
    public DeptTreeVO getDeptById(Long id) {
        SysDept dept = deptMapper.selectById(id);
        if (dept == null) {
            throw new BusinessException("部门不存在");
        }
        dataScopeService.checkDeptAccess(id);
        return toTreeVO(dept);
    }

    @Override
    @OperLog(title = "部门管理", businessType = OperLogConstants.TYPE_INSERT)
    @Transactional(rollbackFor = Exception.class)
    public void createDept(DeptSaveRequest request) {
        dataScopeService.checkDeptManageable(request.getParentId());
        SysDept dept = new SysDept();
        dept.setParentId(request.getParentId());
        dept.setDeptName(request.getDeptName());
        dept.setOrderNum(request.getOrderNum() == null ? 0 : request.getOrderNum());
        dept.setLeader(request.getLeader());
        dept.setPhone(request.getPhone());
        dept.setStatus(request.getStatus() == null ? 0 : request.getStatus());
        dept.setCreateTime(LocalDateTime.now());
        dept.setUpdateTime(LocalDateTime.now());
        deptMapper.insert(dept);
    }

    @Override
    @OperLog(title = "部门管理", businessType = OperLogConstants.TYPE_UPDATE)
    @Transactional(rollbackFor = Exception.class)
    public void updateDept(DeptSaveRequest request) {
        if (request.getId() == null) {
            throw new BusinessException("部门ID不能为空");
        }
        SysDept exist = deptMapper.selectById(request.getId());
        if (exist == null) {
            throw new BusinessException("部门不存在");
        }
        dataScopeService.checkDeptManageable(exist.getId());
        dataScopeService.checkDeptManageable(request.getParentId());
        if (request.getId().equals(request.getParentId())) {
            throw new BusinessException("上级部门不能是自己");
        }

        SysDept dept = new SysDept();
        dept.setId(request.getId());
        dept.setParentId(request.getParentId());
        dept.setDeptName(request.getDeptName());
        dept.setOrderNum(request.getOrderNum() == null ? 0 : request.getOrderNum());
        dept.setLeader(request.getLeader());
        dept.setPhone(request.getPhone());
        if (request.getStatus() != null) {
            dept.setStatus(request.getStatus());
        }
        dept.setUpdateTime(LocalDateTime.now());
        deptMapper.updateById(dept);
    }

    @Override
    @OperLog(title = "部门管理", businessType = OperLogConstants.TYPE_DELETE)
    @Transactional(rollbackFor = Exception.class)
    public void deleteDept(Long id) {
        SysDept dept = deptMapper.selectById(id);
        if (dept == null) {
            throw new BusinessException("部门不存在");
        }
        dataScopeService.checkDeptManageable(id);

        Long childCount = deptMapper.selectCount(
                new LambdaQueryWrapper<SysDept>().eq(SysDept::getParentId, id)
        );
        if (childCount != null && childCount > 0) {
            throw new BusinessException("存在下级部门，无法删除");
        }
        Long userCount = userMapper.selectCount(
                new LambdaQueryWrapper<SysUser>().eq(SysUser::getDeptId, id)
        );
        if (userCount != null && userCount > 0) {
            throw new BusinessException("部门下存在用户，无法删除");
        }
        deptMapper.deleteById(id);
    }

    private void sortTree(List<DeptTreeVO> nodes) {
        nodes.sort(Comparator.comparing(DeptTreeVO::getOrderNum, Comparator.nullsLast(Integer::compareTo)));
        for (DeptTreeVO node : nodes) {
            if (!node.getChildren().isEmpty()) {
                sortTree(node.getChildren());
            }
        }
    }

    private DeptTreeVO toTreeVO(SysDept dept) {
        DeptTreeVO vo = new DeptTreeVO();
        vo.setId(dept.getId());
        vo.setParentId(dept.getParentId());
        vo.setDeptName(dept.getDeptName());
        vo.setOrderNum(dept.getOrderNum());
        vo.setLeader(dept.getLeader());
        vo.setPhone(dept.getPhone());
        vo.setStatus(dept.getStatus());
        return vo;
    }

}