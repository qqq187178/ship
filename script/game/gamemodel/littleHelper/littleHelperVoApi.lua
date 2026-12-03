littleHelperVoApi={
    lastGetListTs = 0,
	allQuestionVo = nil,
	readStrategy  = nil,
}
function littleHelperVoApi:clear()
	self.lastGetListTs = 0
    self.allQuestionVo = nil
    self.allQuestionVo = {}
    self.readStrategy  = nil
end

function littleHelperVoApi:getHelperCfgByIndex(index)
	if index == 1 then
		-- 幸运探宝
		local luckyLotteryStepId = 24
		if base.supplyShop == 1 then
			luckyLotteryStepId = 44
		end

		return {
	        {name=getlocal("littleHelper_moreResource"),event="moreResource",stepid=5},--大量资源
	        {name=getlocal("littleHelper_seniorShip"),event="produceShip",stepid=13,homeBuild=11},--高级舰队
	        {name=getlocal("littleHelper_seniorTech"),event="seniorTech",stepid=21,homeBuild=3},--高级科技
	        {name=getlocal("littleHelper_activityGift"),event="activityGift",stepid=9},--活动礼包
	        {name=getlocal("littleHelper_loginGift"),event="loginGift",stepid=11},--登陆礼包
	        {name=getlocal("littleHelper_motive"),event="motive",stepid=luckyLotteryStepId}--找点刺激
        }
    elseif index == 2 then
    	return {
	        {name=getlocal("littleHelper_toChat"),event="toChat",stepid=26},--世界聊天
	        {name=getlocal("littleHelper_addFriends"),event="addFriends",stepid=28},--互加好友
	        {name=getlocal("littleHelper_toLookRank"),event="toLookRank",stepid=30},--查看排行
	        {name=getlocal("littleHelper_toAlliance"),event="toAlliance",stepid=40,homeBuild=7}--我的军团
        }
    elseif index == 3 then
    	local tb = {}
    	if heroVoApi:heroHonor2IsOpen() == true then
    		table.insert(tb,{id=1,name=getlocal("hero_honor_hero_tab_3"),type="herofeat2",sub={3,3}})--二次授勋
		end
		if base.warStatueSwitch == 1 then
			table.insert(tb,{id=2,name=getlocal("warStatue_title"),type="warStatue", sub={5,2}})--战争塑像
	    end
	    if armorMatrixVoApi:checkArmorShopOpen()==true then
	        table.insert(tb,{id=3,name=getlocal("littleHelperNew_armor"),type="armor",sub={3,3}})--橙色方阵
	    end
	    if base.oceanCenterSwitch == 1 then   
		    table.insert(tb,{id=4,name=getlocal("oceanExpedition_title"),type="ocean",sub={11,4}})--远洋出征
	    end
	    if base.avt == 1 then
	        table.insert(tb,{id=5,name=getlocal("achievement_title"),type="achievement",sub={6,4}})--成就系统
	    end
	    if base.bestMixerSwitch == 1 then
	        table.insert(tb,{id=6,name=getlocal("bestMixer_name"),type="bestMixer",sub={3,4,4}})--成就系统
	    end
	    if base.medalSwitch == 1 then
            table.insert(tb,{id=7,name=getlocal("medal_system"),type="medal",sub={4,4}})--徽章系统
	    end
	    if base.alienArmsSwitch==1 then
	    	table.insert(tb,{id=8,name=getlocal("alienArms_name"),type="alienArms",sub={7,5}}) -- 异星战略开关
	    end
	    if base.baseSkinSwitch2 == 1 then
	       table.insert(tb,{id=9,name=getlocal("baseSkin_title"),type="baseSkin",sub={4,2}}) -- 基地装扮
	    end
	    if base.redEquipSwitch==1 then
	    	table.insert(tb,{id=10,name=getlocal("littleHelperNew_title"),type="redEquip",sub={5,3}}) -- 红色超级装备
	    end
	    if base.boatSkinSwitch==1 then
	    	table.insert(tb,{id=11,name=getlocal("boatSkin_title"),type="boatSkin",sub={5,3}}) -- 战舰涂装
	    end
	    if base.tacticalSwitch == 1 then
	    	table.insert(tb,{id=12,name=getlocal("tactical_title"),type="tactical",sub={5,3}}) -- 战术组件
	    	table.insert(tb,{id=13,name=getlocal("tacLottery_title"),type="tacLottery",sub={4,3}}) -- 刺激探宝
	    end
	    if base.plane == 1 and base.plane2 == 1 then
	    	table.insert(tb,{id=14,name=getlocal("report_optimize_planeOl"),type="planeOl",sub={5,3}}) -- 战机过载
	    end
	    if base.warDirectorSwitch==1 then
	    	table.insert(tb,{id=15,name=getlocal("warDirect_title"),type="warDirector",sub={6,4}}) -- 战争指挥部
	    end
	    return tb
	end
	return nil
