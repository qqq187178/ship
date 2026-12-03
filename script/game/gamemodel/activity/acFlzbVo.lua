acFlzbVo = activityVo:new()

function acFlzbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/flzbCfg"
    return nc
end

function acFlzbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = flzbCfg["cfg"..data.cfg]
        end

        if self.acCfg and self.st then
            self.curDay=math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(self.st))/86400) + 1 -- 当前是活动的第几天
            self.curWeek=math.ceil(self.curDay/self.acCfg.daysPerWeek)
        end

        if data.b then
            self.b=data.b
        end

        if data.s then
            self.jfNum=data.s --经验分数
            self.curLv=1
            for k,v in pairs(self.acCfg.rewardList) do
                if data.s<v.needScore then
                    break
                else
                    self.curLv=v.lv
                end
            end
        end
        if data.l then
            self.l=data.l --上次日常任务重置时间
        end
        if data.ds then
            self.ds=data.ds --折扣商店已购买{0,0,0}
        end
        if data.task then
            self.task=data.task --经验分数 第一周任务{{任务进度,领取进度},{}}
        end
        if data.rs then
            self.rs=data.rs --兑换商店
        end
        if data.r then
            self.r=data.r --积分奖励
        end
        if data.rf then -- 是否解锁
            self.rf=data.rf
        end
    end
end

           