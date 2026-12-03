dormitoryVo = {}

function dormitoryVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function dormitoryVo:initWithData(id,data)
    self.id = id -- id 唯一key
    self.FID = data[1]

    self.lv = data[2] -- 突破等级

    self.isUsed = data[3] ~= 0 and true or false -- 是否被装配

    self.room = data[3] -- 若被装配，在哪个房间

end