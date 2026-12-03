acYjxdVoApi={}

function acYjxdVoApi:getAcVo()
	return activityVoApi:getActivityVo("yjxd")
end

function acYjxdVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYjxdVoApi:canReward()
	return false
end

function acYjxdVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end

function acYjxdVoApi:getTaskInfo(taskIndex)
	local vo = self:getAcVo()
	local tb = {}
	for k,v in pairs(vo.acCfg.taskList[taskIndex]) do
		local cfg = v
		local info
		if taskIndex == 1 then 
			info = vo.task[cfg.index]
		elseif  taskIndex == 2 then
			info = vo.task[cfg.index + SizeOfTable(vo.acCfg.taskList[1])]
		elseif  taskIndex == 3 then
			info = vo.task[cfg.index + SizeOfTable(vo.acCfg.taskList[1]) + SizeOfTable(vo.acCfg.taskList[2])]
		end
		local finishnum = cfg.value1
        if cfg.type == "yj7" or cfg.type == "yj8" then
            local taskcindex = 0
            if taskIndex == 1 then
                taskcindex = cfg.index
            elseif taskIndex == 2 then
                taskcindex = cfg.index + SizeOfTable(vo.acCfg.taskList[1])
            elseif taskIndex == 3 then
                taskcindex = cfg.index + SizeOfTable(vo.acCfg.taskList[1]) + SizeOfTable(vo.acCfg.taskList[2])
            end
            finishnum = vo.acCfg.taskListC[taskcindex].value1
        end
		local sortIdx = cfg.index
		if info[2] > 0 then
			sortIdx = cfg.index + 1000
		elseif info[1] >= finishnum then
			sortIdx = cfg.index + 10
		else
			sortIdx = cfg.index + 100
		end
		table.insert(tb, {cfg = cfg, info = info, sortIdx = sortIdx})
	end
    
    local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

function acYjxdVoApi:setShipInformation(shipId, status) -- 设置船的使用状态
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = "yjxd"..zoneId..uid.."ship"..shipId
	CCUserDefault:sharedUserDefault():setStringForKey(key, status)
	CCUserDefault:sharedUserDefault():flush()	
end

function acYjxdVoApi:getShipInformation(shipId) ---得到船的使用状态
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = "yjxd"..zoneId..uid.."ship"..shipId
	local status = CCUserDefault:sharedUserDefault():getStringForKey(key)
	if status ~= nil and status ~= "" then
		return tonumber(status)
	end
end

function acYjxdVoApi:setShipInformationPost(tag, shipId) -- 标记在某个点是某个船
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = "yjxd"..zoneId..uid.."ship"..tag
	CCUserDefault:sharedUserDefault():setStringForKey(key, shipId)
	CCUserDefault:sharedUserDefault():flush()	
end

function acYjxdVoApi:getShipInformationPost(tag) --得到某个点的船
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = "yjxd"..zoneId..uid.."ship"..tag
	local status = CCUserDefault:sharedUserDefault():getStringForKey(key)
	return status
end

function acYjxdVoApi:setHeroInformation(hero,status) -- 标记将领的使用状态
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = "yjxd"..zoneId..uid.."hero"..hero
	CCUserDefault:sharedUserDefault():setStringForKey(key, status)
	CCUserDefault:sharedUserDefault():flush()	
end

function acYjxdVoApi:getHeroInformation(hero) -- 得到将领的使用状态
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = "yjxd"..zoneId..uid.."hero"..hero
	local status = CCUserDefault:sharedUserDefault():getStringForKey(key)
	if status ~= nil and status ~= "" then
		return tonumber(status)
	end
end

function acYjxdVoApi:setHeroInformationPost(tag, hero) -- 标记将领在哪个格子
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = "yjxd"..zoneId..uid.."hero"..tag
	CCUserDefault:sharedUserDefault():setStringForKey(key, hero)
	CCUserDefault:sharedUserDefault():flush()	
end

function acYjxdVoApi:getHeroInformationPost(tag)  -- 得到某个格子的将领
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = "yjxd"..zoneId..uid.."hero"..tag
	local status = CCUserDefault:sharedUserDefault():getStringForKey(key)
	return status
end


function  acYjxdVoApi:cleanShipInfo()
	for i = 1 , 6 do
		self:setShipInformationPost(i, "")
	end
	local vo = self:getAcVo()
	for j = 1 , SizeOfTable(vo.ships) do
		self:setShipInformation(vo.ships[j], 0)
	end
