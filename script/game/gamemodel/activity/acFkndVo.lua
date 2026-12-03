acFkndVo = activityVo:new()

function acFkndVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fkndCfg"

    self.selectRdIdx = nil
    self.selectBlIdx = nil
    self.isStart = false
    self.p1 = 0
    self.b = 0
    self.v = 0
    self.c = 0
    self.tr = {}
    return nc
end

function acFkndVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = fkndCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
            self.appear = self.acCfg.appear
        end
        if data.pid then
            self.selectRdIdx = data.pid 
        end
        if data.rate then
            self.selectBlIdx = data.rate 
        end
        if data.t then
            self.isStart = data.t==1 --本关是否开启 =1开启不能去刷倍率 
        end
        if data.p1 then
            self.p1 = data.p1 
        end
        if data.b then
            self.b = data.b 
        end
        if data.v then
            self.v = data.v --总抽奖次数 
        end
        if data.c then
            self.c = data.c --当前轮抽奖次数 
        end
        if data.r then
            self.getBig = data.r and data.r==1 --是否抽到大奖了
        end

        if data.tr then
            self.tr = data.tr  --领取进度奖励标识
        end
    end
end
