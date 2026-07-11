package com.oa.system.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.oa.common.context.UserContextHolder;
import com.oa.common.exception.BusinessException;
import com.oa.system.entity.SysNotice;
import com.oa.system.entity.SysUser;
import com.oa.system.mapper.SysNoticeMapper;
import com.oa.system.mapper.SysUserMapper;
import com.oa.system.service.DataScopeService;
import com.oa.system.service.SysNoticeService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 公告管理服务实现类
 */
@Service
@RequiredArgsConstructor
public class SysNoticeServiceImpl implements SysNoticeService {

    private final SysNoticeMapper noticeMapper;
    private final SysUserMapper userMapper;
    private final DataScopeService dataScopeService;

    /**
     * 发布公告
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void createNotice(SysNotice notice) {
        // 只有管理员可以发布公告
        if (!dataScopeService.isAdmin()) {
            throw new BusinessException("只有管理员可以发布公告");
        }

        // 参数校验
        if (!StringUtils.hasText(notice.getTitle())) {
            throw new BusinessException("公告标题不能为空");
        }
        if (!StringUtils.hasText(notice.getContent())) {
            throw new BusinessException("公告内容不能为空");
        }

        // 设置默认值
        if (notice.getStatus() == null) {
            notice.setStatus(0); // 默认草稿
        }
        if (notice.getType() == null) {
            notice.setType("notice");
        }

        // 设置发布人
        Long currentUserId = UserContextHolder.require().getUserId();
        notice.setCreateBy(currentUserId);

        // 如果状态是已发布，设置发布时间
        if (notice.getStatus() == 1) {
            notice.setPublishTime(LocalDateTime.now());
        }

        notice.setCreateTime(LocalDateTime.now());
        notice.setUpdateTime(LocalDateTime.now());
        notice.setDelFlag(0);

        noticeMapper.insert(notice);
    }

    /**
     * 更新公告
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updateNotice(SysNotice notice) {
        // 只有管理员可以更新公告
        if (!dataScopeService.isAdmin()) {
            throw new BusinessException("只有管理员可以更新公告");
        }

        if (notice.getId() == null) {
            throw new BusinessException("公告ID不能为空");
        }

        SysNotice exist = noticeMapper.selectById(notice.getId());
        if (exist == null) {
            throw new BusinessException("公告不存在");
        }

        // 更新字段
        if (StringUtils.hasText(notice.getTitle())) {
            exist.setTitle(notice.getTitle());
        }
        if (StringUtils.hasText(notice.getContent())) {
            exist.setContent(notice.getContent());
        }
        if (StringUtils.hasText(notice.getType())) {
            exist.setType(notice.getType());
        }
        if (notice.getStatus() != null) {
            exist.setStatus(notice.getStatus());
            // 如果状态改为已发布，设置发布时间
            if (notice.getStatus() == 1 && exist.getPublishTime() == null) {
                exist.setPublishTime(LocalDateTime.now());
            }
        }

        exist.setUpdateTime(LocalDateTime.now());
        noticeMapper.updateById(exist);
    }

    /**
     * 删除公告（逻辑删除）
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteNotice(Long id) {
        // 只有管理员可以删除公告
        if (!dataScopeService.isAdmin()) {
            throw new BusinessException("只有管理员可以删除公告");
        }

        SysNotice notice = noticeMapper.selectById(id);
        if (notice == null) {
            throw new BusinessException("公告不存在");
        }

        noticeMapper.deleteById(id);
    }

    /**
     * 获取公告详情
     */
    @Override
    public SysNotice getNoticeById(Long id) {
        SysNotice notice = noticeMapper.selectById(id);
        if (notice == null) {
            throw new BusinessException("公告不存在");
        }
        return notice;
    }

    /**
     * 分页查询公告列表
     */
    @Override
    public IPage<SysNotice> getNoticeList(Page<SysNotice> page, String title, String type) {
        LambdaQueryWrapper<SysNotice> wrapper = new LambdaQueryWrapper<>();

        // 只查询已发布的公告（普通用户只看到已发布的）
        if (!dataScopeService.isAdmin()) {
            wrapper.eq(SysNotice::getStatus, 1);
        }

        // 标题模糊查询
        if (StringUtils.hasText(title)) {
            wrapper.like(SysNotice::getTitle, title);
        }

        // 类型查询
        if (StringUtils.hasText(type)) {
            wrapper.eq(SysNotice::getType, type);
        }

        // 按创建时间倒序
        wrapper.orderByDesc(SysNotice::getCreateTime);

        return noticeMapper.selectPage(page, wrapper);
    }

    /**
     * 获取最新公告列表（工作台使用）
     */
    @Override
    public List<SysNotice> getLatestNotices(int limit) {
        LambdaQueryWrapper<SysNotice> wrapper = new LambdaQueryWrapper<SysNotice>()
                .eq(SysNotice::getStatus, 1)  // 只查询已发布的
                .orderByDesc(SysNotice::getCreateTime)
                .last("LIMIT " + limit);

        return noticeMapper.selectList(wrapper);
    }

    /**
     * 发布公告（草稿→发布）
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void publishNotice(Long id) {
        // 只有管理员可以操作
        if (!dataScopeService.isAdmin()) {
            throw new BusinessException("只有管理员可以发布公告");
        }

        SysNotice notice = noticeMapper.selectById(id);
        if (notice == null) {
            throw new BusinessException("公告不存在");
        }

        if (notice.getStatus() == 1) {
            throw new BusinessException("公告已发布，请勿重复发布");
        }

        notice.setStatus(1);
        notice.setPublishTime(LocalDateTime.now());
        notice.setUpdateTime(LocalDateTime.now());
        noticeMapper.updateById(notice);
    }

    /**
     * 撤回公告（发布→草稿）
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void unpublishNotice(Long id) {
        // 只有管理员可以操作
        if (!dataScopeService.isAdmin()) {
            throw new BusinessException("只有管理员可以撤回公告");
        }

        SysNotice notice = noticeMapper.selectById(id);
        if (notice == null) {
            throw new BusinessException("公告不存在");
        }

        if (notice.getStatus() == 0) {
            throw new BusinessException("公告已是草稿状态");
        }

        notice.setStatus(0);
        notice.setUpdateTime(LocalDateTime.now());
        noticeMapper.updateById(notice);
    }
}