end

function  acYjxdVoApi:cleanHeroInfo()
	for i = 1 , 6 do
		self:setHeroInformationPost(i, "")
	end
	local vo = self:getAcVo()
	for j = 1 , SizeOfTable(vo.hero) do
		self:setHeroInformation(vo.hero[j], 0)
	end
end

function acYjxdVoApi:setCid(cid)
	self.cild = cid
end

function acYjxdVoApi:setAid(aid)
	self.aild = aid
end

function acYjxdVoApi:getCid()
	if self.cild ~= nil then
		return self.cild
	end
end

function acYjxdVoApi:getAid()
	if self.aild ~= nil then
		return self.aild
	end
end

function acYjxdVoApi:getCileiIsBoss()
	if self.aild ~= nil then
		local vo = self:getAcVo()
		local cfg = vo.acCfg
		if cfg.levelList[self.aild].isEnd ~= nil and cfg.levelList[self.aild].isEnd == 1 then
			return true
		else
			return false
		end
		
	else
		return false
	end
end

function acYjxdVoApi:getNowThemId()
	local vo = self:getAcVo()
	local time = base.serverTime -vo.st
	local id = math.ceil(time / (86400 * 2))
	return id
end

function acYjxdVoApi:getCileiIsChangefid()
	if self.cild ~= nil then
		local vo = self:getAcVo()
		local cfg = vo.acCfg
		if cfg.cellList[self.cild].cType == 4 then
			return true
		else
			return false
		end
		
	else
		return false
	end
end

function acYjxdVoApi:canReward()
	local vo = self:getAcVo()
	if vo ~= nil  and vo.task ~= nil then
		for k,v in pairs(vo.acCfg.taskListC) do
			local cfg = v
			local info = vo.task[cfg.index]
			if info[1] >= cfg.value1 and info[2] == 0 then
				return true
			end
		end
	end
	return false
end


function acYjxdVoApi:getCileiType()
	if self.cild ~= nil then
		local vo = self:getAcVo()
		local cfg = vo.acCfg
		return cfg.cellList[self.cild].cType

	else
		return 1
	end
end

function acYjxdVoApi:getHeroListCfg(heroKey)
	if heroKey then
		return heroListCfg[heroKey]
	else
		return heroListCfg
	end
end

function acYjxdVoApi:getHeroVoForBest(heroKey)
	local bRet = nil
	local cfg = G_clone(self:getHeroListCfg(heroKey))
	local vo = self:getAcVo()
	local acCfg = vo.acCfg
	if cfg then
		bRet = {}
		bRet.hid = heroKey
		bRet.productOrder = acCfg.heroList[heroKey].heroStar
		bRet.level = acCfg.heroList[heroKey].heroLv

		bRet.honorSkill = {}

		bRet.skill = {}

		for k, v in pairs(cfg.skills) do
			bRet.skill[v[1]] = acCfg.heroList[heroKey].heroSkillLv[k]
		end
		bRet.points = 0
		bRet.realiseNum = 0
		bRet.taskProceed = 0
		bRet.sortId = cfg.sortId
	end
	return bRet
end


function acYjxdVoApi:showHeroInfoDialog(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,heroVo)
   -- local sd=smallDialog:new()
    self:initHeroInfoDialog(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,heroVo)
end

