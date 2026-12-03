-- 战争指挥部 第2页 战争技能
warDirectorDialogTab2={}

function warDirectorDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function warDirectorDialogTab2:dispose()

    eventDispatcher:removeEventListener("warDirector.skill.refresh",self.refreshListener)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end

function warDirectorDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()
    self:initEquipSkillContent()

    local function repairHandler()
    	PlayEffect(audioCfg.mouseClick)
        local costPropNum,costGemsNum,needPropNum = warDirectorVoApi:getRepairNeed()
        if needPropNum>0 then
	        local function confirm2()
	        	local function confirm()
		        	local function callBack(fn,data)
			            local ret,sData=base:checkServerData(data)
			            if ret==true then
			        		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
			        		self:refreshContent()
			        	end
		        	end
		        	socketHelper:warDirectorSkillRepairOneKey(callBack,costPropNum,costGemsNum)
		        end
	        	if costGemsNum>0 then
		            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("warDirect_durableNeedGemsPrompt",{costGemsNum}),nil,self.layerNum+1)
		        else
		        	confirm()
		        end
	        end
	        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm2,getlocal("dialog_title_prompt"),getlocal("warDirect_durableNeedGemsPrompt1",{needPropNum}),nil,self.layerNum+1)
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_saleOneKeyPrompt"),30)
			do return end
		end
    end
    local repairItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",repairHandler,nil,getlocal("warDirect_oneKeyDurable"),G_getLS(27,16))
    repairItem:setAnchorPoint(ccp(0.5,0.5))
    repairItem:setPosition(G_VisibleSizeWidth/2,43)
    repairItem:setScale(0.75)
    local costPropNum,costGemsNum = warDirectorVoApi:getRepairNeed()
    if costPropNum>0 or costGemsNum>0 then
    	repairItem:setEnabled(true)
    else
    	repairItem:setEnabled(false)
    end

    local function showInfoHandler()
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
        	getlocal("warDirect_skillEquipInfo1"),
            getlocal("warDirect_skillEquipInfo2"),
            getlocal("warDirect_skillEquipInfo3"),
            getlocal("warDirect_skillEquipInfo4",{warDirectorCfg.main.addEND}),
        }
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,1))
    infoItem:setPosition(G_VisibleSizeWidth-20,340-10)

    local btnMenu = CCMenu:createWithItem(repairItem)
    btnMenu:addChild(infoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu,5)

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            self:refreshContent()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("warDirector.skill.refresh",refreshListener)
    
	return self.bgLayer
end

