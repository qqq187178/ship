--弹出装备信息小面板
superEquipInfoDialog=smallDialog:new()

function superEquipInfoDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    
    nc.oneHeight = 40--装备属性每行所占高度
	nc.dialogWidth=550
	nc.eId = nil--装备ID
	nc.item = nil--格式是superEquipVo/superEquipMasterVo
	nc.itemCfg = nil
	nc.operatType = nil
	nc.fontSize = G_textSize
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
    	nc.fontSize = G_textSize
    end

	nc.skillDescLbTb = nil -- 技能描述信息{描述，生效信息说明}或{无技能说明}
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage2.plist")
	return nc

end

function superEquipInfoDialog:init(layerNum,eId,doType,operatCallBack,parent,equipItem)
	self.layerNum=layerNum
	self.operatType = doType--操作类型1图鉴中显示 2装备基础操作  3装备上阵  4 邮件中查看 5装配大师装配 6 装配大师卸下 

	self.eId = eId

	if superEquipVoApi:checkIfIsMasterById(eId) == true then
		if equipItem then
			self.item = equipItem
		else
			self.item = superEquipVoApi:getSEMasterData(eId)
		end
		self.itemCfg = superEquipVoApi:getEquipCfgById(self.item.type)
	else
		self.itemCfg = superEquipVoApi:getEquipCfgById(eId)
		if equipItem then
			self.item = equipItem
			if doType==4 then
				self.eId = equipItem.key or equipItem.id
			else
				self.eId = equipItem.id or self.eId
			end
			self.itemCfg = superEquipVoApi:getEquipCfgById(self.eId,self.item)
		elseif doType == 1 then
	        self.item = superEquipVoApi:getEquipVoMaxLvByIdAndColor(eId,self.itemCfg.color)
		else
			self.item = superEquipVoApi:getEquipVoByIdAndColor(eId,self.itemCfg.color)
		end
	end
	if self.itemCfg then
		self.itemCfg.rid = self.eId
	end

	local function nilFunc()
	end

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
	self.dialogLayer=CCLayer:create()
	
	--遮罩层
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(touchDialogBg);
    
    self.skillDescLbTb = {}
    
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),nilFunc)
    tvBg:setContentSize(CCSizeMake(self.dialogWidth-4,390))
    tvBg:setAnchorPoint(ccp(0,0))
    dialogBg:addChild(tvBg)

	local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth - 80,390),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    dialogBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local menuTb = {}
    if self.operatType == 1 then--在图鉴中显示装备信息
    	local typeStr--需要判断装备的获取类型
    	if self.itemCfg.howToGet == 1 then
    		typeStr=getlocal("superEquip_infoType1")
    	elseif self.itemCfg.howToGet == 2 then
    		typeStr=getlocal("superEquip_infoType2",{getlocal("superEquip_tab_title_"..(self.itemCfg.color-1))})
    	elseif self.itemCfg.howToGet == 3 then
    		typeStr=getlocal("superEquip_infoType3",{getlocal("superEquip_tab_title_"..(self.itemCfg.color-1))})
    	elseif self.itemCfg.howToGet == 4 then
    		typeStr=getlocal("superEquip_infoType4")
    	end
        local typeLb = GetTTFLabelWrap(typeStr,G_t15,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
		typeLb:setAnchorPoint(ccp(0.5,0.5))
		dialogBg:addChild(typeLb)
		-- typeLb:setColor(G_ColorGreen)
		table.insert(menuTb,typeLb)
    elseif self.operatType == 2 then
    	-- 全部出征则不可分解与升级
    	if self.item.num>self.item:getEquipBattleNum() and self.itemCfg.master == nil then
			if superEquipVoApi:checkIfCanUpgrade(self.itemCfg) == true then
				local function onClickUpgradeBtn()
					if G_checkClickEnable()==false then
						do return end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					PlayEffect(audioCfg.mouseClick)
					if superEquipVoApi:checkIfMasterIsOpen() == true  and self.item:getFreeNum() == 0 then
				        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_upgrade_no_enough2"),30)
						do return end
					end
					if superEquipVoApi:checkIfCanUpgrade(self.itemCfg) == true then
						if self.itemCfg.color>5 then
							superEquipVoApi:showUpgradeDialogNew(self.layerNum+1,self,self.eId)
						else
							superEquipVoApi:showUpgradeDialog(self.layerNum+1,self,self.eId)
						end
					end
				end
				local upgradeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickUpgradeBtn,2,getlocal("superEquip_infoBtn1"),self.fontSize)
				local upgradeBtn=CCMenu:createWithItem(upgradeItem)
				upgradeBtn:setTouchPriority(-(layerNum-1)*20-2)
				dialogBg:addChild(upgradeBtn)
				table.insert(menuTb,upgradeBtn)
			end

			local function onClickComposBtn()
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				-- 高阶装备分级需提示
				if self.itemCfg.color>3 then
					local function onConfirm()
						self:sellOneEquip()
					end
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("superEquip_decompose_high_prompt",{1,getlocal("superEquip_tab_title_"..self.itemCfg.color)}),nil,self.layerNum+1)
				else
					self:sellOneEquip()
				end
			end
			local composItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickComposBtn,2,getlocal("superEquip_btn_decompose"),self.fontSize)
			local composBtn=CCMenu:createWithItem(composItem)
			-- composBtn:setPosition(ccp(size.width/2,60))
			composBtn:setTouchPriority(-(layerNum-1)*20-2)
			dialogBg:addChild(composBtn)
	        table.insert(menuTb,composBtn)

	        if redEquipVoApi:isOpen()==true then
		        if self.itemCfg.color==5 and self.itemCfg.redID~=nil then -- 只有橙色装备才可突破
			        local function onClickBreakBtn() 
						if G_checkClickEnable()==false then
							do return end
						else
							base.setWaitTime=G_getCurDeviceMillTime()
						end
						PlayEffect(audioCfg.mouseClick)
						if superEquipVoApi:checkIfMasterIsOpen() == true  and self.item:getFreeNum() == 0 then
					        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_upgrade_no_enough2"),30)
							do return end
						end
						redEquipVoApi:showBreakDialog(self.layerNum+1,self,self.eId)
						self:close()
					end
					local breakItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickBreakBtn,2,getlocal("breakthrough"),self.fontSize)
					local breakBtn=CCMenu:createWithItem(breakItem)
					breakBtn:setTouchPriority(-(layerNum-1)*20-2)
					dialogBg:addChild(breakBtn)
			        table.insert(menuTb,breakBtn)
			    elseif self.itemCfg.color==6 and self.itemCfg.etype==1 then -- 只有红色装备可以升星
			    	local function onClickRiseStarBtn() 
						if G_checkClickEnable()==false then
							do return end
						else
							base.setWaitTime=G_getCurDeviceMillTime()
						end
						PlayEffect(audioCfg.mouseClick)
						if superEquipVoApi:checkIfMasterIsOpen() == true  and self.item:getFreeNum() == 0 then
					        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_upgrade_no_enough2"),30)
							do return end
						end
						if redEquipVoApi:checkRiseStarMax(self.eId)==true then
				    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("redEquip_riseStarMax"),30)
							do return end
				    	end
						redEquipVoApi:showRiseStarDialog(self.layerNum+1,self.eId)
						self:close()
					end
					local riseStarItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickRiseStarBtn,2,getlocal("redEquip_riseStar"),self.fontSize)
					local riseStarBtn=CCMenu:createWithItem(riseStarItem)
					riseStarBtn:setTouchPriority(-(layerNum-1)*20-2)
					dialogBg:addChild(riseStarBtn)
			        table.insert(menuTb,riseStarBtn)
			    end
			end
		end

    	if self.itemCfg.color>3 then
			local function onClickShareBtn()
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				--装备分享
				local hasAlliance=allianceVoApi:isHasAlliance()
				if hasAlliance==false then
					local sender=playerVoApi:getUid()
					local senderName=playerVoApi:getPlayerName()
					-- local level=playerVoApi:getPlayerLevel()
				    -- local rank=playerVoApi:getRank()
					base.lastSendTime=base.serverTime
                    local message=getlocal("superEquip_shareMsg",{superEquipVoApi:getEquipName(self.eId)})
                    -- local params={subType=1,contentType=2,message=message,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),pic2=playerVoApi:getPicOther(),ts=base.serverTime,vip=playerVoApi:getVipLevel(),eId = self.eId}
                    local params = playerVoApi:getPlayerDataForChatMsg(1,2,message)
                    params["eId"]=self.eId
                    params.equipVo = redEquipVoApi:getEquipDataById(self.eId)
                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_share_sucess"),28)
				else
                    local function sendReportHandle(tag,object)
                        base.lastSendTime=base.serverTime
                        local channelType=tag or 1
                        local sender=playerVoApi:getUid()
						local senderName=playerVoApi:getPlayerName()

                        local message=getlocal("superEquip_shareMsg",{superEquipVoApi:getEquipName(self.eId)})
                        local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
                        params["eId"] = self.eId
                        params.equipVo = redEquipVoApi:getEquipDataById(self.eId)
                        local aid=playerVoApi:getPlayerAid()
                        if channelType==1 then
                        	chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                        elseif aid then
                            chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                        end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_share_sucess"),28)
                    end
                    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                    allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
				end
			end
			local shareItem=GetButtonItem("rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png",onClickShareBtn)
			shareItem:setAnchorPoint(ccp(0.5,1))
			if SizeOfTable(menuTb) == 0 then
				shareItem:setPosition(self.dialogWidth-90,700-200)
		    else
		    	shareItem:setPosition(self.dialogWidth-90,800-200)
		    end
			local shareBtn=CCMenu:createWithItem(shareItem)
			shareBtn:setTouchPriority(-(layerNum-1)*20-2)
			shareBtn:setPosition(0,0)
			dialogBg:addChild(shareBtn)
		end
	elseif self.operatType == 3 or self.operatType == 5 or self.operatType == 6 then
		local function onClickBattleBtn()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			-- 执行回调，显示选择的超级状态
			if operatCallBack then
				operatCallBack(self.eId)
				self:close()
				if parent then
					parent:close()
				end
			end
		end
		local btnStr = getlocal("superEquip_infoBtn4")
		if self.operatType == 5 then
			btnStr = getlocal("accessory_ware")
		elseif self.operatType == 6 then
			btnStr = getlocal("accessory_unware")
		end
		local battleItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickBattleBtn,2,btnStr,self.fontSize)
		local battleBtn=CCMenu:createWithItem(battleItem)
		-- battleBtn:setPosition(ccp(size.width/2,60))
		battleBtn:setTouchPriority(-(layerNum-1)*20-2)
		dialogBg:addChild(battleBtn)
		table.insert(menuTb,battleBtn)
	end
    
    local px
	local btnWidth = 175
	local menuNum = SizeOfTable(menuTb)
	for k,v in pairs(menuTb) do
		px = self.dialogWidth/2-btnWidth/2*(menuNum-1)+btnWidth*(k-1)
		v:setPosition(ccp(px,60))
	end

	if SizeOfTable(menuTb) == 0 then
		self.dialogHeight=700
    	self.tv:setPosition(ccp(40,20))
    	tvBg:setPosition(ccp(2,20))
    else
    	self.dialogHeight=800
    	self.tv:setPosition(ccp(40,120))
    	tvBg:setPosition(ccp(2,120))

	    local lineSp3=CCSprite:createWithSpriteFrameName("newUI_blue_line.png")--LineCross
		lineSp3:setScaleX((self.dialogWidth - 120)/lineSp3:getContentSize().width)
		lineSp3:setScaleY(2/lineSp3:getContentSize().height)
		lineSp3:setPosition(ccp(self.dialogWidth/2,120 - lineSp3:getContentSize().height/2))
		dialogBg:addChild(lineSp3)
	end
    
	local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local titleStr
    if self.itemCfg.master and self.itemCfg.master == 1 then
    	titleStr = getlocal("superEquip_master_infoTitle")
    else
    	titleStr = getlocal("superEquip_infoTitle")
    end
	local titleLb=GetTTFLabel(titleStr,26)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
	dialogBg:addChild(titleLb)
	titleLb:setColor(ccc3(183,247,255))
	
	local jiange = 20
	local icon
	if self.itemCfg.master and self.itemCfg.master == 1 then
		if self.item then
	        icon=self.item:getIconWithBg()
	    else
	    	local strong = superEquipVoApi:getSEMasterBaseStrong(self.itemCfg.id)
	    	icon = superEquipVoApi:getMasterIconWithBg(self.itemCfg.id,strong,0,{0,0,0})
	    end
	else
		icon=superEquipVoApi:getEquipIcon(self.eId,nil,nil,nil,self.itemCfg.qiangdu or 0,nil,nil,nil,redEquipVoApi:getEquipDataById(self.eId) or self.item)
		local equipIcon = tolua.cast(icon:getChildByTag(10901),"CCSprite")
		if equipIcon then
		     equipIcon:setPosition(ccp(icon:getContentSize().width/2,icon:getContentSize().height/2+20))
		end
	end
	icon:setAnchorPoint(ccp(0.5,1))
	icon:setPosition(self.dialogWidth/2,self.dialogHeight - 50)
	dialogBg:addChild(icon)
    
    self.bgLayer=dialogBg
	self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
	self.bgLayer:setIsSallow(false)
	self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer,2);
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
	self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
	return self.dialogLayer
