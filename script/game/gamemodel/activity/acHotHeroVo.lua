acHotHeroVo=activityVo:new()

function acHotHeroVo:updateSpecialData(data)
	if data.cost1 then
		self.cost1 = data.cost1
	end
	if data.cost2 then
		self.cost2 = data.cost2
	end

    if data.heroalter  then
        self.heroIdList = data.heroalter
    end
    
    if data.showList1  then
        self.showList1 = data.showList1
    end

    if data.showList2  then
        self.showList2 = data.showList2
    end

    if data.hotPoints then
        self.curScore = data.hotPoints
    end

    if data.box then
        self.boxState = data.box
    end

    if data.t then
        self.lastTime=data.t
    end

    if data.boxinfo then
        self.boxAward = data.boxinfo
    end

    if data.scorelimit then
        self.boxScore = data.scorelimit
    end
end