function acYjxdVoApi:initHeroInfoDialog(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,heroVo)
	self.isTouch=istouch
	self.isUseAmi=isuseami
	local function tmpFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgSize=size 
	
	self.bgLayer:setContentSize(size)
	--self:show()

	local heroIcon = heroVoApi:getHeroIcon(heroVo.hid,heroVo.productOrder)
	heroIcon:setPosition(ccp(115,size.height-100))
	heroIcon:setScale(0.8)
	self.bgLayer:addChild(heroIcon)

	-- 添加nameLabel
	local heroName = GetTTFLabel(heroVoApi:getHeroName(heroVo.hid),30)
	heroName:setAnchorPoint(ccp(0,0))
	heroName:setColor(heroVoApi:getHeroColor(heroVo.productOrder))
	heroName:setPosition(ccp(270,size.height-100))
	self.bgLayer:addChild(heroName)

	-- 添加等级
	local heroLevel = GetTTFLabel(getlocal("scheduleChapter",{G_LV() .. heroVo.level,tostring(heroCfg.heroLevel[heroVo.productOrder])}),25)
	heroLevel:setAnchorPoint(ccp(0,0))
	heroLevel:setPosition(ccp(270,size.height-150))
	self.bgLayer:addChild(heroLevel)

	-- 添加光亮线
	local lineSp = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
	lineSp:setPosition(size.width / 2, size.height-200)
	lineSp:setScaleX((size.width - 45) / lineSp:getContentSize().width)
	lineSp:setScaleY(15 / lineSp:getContentSize().height)
	self.bgLayer:addChild(lineSp)

	local atb=heroVoApi:getAddBuffTb(heroVo)--这里通过统一方法获取，删掉下面重复逻辑

	local tb={atk={icon="attributeARP.png",lb={getlocal("dmg"),}},
			hlp={icon="attributeArmor.png",lb={getlocal("hlp"),}},
			hit={icon="skill_01.png",lb={getlocal("sample_skill_name_101"),}},
			eva={icon="skill_02.png",lb={getlocal("sample_skill_name_102"),}},
			cri={icon="skill_03.png",lb={getlocal("sample_skill_name_103"),}},
			res={icon="skill_04.png",lb={getlocal("sample_skill_name_104"),}},
			first={icon="positiveHead.png",lb={getlocal("firstValue"),}},
            critDmg={icon="skill_110.png",lb={getlocal("property_critDmg"),}},
            decritDmg={icon="skill_111.png",lb={getlocal("property_decritDmg"),}},
			}
	local adTb = {}
	for k,v in pairs(heroListCfg[heroVo.hid].heroAtt) do
		table.insert(adTb, k )
	end

	local temH = 75--80
	local temY = 170--270
	local tvDecHeight = 390
	local equipAttList

	local equipOpenLv=base.heroEquipOpenLv or 30
	-- if base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv then
	-- 	local newAllAttList={}
	-- 	equipAttList,newAllAttList = heroEquipVoApi:getAttListByHid(heroVo.hid,nil,heroVo.productOrder)
	-- 	for k,v in pairs(newAllAttList) do
	-- 		local ifHas = false
	-- 		for kk,vv in pairs(adTb) do
	-- 			if vv==v.key then
	-- 				ifHas=true
	-- 				break
	-- 			end
	-- 		end
	-- 		if ifHas==false then
	-- 			table.insert( adTb, v.key )
	-- 		end
	-- 	end
	-- 	temH=60--55
	-- 	temY=180--285
	-- 	tvDecHeight = 360
	-- end
	-- local lbTb1={}
	-- for i=1,SizeOfTable(heroListCfg[heroVo.hid].heroAtt) do
	for i=1,#adTb do 
		local attackSp = CCSprite:createWithSpriteFrameName(tb[adTb[i]].icon)
		if adTb[i]=="first" then
			attackSp=GetBgIcon(tb[adTb[i]].icon,nil,nil,55)
		end
		local iconScale= 50/attackSp:getContentSize().width
		attackSp:setAnchorPoint(ccp(0,0.5))
		local width=i%2
		local chanWidth=230
		if width==0 then
			width=2
			chanWidth=chanWidth+30
		end
		attackSp:setPosition(ccp(-G_getLS(185, 200)+chanWidth*width,size.height-temY-math.ceil(i/2)*temH))
		self.bgLayer:addChild(attackSp,2)
		attackSp:setScale(iconScale)

		local strLb1=GetTTFLabel(tb[adTb[i]].lb[1],G_getLS(40, 28))
		if adTb[i]=="first" then
			strLb1=GetTTFLabel(tb[adTb[i]].lb[1],26)
		end
		strLb1:setAnchorPoint(ccp(0,0.5))
		strLb1:setPosition(ccp(attackSp:getContentSize().width+10,attackSp:getContentSize().height/2))
		attackSp:addChild(strLb1)

		-- local strLb2=GetTTFLabel("+"..atb[adTb[i]].."%",40)
		local strLb2
		if atb[adTb[i]] then
			local baseValueStr = G_keepNumber(atb[adTb[i]])
			strLb2=GetTTFLabel("+"..baseValueStr.."%",G_getLS(40, 28))
			strLb2:setAnchorPoint(ccp(0,0.5))
			strLb2:setPosition(ccp(attackSp:getContentSize().width+10+strLb1:getContentSize().width+5,attackSp:getContentSize().height/2))
			attackSp:addChild(strLb2)
			-- lbTb1[i]=strLb2
		end

		-- local equipOpenLv=base.heroEquipOpenLv or 30
		-- if base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv and equipAttList and SizeOfTable(equipAttList) then
		-- 	if equipAttList[adTb[i]] then
		-- 		local strLb3=GetTTFLabel("+"..equipAttList[adTb[i]].value.."%",G_getLS(40, 28))
		-- 		if adTb[i]=="first" then
		-- 			strLb3=GetTTFLabel("+"..equipAttList[adTb[i]].value,26)
		-- 		end
		-- 		strLb3:setAnchorPoint(ccp(0,0.5))
		-- 		if strLb2 then
		-- 			strLb3:setPosition(ccp(strLb2:getPositionX()+strLb2:getContentSize().width+5,attackSp:getContentSize().height/2))
		-- 		else
		-- 			strLb3:setPosition(ccp(attackSp:getContentSize().width+10+strLb1:getContentSize().width+5,attackSp:getContentSize().height/2))
		-- 			strLb1:setColor(G_ColorGreen)
		-- 		end
		-- 		attackSp:addChild(strLb3)
		-- 		strLb3:setColor(G_ColorGreen)

		-- 	end
		-- end
	end

	local honorSkills
	local honorSkillNum = 0
	local cellNum=SizeOfTable(heroListCfg[heroVo.hid].skills)
	if heroVoApi:heroHonorIsOpen()==true and heroVo and heroVo.hid then
		honorSkills=heroVoApi:getUsedRealiseSkill(heroVo.hid)
		if honorSkills then
			honorSkillNum = #honorSkills
			cellNum = cellNum + honorSkillNum
		end
	end
	local cellHeight
	if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" then
		cellHeight=225
	else
		cellHeight=175
	end
	local function tvCallBack(handler,fn,idx,cel)
			if fn=="numberOfCellsInTableView" then
				return cellNum
			elseif fn=="tableCellSizeForIndex" then
				local tmpSize
				if honorSkills and idx==cellNum - honorSkillNum then
					tmpSize=CCSizeMake(400,cellHeight+60)
				else
					tmpSize=CCSizeMake(400,cellHeight)
				end
			return  tmpSize
			elseif fn=="tableCellAtIndex" then
				local cell=CCTableViewCell:new()
				cell:autorelease()
				local rect = CCRect(0, 0, 50, 50);
				local capInSet = CCRect(20, 20, 10, 10);
				local function cellClick(hd,fn,idx)
				end
				
				local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
				backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, cellHeight))
				backSprie:ignoreAnchorPointForPosition(false);
				backSprie:setAnchorPoint(ccp(0,0));
				backSprie:setTag(1000+idx)
				backSprie:setIsSallow(false)
				backSprie:setTouchPriority(-(layerNum-1)*20-2)
				backSprie:setOpacity(0)
				cell:addChild(backSprie,1)

				-- 添加光亮线
				local lineSp = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
				lineSp:setPosition(size.width / 2 - 40, 0)
				lineSp:setScaleX((size.width - 45) / lineSp:getContentSize().width)
				lineSp:setScaleY(15 / lineSp:getContentSize().height)
				backSprie:addChild(lineSp)

				local sid
				local lvStr,value
				local isShowHonorSkill = false
				local normalSkillNum = cellNum - honorSkillNum
				if honorSkills and idx>=cellNum - honorSkillNum then
					if idx == normalSkillNum then
						local subTitleSp=CCSprite:createWithSpriteFrameName("RankBtnTab_Down.png")
						subTitleSp:setAnchorPoint(ccp(0,1))
						subTitleSp:setPosition(ccp(5,cellHeight+50))
						cell:addChild(subTitleSp,2)
						local subTitleLb=GetTTFLabelWrap(getlocal("hero_honor_used_honor_skill"),G_getLS(20, 16),CCSizeMake(subTitleSp:getContentSize().width - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
						subTitleLb:setPosition(getCenterPoint(subTitleSp))
						subTitleSp:addChild(subTitleLb,1)
					end

					sid=honorSkills[idx + 1 - normalSkillNum][1]
					lvStr,value=heroVoApi:getHeroHonorSkillLvAndValue(heroVo.hid,sid,heroVo.productOrder)
					isShowHonorSkill = true
				else
					sid=heroListCfg[heroVo.hid].skills[idx+1][1]
					lvStr,value=heroVoApi:getHeroSkillLvAndValue(heroVo.hid,sid,heroVo.productOrder,nil,nil,nil,heroVo)
				end
				
				local iconStr,addStr= heroVoApi:getSkillIconBySid(sid)
				local icon = CCSprite:createWithSpriteFrameName(iconStr)
				icon:setAnchorPoint(ccp(0,0.5))
				icon:setPosition(ccp(0,backSprie:getContentSize().height/2))
				backSprie:addChild(icon)
				if addStr ~= nil then
				local addIcon = CCSprite:createWithSpriteFrameName(addStr)
				addIcon:setAnchorPoint(ccp(1,0))
				addIcon:setPosition(ccp(icon:getContentSize().width -2,2))
				icon:addChild(addIcon)
				end

				local titleStrHeight = nil
				local lableStrHeight = nil
				if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" then
				titleStrHeight=35
				lableStrHeight=120
				else
				titleStrHeight=20
				lableStrHeight=100
				end
				if isShowHonorSkill == false and heroVo.skill[sid]==nil and equipCfg[heroVo.hid]["e1"].awaken.skill then
					local awakenSkill=equipCfg[heroVo.hid]["e1"].awaken.skill
					if awakenSkill[sid] then
					sid=awakenSkill[sid]
					end
				end

				local skillNameLb=GetTTFLabelWrap(getlocal(heroSkillCfg[sid].name)..lvStr,G_getLS(22,18),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				skillNameLb:setAnchorPoint(ccp(0,0.5))
				skillNameLb:setColor(G_ColorGreen)
				skillNameLb:setPosition(140,icon:getPositionY()+icon:getContentSize().height/2)
				backSprie:addChild(skillNameLb)

				local skillDescStr = nil
				if isShowHonorSkill == true then
					skillDescStr = heroVoApi:getHeroHonorSkillDescStr(sid,heroVo)
				else
					skillDescStr = heroVoApi:getHeroSkillDescStr(sid,heroVo,heroVo)
				end
				local skillDescLb=GetTTFLabelWrap(skillDescStr,G_getLS(20,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				skillDescLb:setAnchorPoint(ccp(0,0.5))
				skillDescLb:setPosition(skillNameLb:getPositionX(),(skillNameLb:getPositionY()-skillNameLb:getContentSize().height/2-10)/2)
				backSprie:addChild(skillDescLb)

				if idx+1 >heroVo.productOrder then

				local function touchLuaSpr( ... )           
				end
				local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
				touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
				local rect=CCSizeMake(backSprie:getContentSize().width,backSprie:getContentSize().height)
				touchDialogBg:setContentSize(rect)
				touchDialogBg:setOpacity(200)
				touchDialogBg:setPosition(getCenterPoint(backSprie))
				backSprie:addChild(touchDialogBg,4)


				local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),function ()end)
				titleBg:setContentSize(CCSizeMake(120,100))
				titleBg:setPosition(ccp(60,backSprie:getContentSize().height/2))
				backSprie:addChild(titleBg)

				local numLabel = GetTTFLabel(tostring(idx+1),30)
				titleBg:addChild(numLabel)
				numLabel:setPosition(titleBg:getContentSize().width/2-15,titleBg:getContentSize().height/2+20)
				numLabel:setColor(G_ColorRed)

				local spriteStar = CCSprite:createWithSpriteFrameName("StarIcon.png")
				titleBg:addChild(spriteStar)
				spriteStar:setPosition(titleBg:getContentSize().width/2+15,titleBg:getContentSize().height/2+20)
				spriteStar:setScale(0.8)

				local lockLabel = GetTTFLabel(getlocal("activity_fbReward_unlock"),30)
				titleBg:addChild(lockLabel)
				lockLabel:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2-20)
				lockLabel:setColor(G_ColorRed)       
				end
				return cell
			elseif fn=="ccTouchBegan" then
				isMoved=false
				return true
			elseif fn=="ccTouchMoved" then
				isMoved=true
			elseif fn=="ccTouchEnded"  then

			end
		end

	local num = #adTb
	if num>4 then
		tvDecHeight=tvDecHeight+math.ceil((num-4)/2)*temH
	end

		local hd= LuaEventHandler:createHandler(tvCallBack)
		local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-tvDecHeight),nil)
		tv:setAnchorPoint(ccp(0,0))
		tv:setPosition(ccp(30,30))
		tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
		tv:setMaxDisToBottomOrTop(100)
		self.bgLayer:addChild(tv,1)


		
	local function touchDialog()
		-- if tv:getIsScrolled()==true then
		-- 	do return end
		-- 	end
		if self.isTouch~=nil then
			PlayEffect(audioCfg.mouseClick)
			self:close()
		end          
	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))

	self.dialogLayer:addChild(touchDialogBg,1);
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer,2);
	self.dialogLayer:setPosition(ccp(0,0))
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	--self:userHandler()
	sceneGame:addChild(self.dialogLayer,layerNum)
