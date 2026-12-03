acSjglVoApi={}

function acSjglVoApi:getAcVo()
	return activityVoApi:getActivityVo("sjgl")
end

function acSjglVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSjglVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acSjglVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acSjglVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	
	return false
end

function acSjglVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acSjglVoApi:showDialog(layerNum)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

	local acTitle="acSjgl_title_v"..vo.version
	local openDialog=acSjglDialog:new()
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acSjglVoApi:get(callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.sjgl then
				self:updateData(sData.data.sjgl)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acSjgl_get(realSwitchSubTab)
end

function acSjglVoApi:showBuffSD(layerNum,callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acSjglBuffSD"
	local td = acSjglBuffSD:new(callBack)
	local titleStr = getlocal("acQdzl_lb4")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 410, noTouch=true, closeCallBack=callBack}
	td:init(params)
end

function acSjglVoApi:selType(type,callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.sjgl then
				self:updateData(sData.data.sjgl)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acShgl_seltype(type,realSwitchSubTab)
end

function acSjglVoApi:selItemType1(layerNum,callBack,func)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acSjglSelItemType1SD"
	local td = acSjglSelItemType1SD:new(func)
	local titleStr = getlocal("pleaseToChoice")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 760, noTouch=true, closeCallBack=callBack}
	td:init(params)
end

function acSjglVoApi:rConver(costGem,use,callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			playerVoApi:setGems(playerVoApi:getGems()-costGem)
			if sData.data.sjgl then
				self:updateData(sData.data.sjgl)
			end
			if sData.data.sjgl and sData.data.sjgl.reward then
				if callBack then
					callBack(sData.data.sjgl.reward)
				end
			end
		end
	end
	socketHelper:acShgl_rConver(use,realSwitchSubTab)
end

function acSjglVoApi:selItemType2(type,layerNum,callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acSjglSelItemType2SD"
	local td = acSjglSelItemType2SD:new(type,callBack)
	local titleStr = getlocal("pleaseToChoice")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 600, noTouch=true}
	td:init(params)
end

function acSjglVoApi:aConver(idx,num,use,callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.sjgl then
				self:updateData(sData.data.sjgl)
			end
			if sData.data.sjgl and sData.data.sjgl.reward then
				local reward=FormatItem(sData.data.sjgl.reward)
				-- for k,v in pairs(reward) do
				-- 	G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
				-- end
				G_showRewardTip(reward,true)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acShgl_aConver(idx,num,use,realSwitchSubTab)
end