acSpeedUpDiscVo=activityVo:new()

function acSpeedUpDiscVo:updateSpecialData(data)
    -- -- 加速类型
    -- speedup={
    --     tech = {0.25, 0.75}, --科技
    --     troop = {0.25, 0.75}, --行军
    --     tankadd = {0.25, 0.75}, --造船
    --     tankdiy = {0.25, 0.75}, --改船
    --     building = {0.25, 0.75}, --建筑
    --     prop = {0.25, 0.75}, --道具 
    -- },

    -- --开启顺序, 从第一天开始，每天0点依次开启一个
    -- order = {"tech", "troop", "tankadd", "tankdiy", "building", "prop"},

    if self.speedup == nil then
      self.speedup = {}
    end

    if data.speedup ~= nil then
      self.speedup = data.speedup
    end
    
    if self.order == nil then
      self.order = {}
    end

    if data.order ~= nil then
      self.order = data.order
    end

    if self.version == nil then
      self.version = 1
    end
    
    if data.version then
      self.version =data.version
    end

    if self.currentCost == nil then
        self.currentCost = 0
    end

    if data.curr ~= nil then
        self.currentCost = data.curr
    end

    if self.cost == nil then
        self.cost = 0
    end

    if data.gems ~= nil then
        self.cost = data.gems
    end

    if self.rand == nil then
        self.rand = 0
    end

    if data.rand ~= nil then
        self.rand = tonumber(data.rand) * 10
        if G_isKakao()==true or G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" or G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
            self.rand =(1-tonumber(data.rand))*100
        else
            self.rand = tonumber(data.rand) * 10
        end

    end
end

function acSpeedUpDiscVo:resetDiscountAndCost()
    self.currentCost = 0
    self.cost = 0
    self.rand = 0
end
