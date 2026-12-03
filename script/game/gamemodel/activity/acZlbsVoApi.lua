acZlbsVoApi={}

function acZlbsVoApi:getAcVo()
	return activityVoApi:getActivityVo("zlbs")
end

function acZlbsVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZlbsVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acZlbsVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et and base.serverTime>vo.st then
		return false
	end
	return true
end

function acZlbsVoApi:buffState()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et-86400 and base.serverTime>vo.st then
		return false
	end
	return true
end

function acZlbsVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	
	local hasR = false
	local rList = cfg.topUpList
	for k, v in pairs(rList) do
		if self:getBoxRFlag(k) == 1 then
			hasR = true
			do break end
		end
	end
	return hasR
end

-- 某个充值进度宝箱奖励的领取状态 0 未达到条件  1 可领取  2 已领取
function acZlbsVoApi:getBoxRFlag(boxIndex)
	local rFlag = 0
	local vo = self:getAcVo()
	local cfg=self:getCfg()
	if vo and activityVoApi:isStart(vo) then
		local bCfg = cfg.topUpList[boxIndex]
		local rechargeNum = vo.goldNum
		if rechargeNum >= bCfg.gemNeed then
			rFlag = 1
			if vo.rewardTb then
				for k, v in pairs(vo.rewardTb) do
					if v == boxIndex then
						rFlag = 2
						do break end
					end
				end
			end
		else
			rFlag = 0
		end
	end
	return rFlag
end

function acZlbsVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZlbsVoApi:showDialog(layerNum)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

	local acTitle="acZlbs_title_v"..vo.version
	local openDialog=acZlbsDialog:new()
	local tabTb = {getlocal("acZlbs_tab1_v"..vo.version),getlocal("acZlbs_tab2_v"..vo.version)}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acZlbsVoApi:showRewardDialog(params)
	-- 奖励数据
	local vo = self:getAcVo()
	local rTb = {}
	for k, v in pairs(vo.acCfg["rankList"]) do
		local temData = {rank=v.rank, r=v.r}
		table.insert(rTb, temData)
	end

    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
    local td = acFtyxRankRewardDialog:new()
	local initData = {
        layerNum = params.layerNum,
        titleStr = getlocal("ac_jjhd_award"),
        noTouch = true,
        type = "zlbs",
		rankList = rTb,
    }
    td:init(initData)
end