end

function acYjxdVoApi:ishaveFinish(tag)
	if tag ~= nil then
		local vo = self:getAcVo()
		for k,v in pairs(vo.acCfg.taskList[tag]) do
			local cfg = v
			local info
			if tag == 1 then 
				info = vo.task[cfg.index]
			elseif  tag == 2 then
				info = vo.task[cfg.index + SizeOfTable(vo.acCfg.taskList[1])]
			elseif  tag == 3 then
				info = vo.task[cfg.index + SizeOfTable(vo.acCfg.taskList[1]) + SizeOfTable(vo.acCfg.taskList[2])]
			end
			local finishnum = cfg.value1
			if cfg.type == "yj7" or cfg.type == "yj8" then
				local taskcindex = 0
				if tag == 1 then
					taskcindex = cfg.index
				elseif tag == 2 then
					taskcindex = cfg.index + SizeOfTable(vo.acCfg.taskList[1])
				elseif tag == 3 then
					taskcindex = cfg.index + SizeOfTable(vo.acCfg.taskList[1]) + SizeOfTable(vo.acCfg.taskList[2])
				end
				finishnum = vo.acCfg.taskListC[taskcindex].value1
			end
			if info[1] >= finishnum and info[2] <= 0 then
				return true
			end
		end
	end
	return false
