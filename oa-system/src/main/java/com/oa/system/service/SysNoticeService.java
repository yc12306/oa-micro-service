package com.oa.system.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.oa.system.entity.SysNotice;

/**
 * 公告管理服务接口
 */
public interface SysNoticeService {

    /**
     * 发布公告（管理员）
     * @param notice 公告实体
     */
    void createNotice(SysNotice notice);

    /**
     * 更新公告（管理员）
     * @param notice 公告实体
     */
    void updateNotice(SysNotice notice);

    /**
     * 删除公告（管理员）
     * @param id 公告ID
     */
    void deleteNotice(Long id);

    /**
     * 获取公告详情
     * @param id 公告ID
     * @return 公告实体
     */
    SysNotice getNoticeById(Long id);

    /**
     * 分页查询公告列表（所有用户可见）
     * @param page 分页参数
     * @param title 标题（模糊查询）
     * @param type 类型
     * @return 分页结果
     */
    IPage<SysNotice> getNoticeList(Page<SysNotice> page, String title, String type);

    /**
     * 获取最新公告列表（工作台使用）
     * @param limit 数量限制
     * @return 公告列表
     */
    java.util.List<SysNotice> getLatestNotices(int limit);

    /**
     * 发布公告（设置状态为已发布）
     * @param id 公告ID
     */
    void publishNotice(Long id);

    /**
     * 撤回公告（设置状态为草稿）
     * @param id 公告ID
     */
    void unpublishNotice(Long id);
}