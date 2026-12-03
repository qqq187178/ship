-- 活动 天外来敌
acTwldVo = activityVo:new()

function acTwldVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/twldCfg"
    return nc
end

function acTwldVo:updateSpecialData(data)
    if data then

        if data.cfg then
            self.acCfg = twldCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
            self.cfg = data.cfg
        end

        if data.t then
            self.initTime = tonumber(data.t)
        end
        
        if data.blood then -- boss当前血量
            self.blood = data.blood                          
        end

        if data.invas then -- boss当前血量
            self.coreData = data.invas  
        end
        
        if data.rank then -- 排行榜将领领取标识
            self.rankFlag = data.rank  
        end

        if data.p1 then -- 道具p1的数量
            self.p1 = data.p1  
        end

        if data.b then -- 道具p1的购买次数
            self.buyNum = data.b  
        end

        if data.dmg then -- 我的总伤害
            self.myDmg = data.dmg  
        end

        if data.idx then -- 进度奖励领取到第几个
            self.boxRwdIdx = data.idx  
        end

        if data.roundDmg then -- 当前阶段全服总伤害
            self.curDmg = data.roundDmg
        end

        if data.countdmg then -- 全服累计总伤害
            self.serverDmg = data.countdmg
        end

        if data.tk then -- 任务数据
            self.taskData = data.tk
        end

        if data.el then -- 今日已抢侵略核心次数
            self.exploreNum = data.el
        end
    end
end


