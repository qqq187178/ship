-- 多人活动数据中心
specialActivityVoApi=
{
    specialVo = nil, -- 多人活动数据
}

function specialActivityVoApi:updateSpecialVo()
	self.specialVo = {}
	local keys = {"serverCompetition","allianceDomainWar","oceanExpedition","greatRoute","invader","peakArena","resourcesWar","ybtz"}
	-- 海域战争
	if base.allianceDomainWar~=1 then
		for k,v in pairs(keys) do
			if v=="allianceDomainWar" then
				table.remove(keys,k)
			end
		end
	end
	--跨服大比拼
	if serverCompetitionVoApi:checkOpen()~=true then
		for k,v in pairs(keys) do
			if v=="serverCompetition" then
				table.remove(keys,k)
			end
		end
	end
	-- 远洋出征
	if oceanExpeditionVoApi:checkOpen()==false then
		for k,v in pairs(keys) do
			if v=="oceanExpedition" then
				table.remove(keys,k)
			end
		end
	end
	-- 伟大航线
	if greatRouteVoApi:checkOpen()==false then
		for k,v in pairs(keys) do
			if v=="greatRoute" then
				table.remove(keys,k)
			end
		end
	end
	-- 国土保卫战
	if invaderVoApi:isOpen() <= 0 then
		for k,v in pairs(keys) do
			if v=="invader" then
				table.remove(keys,k)
			end
		end
	end
	-- 巅峰竞技场
	if peakArenaVoApi:isOpen()==false then
		for k,v in pairs(keys) do
			if v=="peakArena" then
				table.remove(keys,k)
			end
		end
	end

	-- 资源战
	if resourcesWarVoApi:isOpen()==false then
		for k,v in pairs(keys) do
			if v=="resourcesWar" then
				table.remove(keys,k)
			end
		end
	end

	-- 佣兵挑战
	if ybtzVoApi:isOpen()==false then
		for k,v in pairs(keys) do
			if v=="ybtz" then
				table.remove(keys,k)
			end
		end
	end

	-- 初始化
	for k,v in pairs(keys) do
		local vo = {}
		vo.key=v
		if v=="allianceDomainWar" then
			vo.name=getlocal("allianceDomain_war")
			vo.iconPic = "allianceDomainIcon.png"
			vo.time = allianceDomainVoApi:getOpenTimeStr()
		elseif v=="serverCompetition" then
			vo.name=getlocal("serverCompetition_title")
			vo.iconPic = "serverCompete_icon.png"
			local st,et = serverCompetitionVoApi:getTime()
			vo.time = G_getDataTimeStr(st).."~"..G_getDataTimeStr(et)
		elseif v=="oceanExpedition" then
			vo.name=getlocal("oceanExpedition_title")
			vo.iconPic = "oe_main_icon.png"
			vo.iconBg = "blueBg.png"
			local st,et = oceanExpeditionVoApi:getTime()
			vo.time = G_getDataTimeStr(st).."~"..G_getDataTimeStr(et)
		elseif v=="greatRoute" then
			vo.name=getlocal("greatRoute_title")
			vo.iconPic = "greatRoute_icon.png"
			vo.iconBg = "blueBg.png"
			local st,et = greatRouteVoApi:getTime()
			vo.time = G_getDataTimeStr(st).."~"..G_getDataTimeStr(et)
		elseif v=="invader" then
			vo.name=getlocal("invader_title")
			vo.iconPic = "invader_icon.png"
			vo.iconBg = "blueBg.png"
			local st,et = invaderVoApi:getTime()
			vo.time = G_getDataTimeStr(st).."~"..G_getDataTimeStr(et)
		elseif v=="peakArena" then
			vo.name=getlocal("peakArena_title")
			vo.iconPic = "peakArena_icon.png"
			vo.iconBg = "blueBg.png"
			local st,et = peakArenaVoApi:getOpenTime()
			vo.time = G_getDataTimeStr(st).."~"..G_getDataTimeStr(et)
		elseif v=="resourcesWar" then
			vo.name=getlocal("resourceWar_title")
			vo.iconPic = "resourceWar_icon.png"
			vo.iconBg = "blueBg.png"
			local st,et = resourcesWarVoApi:getOpenTime()
			vo.time = G_getDataTimeStr(st).."~"..G_getDataTimeStr(et)
		elseif v=="ybtz" then
			vo.name=getlocal("ybtz_title")
			vo.iconPic = "ybtz_iconEnter.png"
			vo.iconBg = "blueBg.png"
			local st,et = ybtzVoApi:getTime()
			vo.time = G_getDataTimeStr(st).."~"..G_getDataTimeStr(et)
		end
		table.insert(self.specialVo,vo)
	end
