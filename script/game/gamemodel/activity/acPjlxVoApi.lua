acPjlxVoApi={
	
}

function acPjlxVoApi:getAcVo()
	return activityVoApi:getActivityVo("pjlx")
end

function acPjlxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acPjlxVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acPjlxVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acPjlxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acPjlxVoApi:isOver()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et-24*3600 then
        return false
    end
    return true
end

function acPjlxVoApi:isShowGift(idx)
	local vo = self:getAcVo()
	local cfg = vo.acCfg
    local isDraw = vo.rlog2[idx]==1
    --local lastNum = cfg.partnerLimit-vo.rlog1[idx]
    local canDraw = vo.score[idx]>=cfg.rLimit
    local isOver = self:isOver()
    local isShow = isOver == true and canDraw == true and isDraw == false
    return isShow
end

function acPjlxVoApi:canReward()
	return false
end

function acPjlxVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end

function acPjlxVoApi:showDialog(layerNum)
	local  vo = self:getAcVo()

	if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end
	
	local acTitle = "activity_pjlx_title"
	local openDialog = acPjlxDialog:new()
	local tabTb ={getlocal("ac_pjlx_tab1"),getlocal("ac_pjlx_tab2"), getlocal("ac_pjlx_tab3")}
	if vo.version and vo.version > 7 then
		acTitle = "activity_pjlx_title_v" .. vo.version
		tabTb = {getlocal("ac_pjlx_tab1_v" .. vo.version),getlocal("ac_pjlx_tab2_v" .. vo.version), getlocal("ac_pjlx_tab3_v" .. vo.version)}
	end
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acPjlxVoApi:getCostItem()
	local vo = self:getAcVo()
	local cfg = vo.acCfg
	return FormatItem(cfg.costItem)[1]
end

function acPjlxVoApi:showBuyHelpPropSD(layerNum, rCallBack, item, costNum, maxNum)
	local params = {} -- newSmall的基础参数
	params.layerNum = layerNum
	params.titleStr = getlocal("buy")
	params.width = 540
	params.height = 450
	params.jpgBg = true

	params.dataTb = {} -- newSmall的特殊处理参数
	params.dataTb.selectCallBack = rCallBack
	params.dataTb.item = item
	params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
	params.dataTb.selectMax = maxNum
	params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
	params.dataTb.costItem = { pic = "IconGold.png", num = costNum, scale = 1}
	
	G_showSelectNumNewSD(params)
end