end


function acYjxdVoApi:close()
	if self.dialogLayer and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
end

function acYjxdVoApi:showDialog(layerNum, refreshCallFunc)
	self:showMainDialog(layerNum, refreshCallFunc)
end

function acYjxdVoApi:showMainDialog(layerNum, refreshCallFunc)
	local vo=self:getAcVo()
	local acTitle="activity_yjxd_title"
	local openDialog=acYjxdDialog:new()
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end


function acYjxdVoApi:getTankAddProperty(id)
    --异星科技属性加成
    --精准,闪避,暴击,装甲,攻击力,生命值,暴击伤害增加,暴击伤害减少,防护,击破,增加技能等级，异星buff增加攻击，异星buff增加血量
    local accurateAlienAdd,avoidAlienAdd,criticalAlienAdd,decriticalAlienAdd,baseAttackAlienAdd,baseLifeAlienAdd,critDmgAlienAdd,decritDmgAlienAdd,armorAlienAdd,penetrateAlienAdd,skillAlienAdd,alienBuffAttackAdd,alienBuffLifeAdd=0,0,0,0,0,0,0,0,0,0,0,0,0
    local baseAttack=tonumber(tankCfg[id].attack)+baseAttackAlienAdd
    local baseLife=tonumber(tankCfg[id].life)+baseLifeAlienAdd

    local attack,life,accurate,avoid,critical,decritical,armor,penetrate,critDmg,decritDmg,baseAttackAdd,baseLifeAdd,skillAdd=0,0,0,0,0,0,0,0,0,0,0,0,0;
    
    local tankType=tonumber(tankCfg[id].type)

    -- for sid,sVo in pairs(skillVoApi:getAllSkills()) do
    --     local flag=false
    --     for k,v in pairs(sVo.cfg.skillBaseType) do
    --         if(v==tankType)then
    --             flag=true
    --             break
    --         end
    --     end
    --     if(flag)then
    --         local attributeType= sVo.cfg.attributeType
    --         local addValue=skillVoApi:getSkillAddPerById(sid)
    --         if(attributeType==100)then
    --             attack=addValue*tonumber(baseAttack)
    --         elseif(attributeType==102)then
    --             accurate=addValue*100
    --         elseif(attributeType==103)then
    --             avoid=addValue*100
    --         elseif(attributeType==104)then
    --             critical=addValue*100
    --         elseif(attributeType==105)then
    --             decritical=addValue*100
    --         elseif(attributeType==106)then
    --             critical=addValue*100
    --         elseif(attributeType==107)then
    --             decritical=addValue*100
    --         elseif(attributeType==108)then
    --             life=addValue*tonumber(baseLife)
    --         elseif(attributeType==109)then
    --         elseif(attributeType==110)then
    --             critDmg=addValue*100
    --         elseif(attributeType==111)then
    --             decritDmg=addValue*100
    --         elseif(attributeType==201)then
    --             armor=addValue
    --         elseif(attributeType==202)then
    --             penetrate=addValue
    --         end
    --     end
    -- end
    return attack,life,accurate,avoid,critical,decritical,armor,penetrate,critDmg,decritDmg,baseAttackAdd,baseLifeAdd,skillAdd;
