noteVo={}
function noteVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.des = nil
    self.read = false
    return nc
end

function noteVo:initWithData(data)
    if self.type == nil then
        self.type = 0
    end
    if data.type ~= nil then
        self.type = data.type
    end

    if self.id == nil then
        self.id = 0
    end

    if data.id ~= nil then
        self.id = tonumber(data.id)
    end
    
    if self.st == nil then
        self.st = 0
    end

    if data.time_st ~= nil then
        self.st = tonumber(data.time_st)
    end
    
    if data.et == nil then
        self.et = 0
    end

    if data.time_end ~= nil then
        self.et = tonumber(data.time_end)
    end
    
    if self.title == nil then
        self.title = ""
    end

    if data.title ~= nil then
        self.title = data.title
    end

    if self.isReward == nil then
        self.isReward = 0
    end
    if data.gift ~= nil then
        self.isReward = tonumber(data.gift) or 0
    end
    
    --附属id
    if self.subId == nil then
        self.subId = ""
    end
    if data.nid ~= nil then
        self.subId = data.nid or ""
    end

    --语言
    if self.lang == nil then
        self.lang = ""
    end
    if data.lag ~= nil then
        self.lang = data.lag or ""
    end
    
    if self.showtype == nil then
        self.showtype = 0
    end
    if data.showtype ~= nil then
        self.showtype = tonumber(data.showtype) or 0
    end
end

function noteVo:setDes(des)
	self.des = des
end
