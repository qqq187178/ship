acJblbItemVo={}
function acJblbItemVo:new(itemIndex)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.itemIndex = itemIndex
    nc.title = nil
    nc.cost = nil
    nc.reward = nil
    nc.limit = nil
    nc.titleAdd = nil
	return nc
end

function acJblbItemVo:init(data)
    if data~=nil then
        self.title = data[1]
        self.cost = tonumber(data[2])
        self.reward = data[3]
        if data[4] and data[4] ~= "" then
            self.limit = tonumber(data[4])
        end
        if data[5] and data[5] ~= "" then
            self.titleAdd = tonumber(data[5])
        end
    end
end