end

function acYjxdVoApi:sortMyTroopsShip()
	local tb ={}
	local vo = self:getAcVo()
	for k,v in pairs(vo.ships) do
		local cfg = v
		local sortIdx = vo.acCfg.npcTroopList[cfg].quality
		if vo.shipsNum ~= nil and vo.shipsNum[v] <= 0 then
			sortIdx = sortIdx - 1000
		end
		table.insert(tb, {cfg = cfg, sortIdx = sortIdx})
	end
    
    local function sortFun(a,b)
		return a.sortIdx > b.sortIdx
	end
	table.sort(tb, sortFun)
	G_dayin(tb)
	local shiptb = {}
	for k,v in pairs(tb) do
		table.insert(shiptb, v.cfg)
	end
	return shiptb
end

function acYjxdVoApi:sortMyTroopsHero()
	local tb ={}
	local vo = self:getAcVo()
	for k,v in pairs(vo.hero) do
		local cfg = v
		local sortIdx = vo.acCfg.heroList[cfg].quality
		
		table.insert(tb, {cfg = cfg, sortIdx = sortIdx})
	end
    
    local function sortFun(a,b)
		return a.sortIdx > b.sortIdx
	end
	table.sort(tb, sortFun)
	G_dayin(tb)
	local herotb = {}
	for k,v in pairs(tb) do
		table.insert(herotb, v.cfg)
	end
	return herotb
