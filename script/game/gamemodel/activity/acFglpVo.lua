acFglpVo = activityVo:new()

function acFglpVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fglpCfg"
    return nc
end

function acFglpVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = fglpCfg["cfg"..data.cfg]
        end

        if data.roundNum then --处于抽奖第几轮
            self.roundNum = data.roundNum
        end

        if data.drawList then --抽奖进度领取情况
            self.drawList =  data.drawList
        end

        if data.item then  -- 拥有的道具
            if data.item.adjdraw_p1 then 
                self.item = data.item.adjdraw_p1
            end
        end

        if data.totalGem then --充值钻石总数
            self.totalGem = data.totalGem
        end

        if data.totalDraw then --抽奖总次数
            self.totalDraw = data.totalDraw
        end

        if data.payList then --充值进度奖励领取状态
            self.payList = data.payList
        end

        if data.record then -- 抽奖记录
            self.record = data.record
        end

        if data.freeNum then --免费次数
            self.freeNum = data.freeNum
        end
    end
end