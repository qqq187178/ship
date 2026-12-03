acDlftVo = activityVo:new()

function acDlftVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/dlftCfg"
    return nc
end

function acDlftVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = dlftCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.item then -- 道具数量
            self.itemData = data.item
        end

        if data.task then -- 任务数据
            self.task = data.task
        end

        if data.lc then -- 已经点亮的拼图
            self.lightPicTb = data.lc
        end

        if data.lnum then -- 已经完成的轮数
            self.roundNum = data.lnum
        end

        if data.rlog then -- 点亮拼图获得的奖励的log
            self.rewardLog = data.rlog
        end

        if data.record then -- 礼包购买记录
            self.giftBuyRecord = data.record
        end
    end
end
