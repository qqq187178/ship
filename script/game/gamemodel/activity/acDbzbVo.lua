acDbzbVo = activityVo:new()

function acDbzbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/dbzbCfg"
    self.p1=0
    self.p5=0
    self.p6=0
    return nc
end

function acDbzbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = dbzbCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end
        
        if data.dailytask then -- 每日任务 [任务进度,任务领奖次数]
            self.dailytask = data.dailytask
        end
        if data.location then -- 当前位置 [层数, 位置]
            self.location = data.location
        end
        if data.progress then -- 三个指定骰子进度
            self.progress = data.progress
        end
        if data.star then -- 抽奖机星级
            self.star = data.star
        end
        if data.gift then -- 宝藏任务 [直购次数, 低级奖励领取次数, 高级奖励领取次数]
            self.gift = data.gift
        end
        if data.task then -- task [循环任务, 循环任务在第几组, 循环任务在该组第几个, 循环任务进度, 循环任务是否领奖 0:未领奖]
            self.task = data.task
        end
        if data.ifreward then -- 排行榜是否领奖  false:否 true ：是
            self.ifreward = data.ifreward
        end
        if data.level then -- 抽奖机等级
            self.level = data.level
        end
        if data.p1 then -- 随机骰子
            self.p1 = data.p1
        end
        if data.p2 then
            self.p2 = data.p2
        end
        if data.p3 then
            self.p3 = data.p3
        end
        if data.p4 then
            self.p4 = data.p4
        end
        if data.p5 then -- 宝藏币
            self.p5 = data.p5
        end
        if data.p6 then -- 升级道具
            self.p6 = data.p6
        end
    end
end
