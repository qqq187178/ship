acFeedbackVo=activityVo:new()
function acFeedbackVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acFeedbackVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acFeedbackVo")

        if data.rewardTb then -- 列表信息
            self.rewardTb = data.rewardTb
        end

        if data.plus then -- 列表信息
            self.plus = data.plus
        end

        if data.vip then -- 列表信息
            self.vip = data.vip
        end

        if data.task then -- 任务数据
            self.task = data.task
        end

        if data.level then -- 任务数据
            self.level = data.level
        end
    end
end

function acFeedbackVo:resetData()
    self.v = 0
end