end

function superEquipInfoDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
   	   	    return 3
   elseif fn=="tableCellSizeForIndex" then
   	    if idx == 0 then
   	    	if self.operatType ~= 4 and self.operatType ~= 1 then
   	    		if self.itemCfg and self.itemCfg.etype==1 and superEquipVoApi:checkIfMasterIsOpen() == true then
			       return  CCSizeMake(self.dialogWidth - 80,self.oneHeight * 2)
			    else
                   return  CCSizeMake(self.dialogWidth - 80,self.oneHeight)
			    end
		    else
		    	return  CCSizeMake(self.dialogWidth - 80,20)
		    end
	    elseif idx == 1 then
	    	if self.itemCfg.master and self.itemCfg.master == 1 and self.item then--不是玩家拥有的就显示配置
	    		local attCfg = superEquipVoApi:getSEMasterAttributeType()
	    		return  CCSizeMake(self.dialogWidth - 80,self.oneHeight * math.ceil(SizeOfTable(attCfg)/2) + 40)
	    	elseif self.itemCfg.attUp then
		    	return  CCSizeMake(self.dialogWidth - 80,self.oneHeight * math.ceil(SizeOfTable(self.itemCfg.attUp)/2) + 40)
		    else
                local tipLb1 = GetTTFLabelWrap(getlocal("superEquip_noAttTip1"),self.fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                local tipLb2 = GetTTFLabelWrap(getlocal("superEquip_noAttTip2"),self.fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                return  CCSizeMake(self.dialogWidth - 80,tipLb1:getContentSize().height + tipLb2:getContentSize().height + 60)-- 40 标题高度  20是文字下端预留空间10+两行文字之间预留空间
		    end
	    elseif idx == 2 then
	    	if self.itemCfg.master and self.itemCfg.master == 1 then
	    	    local skillTb
	    	    if self.item then
		    	    skillTb= self.item:getSkillTb()
		    	else
		    		skillTb = {self.itemCfg.skill}
		    	end

		    	if skillTb == nil then
	                local skillnoLb = GetTTFLabelWrap(getlocal("superEquip_noSkill"),self.fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	                table.insert(self.skillDescLbTb,skillnoLb)
	                return  CCSizeMake(self.dialogWidth - 80,40+skillnoLb:getContentSize().height + 10)
	    	    elseif SizeOfTable(skillTb) == 0 then
	                local skillnoLb = GetTTFLabelWrap(getlocal("superEquip_noSkill"),self.fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	                table.insert(self.skillDescLbTb,skillnoLb)
	                return  CCSizeMake(self.dialogWidth - 80,40+skillnoLb:getContentSize().height + 10)
				else
					local skillHeight = 0
					for i=1,SizeOfTable(skillTb) do
						local skillId = skillTb[i][1] --  显示装备的技能信息
				        local skillLv = skillTb[i][2]
						local skillDescLb = GetTTFLabelWrap(superEquipVoApi:getEquipSkillDesById(skillId,skillLv),G_t6,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						local skillNameLb = GetTTFLabel(superEquipVoApi:getEquipSkillNameById(skillId,skillLv),self.fontSize)
						table.insert(self.skillDescLbTb,{skillDescLb,skillNameLb})
						skillHeight = skillHeight + skillDescLb:getContentSize().height + 40
					end
					return  CCSizeMake(self.dialogWidth - 80,80 + skillHeight+ 10)--10文字下方预留  80 = 40技能名字 + 40技能标题
				end
	        else
				if self.itemCfg.skill == nil then
	                local skillnoLb = GetTTFLabelWrap(getlocal("superEquip_noSkill"),self.fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	                table.insert(self.skillDescLbTb,skillnoLb)
	                return  CCSizeMake(self.dialogWidth - 80,40+skillnoLb:getContentSize().height + 10)
				else
			        local skillId = self.itemCfg.skill[1] --  显示装备的技能信息
			        local skillLv = self.itemCfg.skill[2]
					local skillDescLb = GetTTFLabelWrap(superEquipVoApi:getEquipSkillDesById(skillId,skillLv),G_t6,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
					table.insert(self.skillDescLbTb,skillDescLb)
					if self.itemCfg.etype == 2 and self.item then
						local skillCfg = superEquipVoApi:getEquipSkillCfgById(skillId)
						local skillValue = superEquipVoApi:getEquipSkillValueByLv(skillId,skillLv)
						local maxValue = superEquipVoApi:getSkillValue(skillCfg.stype,true)
						local skillTip
						if maxValue > skillValue[1] then
		                    skillTip = getlocal("superEquip_skillTip1")
						elseif self.item.num > 1 then
							skillTip = getlocal("superEquip_skillTip3")
		                elseif self.item.num == 1 then
							skillTip = getlocal("superEquip_skillTip2")
						end
						local skillTipLb = GetTTFLabelWrap(skillTip,self.fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						table.insert(self.skillDescLbTb,skillTipLb)
						return  CCSizeMake(self.dialogWidth - 80,80 + skillDescLb:getContentSize().height+ 10+skillTipLb:getContentSize().height)--10文字下方预留  80 = 40技能名字 + 40技能标题
				    else
				    	return  CCSizeMake(self.dialogWidth - 80,80 + skillDescLb:getContentSize().height+ 10)--10文字下方预留  80 = 40技能名字 + 40技能标题
				    end
				end
			end
	    end
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.dialogWidth - 80
	    local firstLbX = G_getLS(50,40) 
	    local secndLbX = cellWidth - G_getLS(180,220) 
        if idx == 0 then
        	if self.operatType ~= 4 and self.operatType~=1 then
	        	local ownStr = ""
	        	if self.operatType==3 then
	        		ownStr = getlocal("superEquip_can_use_equip",{self.item ~= nil and self.item.num or 0})
	        	else
	        		ownStr = getlocal("superEquip_infoOwn",{self.item ~= nil and self.item.num or 0})
	        	end
			    local ownLb = GetTTFLabel(ownStr,self.fontSize)
			    ownLb:setAnchorPoint(ccp(0,0.5))
			    cell:addChild(ownLb)
			    
			    if self.itemCfg and self.itemCfg.etype==1 and superEquipVoApi:checkIfMasterIsOpen() == true then
			    	ownLb:setPosition(ccp(firstLbX, self.oneHeight * 1.5))

				    local expeditionLb = GetTTFLabel(getlocal("superEquip_infoExpedition",{self.item ~= nil and self.item:getEquipBattleNum() or 0}),self.fontSize)
				    expeditionLb:setAnchorPoint(ccp(0,0.5))
				    expeditionLb:setPosition(ccp(secndLbX,self.oneHeight * 1.5))
				    cell:addChild(expeditionLb)

				    local equipLb = GetTTFLabel(getlocal("superEquip_infoEquip",{self.item ~= nil and self.item:getMasterEquipNum() or 0}),self.fontSize)
				    equipLb:setAnchorPoint(ccp(0,0.5))
				    equipLb:setPosition(ccp(firstLbX,self.oneHeight * 0.5))
				    cell:addChild(equipLb)
				else
					ownLb:setPosition(ccp(firstLbX, self.oneHeight * 0.5))
				end

				local lineSp=CCSprite:createWithSpriteFrameName("newUI_blue_line.png")
				lineSp:setScaleX((cellWidth-40)/lineSp:getContentSize().width)
				lineSp:setScaleY(2/lineSp:getContentSize().height)
				lineSp:setPosition(ccp(cellWidth/2,0))
				cell:addChild(lineSp)
			end
		elseif idx == 1 then
			--攻击    
		    local attY
		    local attupTitleStr
		    if self.itemCfg.master and self.itemCfg.master == 1 then
		    	attupTitleStr = getlocal("superEquip_master_infoAttup")
		    else
		    	attupTitleStr = getlocal("superEquip_infoAttup")
		    end
            local attupTitleLb = GetTTFLabel(attupTitleStr,G_t4)
		    attupTitleLb:setAnchorPoint(ccp(0.5,0.5))
		    cell:addChild(attupTitleLb)
		    -- attupTitleLb:setColor(G_ColorYellowPro)
		    local attUp
            if self.itemCfg.master and self.itemCfg.master == 1 and self.item then
	    		attUp = self.item:getAttValueTb()
            else
            	attUp = self.itemCfg.attUp
	    	end
		    if attUp then
		    	local hangshu = math.ceil(SizeOfTable(attUp)/2)
		    	attY = self.oneHeight * hangshu + 20 --self.oneHeight * 3 + 20
		    	attupTitleLb:setPosition(ccp(cellWidth/2, attY))
		    	attY = self.oneHeight * (hangshu - 1) + self.oneHeight/2
                local showAttUp = superEquipVoApi:getEquipAttUpForShow(attUp or {})
	            local index = 1
	            for k,v in pairs(showAttUp) do
	            	local attNameLb=GetTTFLabel(getlocal("superEquip_attUp_"..v[1]),G_getLS(22,18))--getlocal(k)
				    attNameLb:setAnchorPoint(ccp(0,0.5))
				    attNameLb:setPosition(ccp(index == 1 and firstLbX or secndLbX,attY))
				    cell:addChild(attNameLb)

				    local attLbAdd=GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(22,18))
				    attLbAdd:setAnchorPoint(ccp(0,0.5))
				    attLbAdd:setPosition(ccp(attNameLb:getPositionX()+attNameLb:getContentSize().width + 5,attY))
				    attLbAdd:setColor(G_ColorEquipGreen)
				    cell:addChild(attLbAdd)
				    if index == 2 then
					    attY = attY - self.oneHeight
					end
				    index = (index == 1) and 2 or 1
	            end
	        else
	        	
                local tipLb1 = GetTTFLabelWrap(getlocal("superEquip_noAttTip1"),self.fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			    tipLb1:setAnchorPoint(ccp(0,1))
			    -- tipLb1:setColor(G_ColorGreen)

			    cell:addChild(tipLb1)
                
                
			    local tipLb2 = GetTTFLabelWrap(getlocal("superEquip_noAttTip2"),self.fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			    tipLb2:setAnchorPoint(ccp(0,1))
			    cell:addChild(tipLb2)

                attY = tipLb1:getContentSize().height + tipLb2:getContentSize().height + 40
	        	attupTitleLb:setPosition(ccp(cellWidth/2, attY))
                
                attY = attY - 20

			    tipLb1:setPosition(ccp(firstLbX,attY))
			    attY = attY - tipLb1:getContentSize().height - 10
                tipLb2:setPosition(ccp(firstLbX,attY))  
	        end

			local lineSp2=CCSprite:createWithSpriteFrameName("newUI_blue_line.png")
			lineSp2:setScaleX((cellWidth-40)/lineSp2:getContentSize().width)
			lineSp2:setScaleY(2/lineSp2:getContentSize().height)
			lineSp2:setPosition(ccp(cellWidth/2,0))
			cell:addChild(lineSp2)
		else
			local addH = 10
            if self.itemCfg.master and self.itemCfg.master == 1 then
	    	    local skillTb
	    	    if self.item then
		    	    skillTb = self.item:getSkillTb()
		    	else
		    		skillTb = {self.itemCfg.skill}
		    	end

	    	    if skillTb == nil then
	                local skillnoLb = self.skillDescLbTb[1]
				    skillnoLb:setAnchorPoint(ccp(0,0))
				    skillnoLb:setPosition(ccp(firstLbX, addH))
				    cell:addChild(skillnoLb)
				    addH = addH + skillnoLb:getContentSize().height + 20
	    	    elseif SizeOfTable(skillTb) == 0 then
	    	    	local skillnoLb = self.skillDescLbTb[1]
				    skillnoLb:setAnchorPoint(ccp(0,0))
				    skillnoLb:setPosition(ccp(firstLbX, addH))
				    cell:addChild(skillnoLb)
				    addH = addH + skillnoLb:getContentSize().height + 20
				else
					for i=1,SizeOfTable(skillTb) do
	                    local skillDescLb = self.skillDescLbTb[i][1]
					    skillDescLb:setAnchorPoint(ccp(0,0))
					    skillDescLb:setPosition(ccp(firstLbX,addH))
					    cell:addChild(skillDescLb)

					    addH = addH + skillDescLb:getContentSize().height + 20

					    local skillNameLb = self.skillDescLbTb[i][2]
						skillNameLb:setAnchorPoint(ccp(0,0.5))
						skillNameLb:setPosition(ccp(firstLbX,addH))
						cell:addChild(skillNameLb)
						-- skillNameLb:setColor(G_ColorGreen)

						addH = addH + 40
					end
				end
	    	else
				if self.itemCfg.skill == nil then
	                local skillnoLb = self.skillDescLbTb[1]
				    skillnoLb:setAnchorPoint(ccp(0,0))
				    skillnoLb:setPosition(ccp(firstLbX, addH))
				    cell:addChild(skillnoLb)
				    addH = addH + skillnoLb:getContentSize().height + 20
				else
			        local skillId = self.itemCfg.skill[1] --  显示装备的技能信息
			        local skillLv = self.itemCfg.skill[2]
					if self.itemCfg.etype == 2 and self.item then
		                local skillUseLb = self.skillDescLbTb[2]
					    skillUseLb:setAnchorPoint(ccp(0,0))
					    skillUseLb:setPosition(ccp(firstLbX,addH))
					    skillUseLb:setColor(G_ColorRed)
					    cell:addChild(skillUseLb)

					    addH = addH + skillUseLb:getContentSize().height
					end

					local skillDescLb = self.skillDescLbTb[1]
				    skillDescLb:setAnchorPoint(ccp(0,0))
				    skillDescLb:setPosition(ccp(firstLbX,addH))
				    cell:addChild(skillDescLb)

				    addH = addH + skillDescLb:getContentSize().height + 20

				    local skillNameLb = GetTTFLabel(superEquipVoApi:getEquipSkillNameById(skillId,skillLv),self.fontSize)
					skillNameLb:setAnchorPoint(ccp(0,0.5))
					skillNameLb:setPosition(ccp(firstLbX,addH))
					cell:addChild(skillNameLb)

					addH = addH + 40
				end
			end
            local skillTitleStr
		    if self.itemCfg.master and self.itemCfg.master == 1 then
		    	skillTitleStr = getlocal("superEquip_master_infoSkill")
		    else
		    	skillTitleStr = getlocal("superEquip_infoSkill")
		    end

			local skillTitleLb = GetTTFLabel(skillTitleStr,G_t4)
		    skillTitleLb:setAnchorPoint(ccp(0.5,0.5))
		    skillTitleLb:setPosition(ccp(cellWidth/2, addH))
		    cell:addChild(skillTitleLb)
		end
        return cell
    elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
        G_removeFlicker(self.bgLayer)
   elseif fn=="ccTouchEnded"  then
       
   end
end

-- 分解单件装备
function superEquipInfoDialog:sellOneEquip()
	if self.item.num<=self.item:getEquipBattleNum() then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_decompose_no_enough"),30)
		do return end
	end

	if superEquipVoApi:checkIfMasterIsOpen() == true  and self.item:getFreeNum() == 0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_decompose_no_enough2"),30)
		do return end
	end

	-- 获取分解奖励
	local award = self:getSellProps()
	-- 格式化分解奖励
	award = FormatItem(award)
	local equipId = self.eId
	local equipCfg = superEquipVoApi:getEquipCfgById(equipId)
	local equipColor = equipCfg.color
	local function onConfirm()
		local function decomposeCallBack(fn,data)
			local ret,sData=base:checkServerData(data)
            if ret==true then
                local award = FormatItem(sData.data.reward) or {}
                for k,v in pairs(award) do
					if v.type~="se" then
						G_addPlayerAward(v.type,v.key,v.id,v.num)
					end
				end
                G_showRewardTip(award,true)
                
                -- 刷新装备列表
                superEquipVoApi:refreshEquipListByColor({equipColor})
            end
		end
		if equipColor>5 then
			socketHelper:redEquipSale(decomposeCallBack,equipId)
		else
			socketHelper:superEquipDecompose(equipId,decomposeCallBack)
		end
	end
	smallDialog:showSuperEquipDecomposeReward("aD_smallBg.png",CCSizeMake(550,430),CCRect(0, 0, 400, 350),CCRect(134,100,2,1),true,self.layerNum,award,getlocal("superEquip_btn_decompose"),getlocal("superEquip_bulk_sale_prompt",{1}),onConfirm)
	self:close()
end

-- 获取分解这件装备的所得道具
function superEquipInfoDialog:getSellProps()
	local elist = {}
	elist[self.eId] = 1
	-- 此次分解获得的所有道具
	local totalProp = superEquipVoApi:getEquipDecomposeByElist(elist)
	return totalProp
end

function superEquipInfoDialog:dispose()
	self.tv = nil
	self.oneHeight = nil--装备属性每行所占高度
	self.dialogHeight=nil
	self.dialogWidth=nil
	self.eId = nil
	self.item = nil--格式是superEquipVo
	self.itemCfg = nil
	self.operatType = nil
	self.fontSize = nil
	self.skillDescLbTb = nil
end
