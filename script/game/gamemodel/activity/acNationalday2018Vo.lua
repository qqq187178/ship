acNationalday2018Vo=activityVo:new()
function acNationalday2018Vo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acNationalday2018Vo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            self.appear = data.cfg
        end
        
        if data.rankingList then
            self.rankingList =data.rankingList

            for k,v in pairs(data.rankingList) do
                print(tonumber(v[1]),tonumber(base.curZoneID), tonumber(v[2]),playerVoApi:getPlayerAid())
                if tonumber(v[1])==tonumber(base.curZoneID) and tonumber(v[2])==playerVoApi:getPlayerAid() then
                    self.currank=k
                end
            end
        end

        if data.gift then
            self.gift =data.gift
        end

        -- 记录每天任务的完成情况，领取情况
        -- d1~dn 第几天
        -- tk 任务进度  tk = {aa = 1,bb = 1,},
        -- fin 任务领取标志  fin = {t1 = 1,t2 = 1,},
        -- gf = 1, 免费宝箱
        if data.tk then
            self.tk=data.tk
        end

        if data.zf then
            self.zf=data.zf
        end

        if data.rw then
            self.rw=data.rw
        end

        if data.gx then
            self.gx=data.gx
        end

        -- 当前任务点数
        if data.n then
            self.myPoint=data.n
        end

        -- 任务点领取标志
        if data.tbox then
            self.tbox=data.tbox
        end

        if data.rewardTb then
            self.stepList=data.rewardTb.stepList
            self.groupList=data.rewardTb.groupList
            self.giftList=data.rewardTb.giftList
            self.taskList=data.rewardTb.taskList
            self.rateList=data.rewardTb.rateList
        end

        if data.nd_a1 then
            self.nd_a1=data.nd_a1
        end

        if data.nd_a2 then
            self.nd_a2=data.nd_a2
        end

        if data.score then
            self.score=data.score
        end

        if data.rLimit then
            self.rLimit=data.rLimit
        end

        if data.rNumLimit then
            self.rNumLimit=data.rNumLimit
        end

        if data.section then
            self.section=data.section
        end

        if data.rGetLimit then
            self.rGetLimit=data.rGetLimit
        end

        if data.gift then
            self.gift=data.gift
        end

        if data.rw then
            self.rw=data.rw
        end

        if data.rt then
            self.rt=data.rt
        end

        if data.alliancename then
            self.alliancename=data.alliancename
        end

        if data.score1 then
            self.score1=data.score1
        end

    end

end