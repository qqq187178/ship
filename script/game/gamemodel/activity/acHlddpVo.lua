acHlddpVo = activityVo:new()

function acHlddpVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
	require "luascript/script/config/gameconfig/hlddpCfg"
    return nc
end

function acHlddpVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
			self.version =hlddpCfg["cfg"..data.cfg].appear
		end
		if data.changeList then
			self.changeList =data.changeList
		end
		if data.taskList then
			self.taskList =data.taskList
		end
		if data.getType then
			self.getType =data.getType
		end
		if data.limit then
			self.limit =data.limit
		end
		if data.costNeed then
			self.costNeed =data.costNeed
		end


		-------------------------------------
		if data.cz then
			self.cz =data.cz
		end
		if data.xf then
			self.xf =data.xf
		end
		if data.times then
			self.times =data.times
		end
		if data.tk then
			self.tk =data.tk
		end
		if data.tkrd then
			self.tkrd =data.tkrd
		end
		if data.cred then
			self.cred =data.cred
		end
		if data.blue then
			self.blue =data.blue
		end
		if data.tkey then
			self.tkey =data.tkey
		end
		if data.red then
			self.canDrawNum = 0
			for k,v in pairs(data.red) do
				self.canDrawNum=self.canDrawNum+v
			end
		end
    end
end
