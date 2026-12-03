acPfzmVoApi={
	name="pfzm",
}

function acPfzmVoApi:getAcVo()
	return activityVoApi:getActivityVo("pfzm")
end

function acPfzmVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acPfzmVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acPfzmVoApi:getShopList()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local sTb=G_clone(cfg.changeList) or {}
	local canReward=false
	for k,v in pairs(sTb) do
		local info=cfg.changeList[k]
		local excNum = vo.exc[k] or 0
		local lastNum=info.limit- excNum
		local costItem=FormatItem(info.cost)[1]
		if costItem then
			local hasNum=bagVoApi:getItemNumId(costItem.id)
			local isCache=self:getCheckTb(v.index)
			
			if isCache and isCache=="true" then--设置了提醒
				addNum=10000
			else--没设置提醒
				addNum=1000
			end
			
			if lastNum<1 then
				addNum=addNum*1--次数不足
			elseif hasNum<costItem.num then
				addNum=addNum*2--积分不够
			else
				addNum=addNum*3--积分足够
			end
			v.sIdx=addNum+(100-v.index)
			if addNum>=30000 then
				canReward=true
			end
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

function acPfzmVoApi:getCheckTb(idx)
	local vo=self:getAcVo()
	local cacheKey="ac_pfzm_check"..playerVoApi:getUid()..vo.et
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey..idx)
	return str
end

function acPfzmVoApi:setCheckTb(idx,isV)
	local vo=self:getAcVo()
	local cacheKey="ac_pfzm_check"..playerVoApi:getUid()..vo.et
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey..idx,isV==true and "true" or "false")
end

function acPfzmVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acPfzmVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.exc then
		local a,canDraw=self:getShopList()
		return canDraw
	else
		return false
	end
end

function acPfzmVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acPfzmVoApi:showDialog(layerNum, closeCallFunc, titleKey)
	local vo=self:getAcVo()
	local tabTb ={getlocal("ac_pfzm_tab1_v50"),getlocal("ac_pfzm_tab2_v50")}
	local acTitle=zdyhdzVoApi:getAcNameByKey("pfzm")
	if acTitle and acTitle ~= "" then
	else
		acTitle = getlocal("base_skin_name_194")
	end
	local openDialog=acPfzmDialog:new(closeCallFunc)
	local vd
	if vo.version == 7 or vo.version == 8 then
		vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true, tabDisplayType="Christmas2023"});
	else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	end
	sceneGame:addChild(vd,layerNum + 1)
end

function acPfzmVoApi:getFuncPropItem()
	local vo = acPfzmVoApi:getAcVo()
    local cfg = vo.acCfg
    local costItem=FormatItem(cfg.showItem)[1]
    return costItem
end

function acPfzmVoApi:getCommonPropItem()
	local wanNengZhangItem={p={p3031=1}}
    wanNengZhangItem=FormatItem(wanNengZhangItem)[1]
    return wanNengZhangItem
end

