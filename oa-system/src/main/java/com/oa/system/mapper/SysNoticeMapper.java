package com.oa.system.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.oa.system.entity.SysNotice;
import org.apache.ibatis.annotations.Mapper;

/**
 * 公告 Mapper 接口
 *
 * 提供公告表的增删改查操作
 * 继承 MyBatis-Plus 的 BaseMapper，自动获得 CRUD 方法
 */
@Mapper
public interface SysNoticeMapper extends BaseMapper<SysNotice> {

}