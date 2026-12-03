acWlhVo = activityVo:new()

function acWlhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/wlhCfg"
    return nc
end

function acWlhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = wlhCfg["cfg"..data.cfg]
            local cfgTb=self.acCfg.rechargeNum
            self.curjl=self.acCfg.probability[1]*100
            self.appear=self.acCfg.appear
        end
        if data.b1 then
            self.buy=data.b1
        end
        if data.p then
            self.gems=data.p

            if self.curjl then
                local cfgTb=self.acCfg.rechargeNum
                for k,v in pairs(cfgTb) do
                    if k==#cfgTb then
                        if self.gems>=v then
                            self.curjl=self.acCfg.probability[k]*100
                        end
                    else
                        if self.gems>=v and self.gems<cfgTb[k+1] then
                            self.curjl=self.acCfg.probability[k]*100
                        end
                    end
                end
            end
        end
        if data.big then
            self.hasNum=data.big
        end
        if data.b2 then
            self.exc=data.b2
        end
        -- self.buy={0,0,0,0,0,0,0,0}--购买次数
        -- self.exc={0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}--兑换次数
        -- self.gems=8000--充值钻石数
        -- self.hasNum=1--永久涂装数量

        
    end
end