acSearchEasterEggVo=activityVo:new()

function acSearchEasterEggVo:updateSpecialData(data)
    if self.floater == nil then
        self.floater = 1
    end
    if data.floaterWeight then
        self.floater = data.floaterWeight-- 城内漂浮物出现权重，1至100之间，值越大，越容易出现，原值是33
    end
	if data.reward then
        self.reward = data.reward
    end
    
    if self.eggs == nil then
        self.eggs = {}
        self.eggs[1] = 0
        self.eggs[2] = 0
        self.eggs[3] = 0
    end
    if data.egg1  then
        self.eggs[1] = data.egg1
    end
    if data.egg2  then
        self.eggs[2] = data.egg2
    end
    if data.egg3  then
        self.eggs[3] = data.egg3
    end
end