end

function specialActivityVoApi:getSpecialTb()
	self:updateSpecialVo()
	return self.specialVo
end

function specialActivityVoApi:showDialog(layerNum,funcType)
	if funcType=="allianceDomainWar" then
		if allianceVoApi:isHasAlliance()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
            do return end
        end
		allianceDomainVoApi:showAllianceDomainActivityDialog(layerNum)
	elseif funcType=="serverCompetition" then
        if serverCompetitionVoApi:checkOpen()==false then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
            do return end
        end
        -- 记录已经进入，不在转圈
        serverCompetitionVoApi:setDailyLoginActivity()
        local flag,level = serverCompetitionVoApi:checkOpenLv()
		if flag==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_explore_unlock",{level}),28)
            do return end
        end
		serverCompetitionVoApi:showMainDialog(layerNum)
	elseif funcType=="oceanExpedition" then
        oceanExpeditionVoApi:showMainDialog(layerNum)
    elseif funcType=="greatRoute" then
    	greatRouteVoApi:showMainDialog(layerNum)
    elseif funcType=="invader"then
    	if invaderVoApi:isOpen() > 0 then
    		if tonumber(playerVoApi:getPlayerLevel())<3 and tonumber(playerVoApi:getMapX())==-1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{3}),28)
    		else
		    	G_closeAllCommonDialog()
				mainUI:changeToWorld()
				if invaderVoApi:checkIfInited() == true then
					if mainUI and mainUI.updateInvader then
			            mainUI:updateInvader(true,true)
			        end
			    end
		    end
	    end
	elseif funcType=="peakArena" then
		peakArenaVoApi:showHelloDialog(layerNum)
	elseif funcType=="resourcesWar" then
        require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarDialog"
        resourceWarDialog:showDialog(3)
	elseif funcType=="ybtz" then
		ybtzVoApi:showMainDialog(layerNum)
	end
end

-- 获取可领奖数量
function specialActivityVoApi:getCanRewardNum()
	self:updateSpecialVo()
	local num = 0
	for k,v in pairs(self.specialVo) do
		if k=="allianceDomainWar" then
			-- 海域战争领奖期需要判断可领数量
			if allianceDomainVoApi:getDomainWarStatus()==4 then
				if allianceDomainVoApi:checkDomainWarAllianceReward()==true then
					num = num + 1
				end
				if allianceDomainVoApi:checkDomainWarPersonReward()==true then
					num = num + 1
				end
			end
		elseif k=="serverCompetition" then

		elseif k=="invader" then
			local cfg = invaderVoApi:getKilledRewardCfg()
			for k,v in pairs(cfg) do
				if invaderVoApi:getKilledRewardHadState(v.stall) == 0 and invaderVoApi:checkIfKilledRewardCanGet(v.stall) == true then
				   num = num + 1
				end
			end
		elseif k=="peakArena" then
			num = peakArenaVoApi:getRedPointNum()
		end
	end
	return num
end

-- 获取多人活动的数量
function specialActivityVoApi:getSpecialActivityNum()
	self:updateSpecialVo()
	local num = SizeOfTable(self.specialVo) or 0
	return num
end

-- 多人活动是否转圈
function specialActivityVoApi:checkFlicker()
	if allianceDomainVoApi:checkPromptForSign()==true then
        do return true end
    end
    if serverCompetitionVoApi:checkFlicker()==true then
    	do return true end
    end
    if peakArenaVoApi:checkFlicker()==true then
    	do return true end
    end
	if ybtzVoApi:checkHasMR() == true then
		do return true end
	end
    do return false end
end

function specialActivityVoApi:clear()
	self.specialVo=nil
end
