acHyhxVo = activityVo:new()

function acHyhxVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.rankingList={}
    self.currank=0
    self.rightTb={0,0,0,0,0,0}
    return nc
end

--解析来自服务器的活动配置数据
function acHyhxVo:updateSpecialData(data)
	if data.tk then
		self.tk = data.tk
	end
	if data.rewardTb then
		self.taskList = data.rewardTb.taskList
		self.pool1 = data.rewardTb.pool1
		self.pool2 = data.rewardTb.pool2
		self.pool3 = data.rewardTb.pool3
        self.pool4 = data.rewardTb.pool4
        self.pool5 = data.rewardTb.pool5
        self.pool6 = data.rewardTb.pool6
		self.rank = data.rewardTb.rank
		self.trank = data.rewardTb.trank
	end

	if data.rLimit then
        self.rLimit=data.rLimit--排行榜上榜限制
    end
    if data.section then
        self.section=data.section--排名区间
    end
    if data.rGetLimit then
        self.rGetLimit=data.rGetLimit--排行榜奖励限制领取人数
    end
    if data.rLeaderLimit then
        self.rLeaderLimit=data.rLeaderLimit--排行榜团长奖励限制领取人数
    end
    if data.rankingList then
        self.rankingList=data.rankingList

        for k,v in pairs(data.rankingList) do
            if tonumber(v[2])==tonumber(playerVoApi:getPlayerAid()) and tonumber(v[1])==tonumber(base.curZoneID) then
                self.currank=k
            end
        end
    end

    if data.steps then
        self.steps=data.steps
    end

    if data.abox then
        self.rightTb[1]=data.abox.p1 or 0
        self.rightTb[2]=data.abox.p2 or 0
        self.rightTb[3]=data.abox.p3 or 0
        self.rightTb[4]=data.abox.p4 or 0
    end

    if data.att then
        self.rightTb[5]=data.att.p5 or 0
    end

    if data.kill then
        self.rightTb[6]=data.kill.p6 or 0
    end

    if data.hyhx_a1 then
        self.hyhx_a1=data.hyhx_a1
    end

    if data.n then
        self.n=data.n
    end

    if data.index then
        self.index=math.max(data.index,1)
    end

    if data.cells then
        self.cells=data.cells
    end

    if data.cost1 then
        self.cost1=data.cost1
    end

    if data.cost2 then
        self.cost2=data.cost2
    end

    if data.costUp then
        self.costUp=data.costUp
    end

    if data.bn then
        self.bn=data.bn
    end

    if data.bi then
        self.bi=data.bi
    end

    if data.rt1 then
        self.rt1=data.rt1
    end

    if data.rt2 then
        self.rt2=data.rt2
    end

    if data.r then
        self.r=data.r
    end



end