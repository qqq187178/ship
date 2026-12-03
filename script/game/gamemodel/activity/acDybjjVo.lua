acDybjjVo = activityVo:new()

function acDybjjVo:new(type)
    local nc = {}
    nc.type = type
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/dybjjCfg"
    return nc
end

function acDybjjVo:updateSpecialData(data)
    if data ~= nil then

        -- "info": [{
            -- "r": 0, 奖励类型 1普通 2进阶 
            -- "st": 0, 开始时间 
            -- "l": 0,  上次领取时间戳 
            -- "et": 0, 结束时间
        -- },{},{}]
        if data.info then
            self.info=data.info
        end

    end
end

function acDybjjVo:canReward()
    -- return false
    local canReward = false
    local len = #dybjjCfg.rewardList
    if self.info ~= nil then
        for i = 1, len do
            local info = self.info[i]
            if info.et>base.serverTime then
                if G_getWeeTs(base.serverTime)>G_getWeeTs(info.l) then
                    canReward = true
                    break
                end
            end
        end
    -- elseif base.dybjj == 1 and playerVoApi:getPlayerLevel() >= dybjjCfg.levelLimit then
    --     local function ttcallFun(fn,data)
    --         local ret,sData=base:checkServerData(data)
    --         if ret==true then
    --             self:updateSpecialData(sData.data.dybjj)
    --         end
    --     end
    --     socketHelper:dybjj_refresh(ttcallFun)
    end
	return canReward
end

function acDybjjVo:dispose()
end