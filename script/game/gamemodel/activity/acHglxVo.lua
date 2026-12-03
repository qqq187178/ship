acHglxVo = activityVo:new()

function acHglxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hglxCfg"
    return nc
end

function acHglxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = hglxCfg["cfg"..data.cfg]

            if self.acCfg.version then
                self.uiVersion = self.acCfg.version
            end
        end

        if data.s then
            self.s=data.s-- 积分
        end
        if data.bs then
            self.bs=data.bs--总boss积分
        end
        if data.level then
            self.level=data.level--关卡剩余血量
        end
        if data.task then
            self.task=data.task--任务
        end
        if data.a1 then
            self.a1=data.a1
        end
        if data.a2 then
            self.a2=data.a2
        end
        if data.a3 then
            self.a3=data.a3
        end
        if data.a4 then
            self.a4=data.a4
        end
        if data.rank then
            self.rank=data.rank
        end
        if data.ainfo then
            self.ainfo=data.ainfo
        end
        if data.ar then
            self.ar=data.ar--军团排行榜奖励领取情况
        end
        if data.pr then
            self.pr=data.pr--个人排行榜奖励领取情况
        end
        if data.bb then
            self.bb=data.bb--大boss积分排行榜奖励领取情况
        end
        if data.lb then
            self.lb=data.lb
        end

        self.curDay=acHglxVoApi:getCurrentDay()
    end
end