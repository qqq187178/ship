acRecruitVoApi={
	
}

function acRecruitVoApi:getAcVo()
	return dailyActivityVoApi:getActivityVo("recruit")
end

function acRecruitVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acRecruitVoApi:getShopList()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local sTb=G_clone(cfg.shopList) or {}
	local canReward=false
	for k,v in pairs(sTb) do
		local info=cfg.shopList[k]
		local lastNum=info.limit-vo.exc[k]
		local costNum=info.cost
		local hasNum=vo.jf
		local isCache=self:getCheckTb(v.index)
		
		if isCache and isCache=="true" then--设置了提醒
			addNum=10000
		else--没设置提醒
			addNum=1000
		end
		
		if lastNum<1 then
			addNum=addNum*1--次数不足
		elseif hasNum<costNum then
			addNum=addNum*2--积分不够
		else
			addNum=addNum*3--积分足够
		end
		v.sIdx=addNum+(100-v.index)
		if addNum>=30000 then
			canReward=true
		end
	end

	local function sortFunc(a,b)
        if a and b and a.sIdx and b.sIdx then
            return a.sIdx>b.sIdx
        end
    end
    table.sort(sTb,sortFunc)

	return sTb,canReward
end

function acRecruitVoApi:getTaskName(type,paramTb)
	return getlocal("ac_recruit_task_"..type, paramTb)
end

function acRecruitVoApi:getBkgPic()
	local bkgStr="public/acrecruit/ac_recruit_bkg_de.jpg"
	if G_isGermony() then
		bkgStr = "public/acrecruit/ac_recruit_bkg_"..G_getCurChoseLanguage()..".jpg"
	end
	return bkgStr
end

function acRecruitVoApi:getCheckTb(idx)
	local vo=self:getAcVo()
	local cacheKey="ac_pfzm_check"..playerVoApi:getUid()..base.recruit
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey..idx)
	return str
end

function acRecruitVoApi:setCheckTb(idx,isV)
	local vo=self:getAcVo()
	local cacheKey="ac_pfzm_check"..playerVoApi:getUid()..base.recruit
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey..idx,isV==true and "true" or "false")
end

