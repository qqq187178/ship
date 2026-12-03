acJzzzVo = activityVo:new()

function acJzzzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jzzzCfg"
    return nc
end

function acJzzzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jzzzCfg["cfg"..data.cfg]
        end

        if data.tt then
            self.tt=data.tt --今日任务完成次数
        end
        if data.ti then
            self.ti=data.ti --当前任务索引
        end
        if data.p then
            self.p=data.p --当前任务进度
        end
        if data.lt then
            self.lt=data.lt --剩余抽奖次数
        end
        if data.shop then
            self.shop=data.shop --商店已购买数量 [0,0]
        end
        if data.r then
            self.r=data.r --三种类型的抽奖记录
            self.cNum=0 --已抽奖次数
            for k,v in pairs(self.r) do
                self.cNum=self.cNum+v[2]
            end
        end
        if data.s then
            self.s=data.s --积分
        end
        if data.l then
            self.l=data.l --每日重置任务次数的时间戳
        end
        if data.c then
            self.c=data.c --1为解锁
        end

    end
end