end

function littleHelperVoApi:getStrategyOpenLvByType(sType)
	local openLv
	if sType == "warStatue" and warStatueVoApi then
    	openLv = warStatueVoApi:getBuildingUnlockLevel()
    elseif sType == "ocean" and oceanExpeditionVoApi then
    	openLv = oceanExpeditionVoApi:getPermitLevel()
    elseif sType == "achievement" and achievementVoApi then
    	local cfg = achievementVoApi:getAchievementCfg()
    	if cfg then
	    	openLv = cfg.openLevel
	    end
	elseif sType == "bestMixer" and bestMixerVoApi then
    	openLv = bestMixerVoApi:getPermitLevel()
    elseif sType == "medal" and medalVoApi then
    	openLv = medalVoApi:getPermitLevel()
    elseif sType == "warDirector" and warDirectorVoApi then
    	openLv = warDirectorVoApi:getOpenLevel()
    elseif sType == "alienArms" and alienArmsVoApi then
    	openLv = alienArmsVoApi:getPermitLevel()
    elseif sType == "redEquip" and superEquipVoApi then
    	openLv = superEquipVoApi:getPermitLevel()
    elseif sType == "boatSkin" and boatSkinVoApi then
    	openLv = boatSkinVoApi:getOpenLevel()
    elseif (sType == "tactical" or sType == "tacLottery") and tacticalVoApi then
    	openLv = tacticalVoApi:getPermitLevel()
    elseif sType == "planeOl" and planeOverLoadVoApi then
    	openLv = planeOverLoadVoApi:getUnlockLv()
    end
    return openLv
end

function littleHelperVoApi:getQuestionLvLimit()
	return playerCfg.quesLevel
end

function littleHelperVoApi:getQuestionData(callback)
	if self.allQuestionVo == nil or  base.serverTime > self.lastGetListTs + 60 then
		local function onRequestEnd(fn,data)
	        local ret,sData=base:checkServerData(data)
	        if ret==true then
	          if sData.data and sData.data.list then
	            self:initQuestions(sData.data.list)
	            self.lastGetListTs = base.serverTime
	            mainUI:updateGuideGirlFlicker()
	            if callback then
	            	callback()
	            end
	          end
	        end
	    end
	    socketHelper:getLittleHelperQuestionList(onRequestEnd)
	elseif callback then
		callback()
	end
end

function littleHelperVoApi:initQuestions(data)
	self.allQuestionVo={}
    require "luascript/script/game/gamemodel/littleHelper/littleHelperQuestionVo"
	if data then
		local key="newhelper@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
		local keyValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
		local valueTable
		if keyValue and keyValue ~= "" then
			valueTable = Split(keyValue,"-")
		end
		for k,v in pairs(data) do
			if v[4] == nil or base.serverTime < tonumber(v[4]) then
			    local qvo = littleHelperQuestionVo:new()
			    qvo:initWithData(v[1],v[2],v[3],v[4],nil,nil,0)
			    local isNew = true
			    if valueTable then
			    	for kk,vv in pairs(valueTable) do
			    		if tonumber(vv) == tonumber(v[1]) then
			    			isNew = false
			    			do break end
			    		end
			    	end
			    end
			    qvo:setIsNew(isNew)
		        table.insert(self.allQuestionVo,qvo)
		    end
		end
	end
end

function littleHelperVoApi:getQuestionById(id)
	if self.allQuestionVo and id then
		for k,v in pairs(self.allQuestionVo) do
			if v.id and v.id == id then
				return v
			end
		end
	end
	return nil
end


