acZyscVo = activityVo:new()

function acZyscVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

--解析来自服务器的活动配置数据
function acZyscVo:updateSpecialData(data)
	
    if data.cfg then
        self.version=data.cfg
    end

    if data.pool1 then
        self.pool1=data.pool1
    end
    if data.pool2 then
        self.pool2=data.pool2
    end
    if data.pool3 then
        self.pool3=data.pool3
    end
    if data.pool4 then
        self.pool4=data.pool4
    end
    if data.stepGift then
        self.stepGift=data.stepGift
    end
    if data.needNum then
        self.needNum=data.needNum
    end
    if data.style then
        self.style=data.style
    end
    if data.style then
        self.cost1=data.cost1
    end
    if data.cost2 then
        self.cost2=data.cost2
    end
    if data.titles then
        self.titles=data.titles
    end
    if data.times then
        self.times=data.times
    end
    if data.box then
        self.box=data.box
    end
    if data.pics then
        self.pics=data.pics
    end
    
end