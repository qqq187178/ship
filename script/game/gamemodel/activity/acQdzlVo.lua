-- 活动 群岛占领
acQdzlVo = activityVo:new()

function acQdzlVo:new()
    local nc = {
        islandIdx = 1, --当前层数 默认从1开始
        isLandDataTb = {}, --岛数据 1是领奖时的奖励类型 2是奖励
        proNum = 0,--进贡进度
        fFlag = 1,--当前免费次数的使用标记，1已使用0未使用
        rType = 0,--奖励类型 没选类型默认是0
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/qdzlCfg"
    return nc
end

function acQdzlVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = qdzlCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
            self.cfgVersion = data.cfg
        end

        if data.c then
            self.islandIdx = data.c
        end
        if data.sk then
            self.isLandDataTb = data.sk
        end
        if data.p then
            self.proNum = data.p
        end
        if data.f then
            self.fFlag = data.f
        end
        if data.cid then
            self.rType = data.cid
        end
    end
end

function acQdzlVo:overDayFunc()
    self.fFlag = 0
end