function littleHelperVoApi:getQuestionDetail(qId,callback)
	local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
          if sData.data then
          	local info = sData.data.info
          	if self.allQuestionVo and qId then
				for k,v in pairs(self.allQuestionVo) do
					if v.id and v.id == qId then
						v:initWithData(qId,nil,nil,nil,info.gift,info.content,info.r)
					end
				end
			end
            mainUI:updateGuideGirlFlicker()
            if callback then
            	callback()
            end
          end
        end
    end
    socketHelper:getQuestionDetail(qId,onRequestEnd)
end

function littleHelperVoApi:getShowQuestions()
	local showQuestions = {}
	if self.allQuestionVo then
		local len = SizeOfTable(self.allQuestionVo)
	    if len > 0 then
	        for i=1,len do
	        	local questionVo = self.allQuestionVo[i]
		        if questionVo:getFinished() == 0 and (questionVo.endTs == nil or base.serverTime < questionVo.endTs) and (questionVo.lv == nil or playerVoApi:getPlayerLevel()>=questionVo.lv) then
		            table.insert(showQuestions,questionVo)
		        end
	        end
	    end
	end
	return showQuestions
end

function littleHelperVoApi:commitQuestion(id,answers,callback)
	local answerStrTb = {}
	for k,v in pairs(answers) do
		if v and type(v) == "table" then
            local str
            for i=1,SizeOfTable(v) do
            	if str == nil then
            		str = v[i]
            	else
	            	str = str.."_"..v[i]
	            end
            end
            answerStrTb[k] = str
		else
			answerStrTb[k] = v
		end
	end
	local function commitBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
	        local questionVo = littleHelperVoApi:getQuestionById(id)
	        questionVo:setFinished()
	        if callback then
	        	callback()
	        end
	        local reward
	        if sData.data and sData.data.reward then
	        	reward = FormatItem(sData.data.reward)
	        else
	        	reward = FormatItem(questionVo.reward)
	        end
		    for k,v in pairs(reward) do
		       G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
		    end
		    G_showRewardTip(reward,true)
	    end
	end
	socketHelper:littleHelperCommitQuestion(id,answerStrTb,commitBack)
end

function littleHelperVoApi:checkIfHadNewQuestion()
	local showQuestions = self:getShowQuestions()
	for k,v in pairs(showQuestions) do
		if v and v:getIsNew() == true then
			return true
		end
	end
	return false
end

function littleHelperVoApi:checkIfHadNewStrategy()
	if self.readStrategy == nil then
		self.readStrategy = {}
		local key="newhelper2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
        local keyValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
        if keyValue and keyValue ~= "" then
            local valueTable = Split(keyValue,"-")
            for k,v in pairs(valueTable) do
            	self.readStrategy[tonumber(v)] = 1
            end
        end
    end
    local cfg = self:getHelperCfgByIndex(3)
    for k,v in pairs(cfg) do
    	if self.readStrategy[v.id] == nil then
    		return true
    	end
    end

	return false
end

function littleHelperVoApi:checkIfHadNewGuide()
	if (base.gameStrategy == 1 and self:checkIfHadNewStrategy() == true) or self:checkIfHadNewQuestion() == true then
		return true
	end
	return false
end

--查看新的调查问卷
function littleHelperVoApi:viewNewQuestion(id)
	if self.allQuestionVo then
		for k,v in pairs(self.allQuestionVo) do
			if v and v.id and v.id == id and v:getIsNew() == true then
				v:setIsNew(false)
				mainUI:updateGuideGirlFlicker()
				local key="newhelper@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	            local keyValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
	            if keyValue == nil or keyValue == "" then
	                keyValue = id
	            else
	                keyValue = keyValue.."-"..id
	            end
	            CCUserDefault:sharedUserDefault():setStringForKey(key,keyValue)
	            CCUserDefault:sharedUserDefault():flush()
			end
		end
	end
end

function littleHelperVoApi:checkIfIsNewStrategy(id)
	if self.readStrategy and self.readStrategy[id] == nil then
		return true
	end
	return false
end

--查看新的游戏攻略
function littleHelperVoApi:viewNewGameStrategy(id)
	if self.readStrategy and self.readStrategy[id] == nil then
		self.readStrategy[id] = 1
		mainUI:updateGuideGirlFlicker()
		local key="newhelper2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
        local keyValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
        if keyValue == nil or keyValue == "" then
            keyValue = id
        else
            keyValue = keyValue.."-"..id
        end
        CCUserDefault:sharedUserDefault():setStringForKey(key,keyValue)
        CCUserDefault:sharedUserDefault():flush()
	end
end
