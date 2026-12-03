acAinltVo = activityVo:new()

function acAinltVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/ainltCfg"
    return nc
end

function acAinltVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = ainltCfg["cfg"..data.cfg]
        end

        local dt=data
        if dt.buff then
            self.buff=dt.buff --buff
        end
        if dt.aiky_p1 then
            self.jfNum=dt.aiky_p1 --代币
        end
        if dt.lv then
            self.curLv=dt.lv --精密度等级
        end
        if dt.ai then
            local cfg=self.acCfg.freeNeedPoints
            self.curAiNum=dt.ai
            self.curMaxAiNum=cfg[self.curLv+1] or cfg[#cfg]
        end
        if dt.task then
            self.task=dt.task --任务数据 [完成数量,领取次数]
        end
        if dt.s then
            self.buyNumTb=dt.s --商店兑换数量
        end
        if dt.use then
            self.use=dt.use --已用免费抽奖次数
            self.freeNum=self.curLv-self.use --免费抽奖次数
        end
        if dt.p then
            self.p=dt.p --点亮进度
        end
        if dt.f then
            self.f=dt.f --每日免费抽奖时间戳
        end
        if dt.l then
            self.l=dt.l --每日任务时间戳
        end
    end
end
