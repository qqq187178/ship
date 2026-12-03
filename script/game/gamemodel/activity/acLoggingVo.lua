acLoggingVo = activityVo:new()

function acLoggingVo:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fmhdCfg"
    
    self.p1 = 0
    self.p2 = 0
    self.p3 = 0
    self.p4 = 0
    self.b = 0
    self.land = 0
    self.bk = {0,0,0}
    self.lg = {0,0}
    self.cy = {0,0}
    return nc
end

function acLoggingVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = fmhdCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if data.ld then  -- 砍树数据
            self.ld = data.ld
        end

        if data.lg then  -- 伐木场 {原木数量， 最近一次转换时间}
            self.lg = data.lg
        end

        if data.p1 then  -- 解锁地块耗材
            self.p1 = data.p1
        end
        if data.p2 then  -- 左原木
            self.p2 = data.p2
        end
        if data.p3 then  -- 木材
            self.p3 = data.p3
        end
        if data.p4 then  -- 右原木
            self.p4 = data.p4
        end
        if data.b then  -- 购买次数
            self.b = data.b
        end
        if data.land then  -- 解锁到第几个地块
            self.land = data.land
        end
        if data.bk then  -- 斗轮机数据 [等级，time, 进度]
            self.bk = data.bk
        end
        if data.cy then  -- 人运输素具 [id，数量]
            self.cy = data.cy
        end
        if data.rt1 then  -- 刷树时间戳
            self.rt1 = data.rt1
        end
    end
end