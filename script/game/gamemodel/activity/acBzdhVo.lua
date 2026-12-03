acBzdhVo=activityVo:new()
function acBzdhVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.costItem={p={p4814=1,index=1}}
	return nc
end

function acBzdhVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acBzdhVo")
        if data.cost1 then
            self.cost1=data.cost1
        end
        if data.cost2 then
            self.cost2=data.cost2
        end
        if data.heroList then
            self.heroList=data.heroList
        end
        if data.heroMatch then
            self.heroMatch=data.heroMatch
        end
        if data.hero then
            self.hero=data.hero
        end
        if data.itemShow then
            self.itemShow=data.itemShow
        end
        if data.costGems then
            self.costGems=data.costGems
        end

        if data.point2 then
            self.point2=data.point2
        end
        if data.e1 then
            self.e1=data.e1
        end
        if data.point1 then
            self.point1=data.point1
        end
        if data.e2 then
            self.e2=data.e2
        end
        if data.e3 then
            self.e3=data.e3
        end
        if data.heroexp then
            self.heroexp=data.heroexp
        end
        if data.props then
            self.props=data.props
        end
        if data.randresult then
            self.randresult=data.randresult
        end
        if data.randtickets then
            self.randtickets=data.randtickets
        end
        ----------------------------------------
        if data.rewardTb then
            self.rewardTb = data.rewardTb
        end

        if data.target then
            self.target = data.target
        end

        if data.t then
            self.t = data.t
        end
    end
end
