acElslpdVo = activityVo:new()

function acElslpdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/elslpdCfg"
    
    return nc
end

function acElslpdVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = elslpdCfg["cfg"..data.cfg]
        end

        if data.roundNum then --处于抽奖第几轮
            self.roundNum = data.roundNum
        end

        if data.drawList then --抽奖进度领取情况
            self.drawList =  data.drawList
        end

        if data.totalDraw then --抽奖总次数
            self.totalDraw = data.totalDraw
        end

        if data.record then -- 抽奖记录
            self.record = data.record
        end

        if data.freeNum then --免费次数
            self.freeNum = data.freeNum
        end
        if data.choose then --选择的奖励
            self.choose = data.choose
        end
    end
end