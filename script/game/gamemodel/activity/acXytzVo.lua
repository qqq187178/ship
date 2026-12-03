acXytzVo = activityVo:new()

function acXytzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xytzCfg"
    return nc
end

function acXytzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xytzCfg["cfg"..data.cfg]
        end

        -- 本轮刷出来的奖励
        if data.stageRewards then
            self.stageRewards = data.stageRewards
        end

        -- 当前是哪个阶段
        if data.curStage then
            self.curStage = data.curStage
        end

        -- 当日剩余刷新次数（当前轮没摇骰子的情况下，每日首次刷新免费，有次数上限）
        if data.refreshNum then
            self.leftRefreshTime = data.refreshNum
        end

        -- 免费刷新次数
        if data.freeRefreshNum then
            self.freeRefreshNum = data.freeRefreshNum
        end

        -- 当日可进行的剩余的轮数（存在上限）
        if data.turnsNum then
            self.turnsNum = data.turnsNum
        end

        -- 当前阶段如果挑战失败的话保存下来的之前的数字范围
        if data.oldstage then
            self.oldRange = data.oldstage
        end

        -- 本轮的状态（开没开始）
        if data.status then
            self.status = data.status
        end

        self.initTime = base.serverTime
    end
end