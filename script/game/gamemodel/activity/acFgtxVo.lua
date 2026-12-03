acFgtxVo = activityVo:new()

function acFgtxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fgtxCfg"
    return nc
end

function acFgtxVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = fgtxCfg["cfg"..data.cfg]
        end
        if data.score then
            self.score=data.score --证书数
        end
        if data.r then
            self.drawNum=data.r --当前奖励领取次数
        end
        if data.task then
            self.task=data.task -- {{完成数量,领取数量}}
        end
        if data.last then
            self.last=data.last
        end
    end
end