end

function acYjxdVoApi:sortMyTroopsBuff()
	local tb ={}
	local vo = self:getAcVo()
	for k,v in pairs(vo.buff) do
		local cfg = v
		local sortIdx = vo.acCfg.buffList[cfg].quality
		
		table.insert(tb, {cfg = cfg, sortIdx = sortIdx})
	end
    
    local function sortFun(a,b)
		return a.sortIdx > b.sortIdx
	end
	table.sort(tb, sortFun)
	G_dayin(tb)
	local bufftb = {}
	for k,v in pairs(tb) do
		table.insert(bufftb, v.cfg)
	end
	return bufftb
end


function  acYjxdVoApi:cleanAllShipInfo()
	for i = 1 , 6 do
		self:setShipInformationPost(i, "")
	end
	local vo = self:getAcVo()
	local cfg = vo.acCfg

	for k,v in pairs(cfg.shipList) do
		self:setShipInformation(v.ship, 0)
	end
end

function  acYjxdVoApi:cleanAllHeroInfo()
	for i = 1 , 6 do
		self:setHeroInformationPost(i, "")
	end
	local vo = self:getAcVo()
	local cfg = vo.acCfg
	for k,v in pairs(cfg.heroList) do
		self:setHeroInformation(v.hero, 0)
	end
end
--判断是不是所有船都死了 
function acYjxdVoApi:isAllShipDead()
	local isdead = true --默认死光了 
	local vo = self:getAcVo()
	for k , v in pairs(vo.ships) do
		if vo.shipsNum[v] > 0 then
			return false
		end
	end
	return isdead
end

---判断死亡船的数量
function acYjxdVoApi:getDeadShip()
	local isdead = 0 --默认一个没死 
	local vo = self:getAcVo()
	for k , v in pairs(vo.ships) do
		if vo.shipsNum[v] <= 0 then
			isdead = isdead+ 1
		end
	end
	return isdead
end