acSevendaysVo=activityVo:new()
function acSevendaysVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acSevendaysVo:updateSpecialData(data)
    if data~=nil then
        -- print_r(data,"acSevendaysVo")
        
        if data and data.cfg then --配置版本
            self.cfg = data.cfg
        end

        if data and data.cur then --当前任务完成值
            self.cur = data.cur
        end

        if data and data.task then --当前任务完成值
            self.task = data.task
        end
    end
end

function acSevendaysVo:resetData()
    self.v = 0
end