function warDirectorDialogTab2:initTableView()

	self.cellWidth = G_VisibleSizeWidth-20
	self.cellHeight = 186
	self.skillList = warDirectorCfg.skill
    self.tvNum = SizeOfTable(self.skillList)
    self.oneRowNum = 4
    self.tvNum = math.ceil(self.tvNum/self.oneRowNum)
	local function tvCallBack(...)
	   	return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(tvCallBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-175-350),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.tv:setPosition(10,350)
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(80)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function warDirectorDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local function clickSkill(p1,p1,tag)
			PlayEffect(audioCfg.mouseClick)
			if self and self.tv and self.tv:getIsScrolled()==true then
                do return end
            end
			local function closeCallBack()
				self:refreshContent()
			end
			local skillKey = "j"..tag
			warDirectorVoApi:showSkillInfoSmallDialog(self.layerNum+1,self,closeCallBack,skillKey)
		end

		for k=1,self.oneRowNum do
			local index = idx*self.oneRowNum + k
			local skillKey = "j"..index
			local skillCfg = self.skillList[skillKey]
			if skillCfg then

				local skillData = warDirectorVoApi:getSkillData(skillKey)

				local skillBgBig = LuaCCSprite:createWithSpriteFrameName("warDirect_skillBorderBg.png",clickSkill)
				skillBgBig:setAnchorPoint(ccp(0,0.5))
				local posX = (k-1)*(self.cellWidth/self.oneRowNum)
				local posY = self.cellHeight/2
				skillBgBig:setPosition(posX,posY)
				skillBgBig:setTouchPriority(-(self.layerNum-1)*20-3)
				skillBgBig:setTag(index)
				cell:addChild(skillBgBig)

				local bgWidth = skillBgBig:getContentSize().width
				local bgHeight = skillBgBig:getContentSize().height

				local skillNameLb = GetTTFLabelWrap(warDirectorVoApi:getSkillName(skillKey),G_getLS(G_t4,16),CCSizeMake(bgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				skillNameLb:setAnchorPoint(ccp(0.5,0.5))
				skillNameLb:setPosition(bgWidth/2,bgHeight-22)
				skillBgBig:addChild(skillNameLb)

				local skillIconSp = nil
				if skillData==nil then
					skillIconSp = GraySprite:createWithSpriteFrameName(warDirectorVoApi:getSkillPicName(skillKey))
				else
					skillIconSp = CCSprite:createWithSpriteFrameName(warDirectorVoApi:getSkillPicName(skillKey))
				end
				skillIconSp:setAnchorPoint(ccp(0.5,1))
				skillIconSp:setPosition(bgWidth/2,bgHeight-50)
				skillBgBig:addChild(skillIconSp)

				local lvLb = GetTTFLabelWrap(G_LV()..warDirectorVoApi:getSkillLevel(skillKey),G_getLS(20,16),CCSizeMake(bgWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
				lvLb:setAnchorPoint(ccp(0,0))
				lvLb:setPosition(2,4)
				skillBgBig:addChild(lvLb)

				local pic = "warDirect_indexBg1.png"
				local equipIdx = warDirectorVoApi:getSkillEquipIdx(skillKey)
				if equipIdx~=nil then
					pic = "warDirect_indexBg2.png"
				end
				local equipBg = CCSprite:createWithSpriteFrameName(pic)
				equipBg:setAnchorPoint(ccp(1,0))
				equipBg:setPosition(bgWidth-2,lvLb:getPositionY())
				skillBgBig:addChild(equipBg)

				if equipIdx and equipIdx>0 then
					local indexSp = CCSprite:createWithSpriteFrameName("warDirect_index"..equipIdx..".png")
					indexSp:setAnchorPoint(ccp(0.5,0.5))
					indexSp:setPosition(getCenterPoint(equipBg))
					indexSp:setScale((equipBg:getContentSize().height-22)/indexSp:getContentSize().height)
					equipBg:addChild(indexSp)
				end
			end
		end
		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function warDirectorDialogTab2:initEquipSkillContent()

	if self.skillContentBg~=nil then
        self.skillContentBg:removeFromParentAndCleanup(true)
        self.skillContentBg = nil
    end

    self.skillContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("warDirect_skillContentBg.png",CCRect(163,49,2,2),function()end)
    self.skillContentBg:setContentSize(CCSizeMake(self.cellWidth,270))
    self.skillContentBg:setAnchorPoint(ccp(0,0))
    self.skillContentBg:setPosition(10,70)
    self.skillContentBg:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.skillContentBg,1)

    local bgWidth = self.skillContentBg:getContentSize().width
	local bgHeight = self.skillContentBg:getContentSize().height

    local titleLb = GetTTFLabelWrap(getlocal("warDirect_skillEquip"),G_getLS(22,16),CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(bgWidth/2,bgHeight-15)
	self.skillContentBg:addChild(titleLb)

	-- 技能强度
	local skillPowerLb = GetTTFLabelWrap(getlocal("warDirect_skillPower",{warDirectorVoApi:getEquipSkillPower()}),G_getLS(22,16),CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	skillPowerLb:setAnchorPoint(ccp(0.5,1))
	skillPowerLb:setPosition(bgWidth/2,bgHeight-45)
	skillPowerLb:setColor(G_ColorYellowTask)
	self.skillContentBg:addChild(skillPowerLb)

	local function clickBgHandler(p1,p2,tag)
		if warDirectorVoApi:checkSkillEquipPosUnlock(tag)==true and warDirectorVoApi:getSkillKeyByEquipIdx(tag)=="" then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_skillEquipPrompt"),30)
		end
	end

	local posY = skillPowerLb:getPositionY() - skillPowerLb:getContentSize().height - 15
	local posXTb = G_getIconSequencePosx(2,bgWidth/4,bgWidth/2,4)
	for k=1,warDirectorCfg.main.skillNum do

		local skillId = nil

		local skillBgSp = LuaCCSprite:createWithSpriteFrameName("warDirect_skillBg.png",clickBgHandler)
		skillBgSp:setAnchorPoint(ccp(0.5,0.5))
		skillBgSp:setPosition(posXTb[k],posY-65)
		skillBgSp:setTag(k)
		skillBgSp:setTouchPriority(-(self.layerNum-1)*20-6)
		self.skillContentBg:addChild(skillBgSp)

		local unlock,unlockNeedLv = warDirectorVoApi:checkSkillEquipPosUnlock(k)
		if unlock==true then
			local indexSp = CCSprite:createWithSpriteFrameName("warDirect_index"..k..".png")
			indexSp:setAnchorPoint(ccp(0.5,0.5))
			indexSp:setPosition(getCenterPoint(skillBgSp))
			indexSp:setOpacity(150)
			skillBgSp:addChild(indexSp)
		else
			local function clickLock()
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_skillEquipUnlockPrompt",{unlockNeedLv}),30)
				do return end
			end
			local lockSp = LuaCCSprite:createWithSpriteFrameName("tender_lock_icon.png",clickLock)
			lockSp:setAnchorPoint(ccp(0.5,0.5))
			lockSp:setPosition(getCenterPoint(skillBgSp))
			lockSp:setTouchPriority(-(self.layerNum-1)*20-7)
			skillBgSp:addChild(lockSp)
		end

		local equipSkillKey = warDirectorVoApi:getSkillKeyByEquipIdx(k)
		if equipSkillKey and equipSkillKey~="" then
			local function clickEquipSkill()
				PlayEffect(audioCfg.mouseClick)
				local function closeCallBack()
					self:refreshContent()
				end
				warDirectorVoApi:showSkillInfoSmallDialog(self.layerNum+1,self,closeCallBack,equipSkillKey)
			end
			local skillIconSp = LuaCCSprite:createWithSpriteFrameName(warDirectorVoApi:getSkillPicName(equipSkillKey),clickEquipSkill)
			skillIconSp:setAnchorPoint(ccp(0.5,0.5))
			skillIconSp:setPosition(getCenterPoint(skillBgSp))
			skillIconSp:setTouchPriority(-(self.layerNum-1)*20-7)
			skillBgSp:addChild(skillIconSp)

			local skillNameLb = GetTTFLabelWrap(warDirectorVoApi:getSkillName(equipSkillKey),G_getLS(G_t4,16),CCSizeMake(bgWidth/4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
			skillNameLb:setAnchorPoint(ccp(0.5,0))
			skillNameLb:setPosition(skillBgSp:getPositionX(),skillBgSp:getPositionY()+skillBgSp:getContentSize().height/2)
			self.skillContentBg:addChild(skillNameLb)

			local skillLvLb = GetTTFLabelWrap(G_LV()..warDirectorVoApi:getSkillLevel(equipSkillKey),G_getLS(22,16),CCSizeMake(bgWidth/4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			skillLvLb:setAnchorPoint(ccp(0.5,1))
			skillLvLb:setPosition(skillBgSp:getPositionX(),skillBgSp:getPositionY()-skillBgSp:getContentSize().height/2)
			self.skillContentBg:addChild(skillLvLb)

			local durableBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
		    durableBg:setContentSize(CCSizeMake(135,35))
		    durableBg:setAnchorPoint(ccp(0.5,1))
		    durableBg:setPosition(skillBgSp:getPositionX(),skillLvLb:getPositionY()-skillLvLb:getContentSize().height)
		    durableBg:setOpacity(150)
		    self.skillContentBg:addChild(durableBg,1)

		    local durablePercent,durable = warDirectorVoApi:getSkillDurable(equipSkillKey)
		    local durableLb = GetTTFLabelWrap(getlocal("warDirect_skillDurable",{durablePercent.."%%"}),G_getLS(18,16),CCSizeMake(durableBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			durableLb:setAnchorPoint(ccp(0.5,0.5))
			durableLb:setPosition(getCenterPoint(durableBg))
			durableBg:addChild(durableLb)

			if warDirectorVoApi:checkSkillNeedRepair(equipSkillKey)==true then
				local repairFlagSp = CCSprite:createWithSpriteFrameName("warDirect_repairFlag.png")
				repairFlagSp:setAnchorPoint(ccp(1,1))
				repairFlagSp:setPosition(skillIconSp:getContentSize().width+5,skillIconSp:getContentSize().height-11)
				skillIconSp:addChild(repairFlagSp)
				durableLb:setColor(G_ColorRed)
			end
		end
	end

end

function warDirectorDialogTab2:refreshContent()
	if self.tv then
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        self:initEquipSkillContent()
	end
end




