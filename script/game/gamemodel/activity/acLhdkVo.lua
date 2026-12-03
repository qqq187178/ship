acLhdkVo = activityVo:new()

function acLhdkVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/lhdkCfg"
    return nc
end

function acLhdkVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = lhdkCfg["cfg"..data.cfg]
        end

        if data.gamedata then -- 比赛数据
            self.sl = data.gamedata[1]
            self.sr = data.gamedata[2]
        end

        if data.other then -- 对方服务器id 
            self.other = data.other
        end

        if data.sTaskList then -- 累计任务
            self.sTaskList = data.sTaskList
        end

        if data.taskList then -- 日常任务
            self.taskList=data.taskList
        end

        if data.taskids then -- 随机出来的日常任务id
            self.taskids = data.taskids
        end

        local maxItemKey = 1 -- 当前活动道具key对应的最大值
		for i = 1, maxItemKey, 1 do -- 活动道具信息
			if data["p"..i] then
				self["p"..i] = data["p"..i]
			end
			if self["p"..i] == nil then
				self["p"..i] = 0
			end
		end

        if data.shootTimes then -- 个人进球次数（当天的）
            self.personalGoal=data.shootTimes
        end

        if data.helpedtimes then -- 助力次数
            self.powerNum = data.helpedtimes
        end

        if data.totalShootTimes then -- 个人累计踢球次数
            self.totalShootTimes = data.totalShootTimes
        end

        self.requireCD = 600 -- 单球请求的cd
    end
end