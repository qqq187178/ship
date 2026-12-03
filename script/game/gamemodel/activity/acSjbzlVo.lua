acSjbzlVo = activityVo:new()

function acSjbzlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/sjbzlCfg"
    require "luascript/script/config/gameconfig/zgmatchCfg"
    return nc
end

function acSjbzlVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = sjbzlCfg["cfg"..data.cfg]
        end

        if data.tk then
            self.tk =data.tk--任务状态
        end
        if data.taskList2 then
            self.tk2 = data.taskList2
        end
         if data.bnum then
            self.bnum =data.bnum--购买数量
        end
        if data.score then
            self.score =data.score--累计积分
        end
        if data.lv then
            self.lv =data.lv--等级奖励状态
        end
        if data.g then
            self.g =data.g--荣耀奖励领取数[0,0]
        end
        if data.b then
            self.b =data.b--荣耀奖励充值数[0,0]
        end
        if data.big then
            self.lk =data.big--解锁标识
        end

    end
end
