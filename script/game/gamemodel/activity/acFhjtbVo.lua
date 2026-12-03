acFhjtbVo = activityVo:new()

function acFhjtbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fhjtbCfg"
    return nc
end

function acFhjtbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = fhjtbCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.item then -- 道具数量
            self.itemData = data.item
        end

        if data.buff then -- 当前生效中的buff
            self.buff = data.buff
        end

        if data.rewardList then -- 进度奖励
            self.rewardList = data.rewardList
        end

        if data.cellList then -- 格子状态，表示第一次经历次格子
            self.cellList = data.cellList
        end

        if data.loginReward then -- 登录任务奖励
            self.loginReward = data.loginReward
        end

        if data.stay then -- 当前停留的位置
            self.stay = data.stay
        end

        if data.record then -- 充值档位
            self.record = data.record
        end

        if data.task then -- 成就任务数据
            self.task = data.task
        end
        
        if data.bigr then -- 成就大奖领取状态
            self.bigr = data.bigr
        end
    end
end
