acLhgfVo = activityVo:new()

function acLhgfVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/lhgfCfg"
    return nc
end

function acLhgfVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = lhgfCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end
        -- 活动道具数量
        for i = 1, 5, 1 do
            if data["a"..i] then
                self["a"..i] = data["a"..i]
            end
        end

        -- 大工坊等级
        if data.c then
            self.c = data.c
        end
        -- 直购信息
        if data.zgFlag then
            self.zgFlag = data.zgFlag
        end
        -- 小工坊生产信息
        if data.res then
            self.res = data.res
        end
        -- 普通等级奖励领取状态
        if data.r then
            self.commonRewardFlag = self:formatRFlag(data.r)
        end
        -- 特权等级奖励领取状态
        if data.rd then
            self.vipRewardFlag = self:formatRFlag(data.rd)
        end
        -- 特权解锁奖励是否领取
        if data.v then
            self.v = data.v
        end
    end
end

function acLhgfVo:formatRFlag(tb)
    local tempTb = {}
    if tb and SizeOfTable(tb) > 0 then
        for k, v in pairs(tb) do
            tempTb["v"..v] = 1
        end
    end
    return tempTb
end
