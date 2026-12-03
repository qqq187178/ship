-- 灭世机甲 芯片vo
mechaCardVo={}

function mechaCardVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.id = nil -- 唯一id,后端随机生成
    nc.cid = nil -- 卡片cid 用于取配置
    nc.plan = nil -- 当前装备的方案id
    nc.att = nil -- 属性
    nc.lock = 0

    -- 芯片改造相关
    nc.equipedPr = nil -- 已装配程式
    nc.refineTime = 0 -- 属性洗练次数
    nc.attLock = {} -- 已经锁定的属性
    nc.newAtt = nil -- 洗练出来的新属性

    return nc
end

-- 初始化
function mechaCardVo:initWithData(id, data)
    
    self.id = id -- 唯一id
    self.cid = data[1] -- 配置key

    -- 属性key:value
    if data[2] then
        self.att = data[2]
    end

    -- 是否锁定
    if data[3] then
        self.lock = data[3]
    end

    -- 已经装配的程式
    if data[4] then
        self.equipedPr = data[4]
    end

    -- 当前已经洗练属性的次数
    if data[5] then
        self.refineTime = data[5]
    end

    -- 已经上锁的属性
    if data[6] then
        self.attLock = data[6]
    end

    -- 当前洗练出来的新属性
    if data[7] then
        self.newAtt = data[7]
    end
end

function mechaCardVo:getOtherParam(paramKey)
    return self[paramKey]
end

function mechaCardVo:getCid()
    return self.cid
end

function mechaCardVo:getCpu()
    local cfg = mechaVoApi:getCardCfg(self.cid)
    return cfg.core
end

function mechaCardVo:getColor()
    local cfg = mechaVoApi:getCardCfg(self.cid)
    return cfg.quality
end

function mechaCardVo:getPos()
    local cfg = mechaVoApi:getCardCfg(self.cid)
    return cfg.num
end

function mechaCardVo:getPlan()
    return mechaVoApi:getCardEquipPlanId(self.id)
end

function mechaCardVo:getAtt()
    return self.att
end

function mechaCardVo:getLock()
    return self.lock
end

