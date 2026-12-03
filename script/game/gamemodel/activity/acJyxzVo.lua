acJyxzVo = activityVo:new()

function acJyxzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jyxzCfg"
    return nc
end

function acJyxzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jyxzCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end
        -- 礼包购买数据
        if data.buy then
            self.buy = data.buy
        end

        -- 自己的排行榜积分
        if data.point then
            self.point = data.point
        end

        -- 排行奖励领取状态
        if data.rw then
            self.rw = data.rw
        end

        -- 当前选中的家具类型
        if data.cid then
            self.cid = data.cid
        end
    end
end

function acJyxzVo:setRankNum(rank)
    if rank then
        self.rankNum = rank
    end
end
