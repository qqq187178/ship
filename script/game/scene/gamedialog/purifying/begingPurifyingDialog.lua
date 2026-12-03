begingPurifyingDialog = commonDialog:new()

--doType 操作类型 1 配件精炼  2 超级装备大师洗练
function begingPurifyingDialog:new(parent,vo,position,tankId,callback,doType)
	local nc = {}
	setmetatable(nc, self)
	self.__index = self
	self.parent=parent
	self.itemVo=vo-- doType == 2 时代表大师数据  否则就是配件数据
	self.position=position
	self.tankId=tankId
    self.callback = callback
    self.doType = doType or 1
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneImage.plist")
	return nc
end	

function begingPurifyingDialog:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))  
end	

function begingPurifyingDialog:initLayer()
	local function bsClick()
	end
	local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),bsClick)
	backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, 250))
	backSprie:ignoreAnchorPointForPosition(false);
	backSprie:setAnchorPoint(ccp(0.5,1));
	backSprie:setIsSallow(false)
	backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-100))
	backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
	self.bgLayer:addChild(backSprie,1)

	local typeStr = ""
    local typeOfPurifyingStr = ""
    local continuationStr = ""
    local consumeStr = ""
    if self.doType == 1 then
        typeStr = getlocal("purifying_type")
        typeOfPurifyingStr = getlocal("auto_purifying")
        continuationStr = getlocal("purifying_continuation")
        consumeStr = getlocal("purifying_consume",{""})
    elseif self.doType == 2 then
        typeStr = getlocal("superEquip_master_washType")
        typeOfPurifyingStr = getlocal("superEquip_master_washType1")
        continuationStr = getlocal("superEquip_master_washContinuation")
        consumeStr = getlocal("superEquip_master_washConsume",{""})
    end

    local typelb = GetTTFLabelWrap(typeStr,25,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	typelb:setAnchorPoint(ccp(0,0.5))
    typelb:setPosition(20,backSprie:getContentSize().height-50)
    backSprie:addChild(typelb)

    local typeSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),bsClick)
    typeSp:setContentSize(CCSizeMake(150, 80))
    typeSp:setPosition(340,backSprie:getContentSize().height-50)
    typeSp:setScaleY(0.7)
    backSprie:addChild(typeSp)

    local typeOfPurifying = GetTTFLabelWrap(typeOfPurifyingStr,25,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    typeOfPurifying:setPosition(340,backSprie:getContentSize().height-50)
    backSprie:addChild(typeOfPurifying)
    self.typeOfPurifying=typeOfPurifying
    self.typeFlag = 1


    local continuationlb = GetTTFLabelWrap(continuationStr,25,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	continuationlb:setAnchorPoint(ccp(0,0.5))
    continuationlb:setPosition(20,backSprie:getContentSize().height-130)
    backSprie:addChild(continuationlb)

    local continuationSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),bsClick)
    continuationSp:setContentSize(CCSizeMake(150, 80))
    continuationSp:setPosition(340,backSprie:getContentSize().height-130)
    continuationSp:setScaleY(0.7)
    backSprie:addChild(continuationSp)

    self.numLb = GetTTFLabel(getlocal("purifying_num",{self.typeNumTb[1]}),25)
    self.numLb:setPosition(340,backSprie:getContentSize().height-130)
    backSprie:addChild(self.numLb)
    self.numFlag = 1

    local consumeLb = GetTTFLabel(consumeStr,20)
	consumeLb:setAnchorPoint(ccp(0,0))
    consumeLb:setPosition(20,20)
    consumeLb:setColor(G_ColorYellowPro)
    backSprie:addChild(consumeLb)
    self.consumeLb=consumeLb

    local award,num = self:getConsumeKeyAndNum()

    local numStr = FormatNumber(self.typeNumTb[1]*num)
    local numConsume = GetTTFLabel(numStr,20)
    numConsume:setAnchorPoint(ccp(0,0.5))
    numConsume:setPosition(ccp(self.consumeLb:getContentSize().width+10,self.consumeLb:getContentSize().height/2))
    self.consumeLb:addChild(numConsume)
    self.numConsume=numConsume

    local r4 = playerVoApi:getR4()
    if num*self.typeNumTb[self.numFlag]>r4 then
        self.numConsume:setColor(G_ColorRed)
    else
        self.numConsume:setColor(G_ColorWhite)
    end

    local function nilTouch()
    end
    self.consumeSp=LuaCCSprite:createWithSpriteFrameName("resource_r4.png",nilTouch)
    self.consumeSp:setAnchorPoint(ccp(0,0.5))
    self.numConsume:addChild(self.consumeSp)
    self.consumeSp:setPosition(ccp(self.numConsume:getContentSize().width+10,self.numConsume:getContentSize().height/2))

    local function touchLeftBtn(tag)
    	if tag==1 then
    		self.typeFlag=self.typeFlag-1
            self:refreshConsume(true)
    		if self.typeFlag==1 then
    			self.typeOfPurifying:setString(self.typeStrTb[self.typeFlag])
    			self.leftMenu1:setEnabled(false)
    			self.rightMenu1:setEnabled(true)

			else
				self.typeOfPurifying:setString(self.typeStrTb[self.typeFlag])
    			self.leftMenu1:setEnabled(true)
    			if self.typeFlag==SizeOfTable(self.typeStrTb) then
				else
	    			self.rightMenu1:setEnabled(true)
    			end
    		end
    	end
    	if tag==2 then
    		self.numFlag=self.numFlag-1
            self:refreshConsume()
    		if self.numFlag==1 then
    			self.numLb:setString(getlocal("purifying_num",{self.typeNumTb[self.numFlag]}))
    			self.leftMenu2:setEnabled(false)
    			self.rightMenu2:setEnabled(true)
			else
				self.numLb:setString(getlocal("purifying_num",{self.typeNumTb[self.numFlag]}))
    			self.leftMenu2:setEnabled(true)
    			if self.numFlag==SizeOfTable(self.typeNumTb) then
				else
	    			self.rightMenu2:setEnabled(true)
    			end
    		end
    	end
    end

    for i=1,2 do
		local leftBtn1=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",touchLeftBtn,i,nil,nil)
		local leftMenu1=CCMenu:createWithItem(leftBtn1)
		leftMenu1:setAnchorPoint(ccp(0.5,0.5))
		leftMenu1:setTouchPriority(-(self.layerNum-1)*20-4)
		if i==1 then
			leftMenu1:setPosition(ccp(200,backSprie:getContentSize().height-50))
			self.leftMenu1=leftBtn1
		elseif i==2 then
			leftMenu1:setPosition(ccp(200,backSprie:getContentSize().height-130))
			self.leftMenu2=leftBtn1
		end
		backSprie:addChild(leftMenu1,1)
		leftBtn1:setEnabled(false)
    end

    local function touchRightBtn(tag)
    	if tag==1 then
    		self.typeFlag=self.typeFlag+1
            self:refreshConsume(true)
    		if self.typeFlag==SizeOfTable(self.typeStrTb) then
    			self.typeOfPurifying:setString(self.typeStrTb[self.typeFlag])
    			self.rightMenu1:setEnabled(false)
    			self.leftMenu1:setEnabled(true)
			else
				self.typeOfPurifying:setString(self.typeStrTb[self.typeFlag])
    			self.rightMenu1:setEnabled(true)
    			if self.typeFlag==1 then
				else
	    			self.leftMenu1:setEnabled(true)
    			end
    		end
    	end
    	if tag==2 then
    		self.numFlag=self.numFlag+1
            self:refreshConsume()
    		if self.numFlag==SizeOfTable(self.typeNumTb) then
    			self.numLb:setString(getlocal("purifying_num",{self.typeNumTb[self.numFlag]}))
    			self.rightMenu2:setEnabled(false)
    			self.leftMenu2:setEnabled(true)
			else
				self.numLb:setString(getlocal("purifying_num",{self.typeNumTb[self.numFlag]}))
    			self.rightMenu2:setEnabled(true)
    			if self.numFlag==1 then
				else
	    			self.leftMenu2:setEnabled(true)
    			end
    		end
    	end
    end
    for i=1,2 do
		local rightBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",touchRightBtn,i,nil,nil)
		rightBtn:setRotation(180)
		local rightMenu=CCMenu:createWithItem(rightBtn)
		rightMenu:setAnchorPoint(ccp(0.5,0.5))
		rightMenu:setTouchPriority(-(self.layerNum-1)*20-4)
		if i==1 then
			rightMenu:setPosition(ccp(490,backSprie:getContentSize().height-50))
			self.rightMenu1=rightBtn
		elseif i==2 then
			rightMenu:setPosition(ccp(490,backSprie:getContentSize().height-130))
			self.rightMenu2=rightBtn
		end		
		backSprie:addChild(rightMenu,1)
		rightBtn:setEnabled(false)
    end

    if SizeOfTable(self.typeStrTb)>1 then
    	self.rightMenu1:setEnabled(true)
    end
    if SizeOfTable(self.typeNumTb)>1 then
    	self.rightMenu2:setEnabled(true)
    end

    local tipLb = GetTTFLabelWrap(getlocal("purifying_tip"),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    tipLb:setAnchorPoint(ccp(0,0))
    tipLb:setPosition(ccp(40,self.bgLayer:getContentSize().height-390))
    tipLb:setColor(G_ColorYellowPro)
	self.bgLayer:addChild(tipLb)	

	local tb
    if self.doType == 2 then
        self.typeTb={0,0,0,0,0,0,0}
        tb = {getlocal("superEquip_master_washAuto_up"),getlocal("purifying_life_up"),getlocal("purifying_attact_up"),getlocal("movga_mingzhong"),getlocal("movga_jidong"),getlocal("movga_baoji"),getlocal("movga_zhuangjia")}
    else
        self.typeTb={0,0,0,0,0}
        tb={getlocal("purifying_accessary_up"),getlocal("purifying_attact_up"),getlocal("purifying_life_up"),getlocal("purifying_jipo_up"),getlocal("purifying_protect_up")}
	end
    local function touch1(object,name,tag)		
		if self.typeTb[tag-100]==0 then
			self.typeTb[tag-100]=1
			local typeSp1=tolua.cast(self.bgLayer:getChildByTag(tag),"LuaCCSprite")
			typeSp1:initWithSpriteFrameName("alien_stone_check_flag.png")
			typeSp1:setAnchorPoint(ccp(0,0.5));
		else
			self.typeTb[tag-100]=0
			local typeSp1=tolua.cast(self.bgLayer:getChildByTag(tag),"LuaCCSprite")
			typeSp1:initWithSpriteFrameName("alien_stone_check_bg.png")
			typeSp1:setAnchorPoint(ccp(0,0.5));
		end
    end
	for k,v in pairs(tb) do
		local typeSp1=LuaCCSprite:createWithSpriteFrameName("alien_stone_check_bg.png",touch1)
	    typeSp1:setAnchorPoint(ccp(0,0.5));
	    typeSp1:setTag(k+100)
	    typeSp1:setTouchPriority(-(self.layerNum-1)*20-4);
	    typeSp1:setPosition(210,self.bgLayer:getContentSize().height-430-(k-1)*50)
	    self.bgLayer:addChild(typeSp1,2)

	    local lb = GetTTFLabelWrap(v,G_getLS(25,18),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    lb:setAnchorPoint(ccp(0,0.5))
	    lb:setPosition(ccp(100,typeSp1:getContentSize().height/2))
	    typeSp1:addChild(lb)
	end

	local function btnPurifyingCallback()
        if base.harmonyversion == 1 and self.doType == 1 then
            local usedTimes = accessoryVoApi:getSuccinct_nums(self.typeFlag)
            local maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.typeFlag)
            if usedTimes + self.typeNumTb[self.numFlag] > maxTimes then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_limitMax"),30)
                return
            end
        end

        if self.doType == 2 then
            local usedTimes = superEquipVoApi:getMasterWashTimes(self.typeFlag)
            local maxTimes = superEquipVoApi:getMasterWashMaxTimes(self.typeFlag)
            if usedTimes + self.typeNumTb[self.numFlag] > maxTimes then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_wash_limitMax"),30)
                return
            end
        end

        local jldsLeftNum = nil --这些次后必然升级
        require "luascript/script/game/gamemodel/activity/acPjjlVoApi"
        if acPjjlVoApi:checkIsActiveStatus() and self.typeFlag == 3 then --选的大师
            jldsLeftNum = acPjjlVoApi:getUpLeftNum()
            print("jldsLeftNum ++++++++ " .. tostring(jldsLeftNum))
        end

		local function callback(fn,data)
			local oldLevel = accessoryVoApi:getSuccinct_level()
            local ret,sData = base:checkServerData(data)
            if ret==true then 
                if sData.data==nil then 
                  return
                end
                if sData.data.accessory then
                    accessoryVoApi:updateSuccinctData(sData.data.accessory)
                    self:refresh()
                end
                if sData.data.report then
					require "luascript/script/game/scene/gamedialog/purifying/begingPurifyingDialog2"
					local td=begingPurifyingDialog2:new(self,sData.data.report,self.itemVo,self.typeNumTb[self.numFlag],self.typeFlag,self.typeTb,self.position,self.tankId,oldLevel,nil,jldsLeftNum)
					local tbArr={}
					local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("begin_purifying"),true,self.layerNum+1)
					sceneGame:addChild(dialog,self.layerNum+1)
                end
            end
        end
        local isSelect = false
        for k,v in pairs(self.typeTb) do
        	if v==1 then
        		isSelect = true
                break
        	end
        end
        if isSelect==false then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_select_tip"),30)
    	else

	    	local award,num = self:getConsumeKeyAndNum()
            if award == nil then
                do return end
            end

	        if award.key=="r4" then
	            local r4 = playerVoApi:getR4()
	            if num*self.typeNumTb[self.numFlag]>r4 then
	                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourcelimit"),30)
	                return
	            end
	        elseif award.key=="p8" then
                local shopProps = accessoryVoApi:getShopPropNum()
                if num*self.typeNumTb[self.numFlag]>shopProps.p8 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_crystal_notenough"),30)
                    return
                end 
                local propNum = {shopProps.p8-num*self.typeNumTb[self.numFlag],shopProps.p9,shopProps.p10}
                accessoryVoApi:setShopPropNum(propNum)
	            
	        elseif award.key=="p9" then
	            
                local shopProps = accessoryVoApi:getShopPropNum()
                if num*self.typeNumTb[self.numFlag]>shopProps.p9 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_crystal_notenough"),30)
                    return
                end 
	            local propNum = {shopProps.p8,shopProps.p9-num*self.typeNumTb[self.numFlag],shopProps.p10}
                accessoryVoApi:setShopPropNum(propNum) 
	            
	        elseif award.key=="p10" then
	            
                local shopProps = accessoryVoApi:getShopPropNum()
                if num*self.typeNumTb[self.numFlag]>shopProps.p10 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_crystal_notenough"),30)
                    return
                end 
	            local propNum = {shopProps.p8,shopProps.p9,shopProps.p10-num*self.typeNumTb[self.numFlag]}
                accessoryVoApi:setShopPropNum(propNum)
	           
	        elseif award.key=="gems" then
                local costNum=self:getCurCost()
	            if playerVoApi:getGems()<costNum then
	                GemsNotEnoughDialog(nil,nil,costNum-playerVoApi:getGems(),self.layerNum+1,costNum)
	                return
	            end 
            else
                local hadNum = bagVoApi:getItemNumId(award.id)
                if num*self.typeNumTb[self.numFlag]>hadNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newTech_pNotEnought"),30)
                    return
    	        end
            end
            if self.doType == 2 then
                local function masterWash(report)
                    if report then
                        self:refresh()
                        require "luascript/script/game/scene/gamedialog/purifying/begingPurifyingDialog2"
                        local td=begingPurifyingDialog2:new(self,report,self.itemVo,self.typeNumTb[self.numFlag],self.typeFlag,self.typeTb,nil,nil,oldLevel,self.doType)
                        local tbArr={}
                        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_master_washBegin"),true,self.layerNum+1)
                        sceneGame:addChild(dialog,self.layerNum+1)
                    end
                end
                --超级装备大师洗练
                superEquipVoApi:masterWashAuto(self.itemVo.id,self.typeFlag,self.numFlag,self.typeTb,masterWash)
            elseif self.doType == 1 then
        		socketHelper:accessoryPurifying(self.typeNumTb[self.numFlag],self.typeFlag,self.position,self.tankId,self.typeTb,callback)
            end
        end
        
    end

    local function gotoPurifying()
        local award,num = self:getConsumeKeyAndNum()
        if award and num then
            local cost = self.typeNumTb[self.numFlag]*num
            local tipStr
            if self.doType == 2 and award.key=="gems" then
                tipStr = getlocal("purifying_superMaster_sureTip",{self:getCurCost()})
            elseif self.doType == 1 and self.typeFlag==3 then
                tipStr = getlocal("purifying_accessory_sureTip",{cost})
            end
            if tipStr then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),btnPurifyingCallback,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
            else
                btnPurifyingCallback()
            end
        end
    end
    local btnStr = ""
    if self.doType == 2 then
        btnStr = getlocal("superEquip_master_washBegin")
    else
        btnStr = getlocal("begin_purifying")
    end
    local purifyingItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",gotoPurifying,nil,btnStr,22)
    local purifyingMenu=CCMenu:createWithItem(purifyingItem)
    purifyingMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-430- SizeOfTable(tb) *50-20))
    purifyingMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(purifyingMenu)

    if (base.harmonyversion == 1 and self.doType == 1) or self.doType == 2 then
        local usedTimes,maxTimes
        if self.doType == 2 then
            usedTimes = superEquipVoApi:getMasterWashTimes(self.typeFlag)
            maxTimes = superEquipVoApi:getMasterWashMaxTimes(self.typeFlag)
        elseif self.doType == 1 and base.harmonyversion == 1 then
            usedTimes = accessoryVoApi:getSuccinct_nums(self.typeFlag)
            maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.typeFlag)
        end
        if usedTimes and maxTimes then
            local lastTimes = 0
            if maxTimes > usedTimes then
                lastTimes = maxTimes - usedTimes
            end
            
            if self.doType == 2 then
                self.timesLimit = GetTTFLabel(getlocal("superEquip_master_wash_limitCurrent",{getlocal("superEquip_master_washType"..self.typeFlag),lastTimes}),20)
            else
                self.timesLimit = GetTTFLabel(getlocal("purifying_limitCurrent",{getlocal("purifying_common"),lastTimes}),20)
            end
            self.timesLimit:setAnchorPoint(ccp(0.5,0.5))
            self.bgLayer:addChild(self.timesLimit)
            self.timesLimit:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-450-5*70))
            if lastTimes == 0 then
                self.timesLimit:setColor(G_ColorRed)
            else
                self.timesLimit:setColor(G_ColorWhite)
            end
            purifyingMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-450-5*70-60))

            local function clickAddTimes()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if accessoryVoApi:getPurifyAddTimesProp(self.typeFlag) == nil then
                    do return end
                end
                local needProp = accessoryVoApi:getPurifyAddTimesProp(self.typeFlag)
                if bagVoApi:getItemNumId(needProp.id) > 0 then
                    local function confirmHandler()
                        local function addCallBack()
                            self:refresh()
                        end
                        accessoryVoApi:requestAddPurifyTimes(needProp,addCallBack)
                    end
                    local typeStr = ""
                    if self.typeFlag==1 then
                        typeStr = getlocal("purifying_common")
                    elseif self.typeFlag==2 then
                        typeStr = getlocal("purifying_expert")
                    else
                        typeStr = getlocal("purifying_master")
                    end
                    local promptStr = getlocal("accessoryPurify_addTimesPrompt",{needProp.name,typeStr,accessoryVoApi:getPurifyTimesPropCanAddNum(self.typeFlag)}) 
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessoryPurify_addTimesPrompt2",{needProp.name}),28)
                end
            end
            self.timesAddBtn = LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",clickAddTimes)
            self.timesAddBtn:setAnchorPoint(ccp(0,0.5))
            self.timesAddBtn:setTouchPriority(-(self.layerNum-1)*20-5)
            self.bgLayer:addChild(self.timesAddBtn)
            self:refreshTimesAddBtn()
        end
    end
    self:refreshConsume()
end

function begingPurifyingDialog:refreshTimesAddBtn()
    if self.timesAddBtn then
        self.timesAddBtn:setPosition(self.timesLimit:getPositionX()+self.timesLimit:getContentSize().width/2 + 10,self.timesLimit:getPositionY())
        if accessoryVoApi:getPurifyAddTimesProp(self.typeFlag) == nil then
            self.timesAddBtn:setVisible(false)
        else
            self.timesAddBtn:setVisible(true)
        end
    end
end

function begingPurifyingDialog:checkBuff()
    local buffData = G_findBuffData("b13")
    if self.addSp2 then
        self.addSp2:removeFromParentAndCleanup(true)
        self.addSp2=nil
    end
    if self.addLb2 then
        self.addLb2:removeFromParentAndCleanup(true)
        self.addLb2=nil
    end
    local oneLb=self.numConsume
    local award,num = self:getConsumeKeyAndNum()
    if buffData and oneLb and self.doType==2 and award and award.key=="gems" then
        local oneParent=oneLb:getParent()
        local oldX=oneLb:getPositionX()
        local oldY=oneLb:getPositionY() 
        local costNum=self:getCurCost()
        self.addSp2=G_addSp(oneParent, ccp(oldX, oldY), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=oneLb:getContentSize().width/4})
        self.addLb2=G_addLb(oneParent, ccp(oldX+120, oldY), FormatNumber(costNum), G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
    end
end

function begingPurifyingDialog:getCurCost()
    local buffData = G_findBuffData("b13")
    local award,num = self:getConsumeKeyAndNum()
    local oneCost = self.typeNumTb[self.numFlag]*num
    if buffData then
        return math.ceil(oneCost*(1-buffData.rate))
    else
        return oneCost
    end
end

function begingPurifyingDialog:getConsume()
    if self.doType == 1 then
        local position = tonumber(string.sub(self.position,2))
        local priceTb = succinctCfg.price[position]
        local price = priceTb[self.typeFlag]
        local award = FormatItem(price)
        return award[1]
    elseif self.doType == 2 then
        return superEquipVoApi:getMasterWashCost(superEquipVoApi:getMasterWashTypeForShow(self.typeFlag,self.itemVo.id))
    end
    return nil
end

function begingPurifyingDialog:getConsumeKeyAndNum()
    local award = self:getConsume()
    local num=0
    if self.doType == 1  and award then
        local level = accessoryVoApi:getSuccinct_level()
        if award.key=="r4" then
            if level < succinctCfg.privilege_5 then
                num=award.num
            elseif level < succinctCfg.privilege_10 then
                num=award.num*0.9
            else
                num=award.num*0.8
            end

            --精炼消耗石油降低x%（消耗类）
            local addNum=G_addBuff("b28") or 0
            num=num*(1-addNum)
        elseif award.key=="p8" then       
            if level < succinctCfg.privilege_7 then
                num=award.num
            elseif level < succinctCfg.privilege_11 then
                num=award.num*0.9
            else
                num=award.num*0.8
            end
        elseif award.key=="p9" then
            if level < succinctCfg.privilege_7 then
                num=award.num
            elseif level < succinctCfg.privilege_11 then
                num=award.num*0.9
            else
                num=award.num*0.8
            end
        elseif award.key=="p10" then       
           if level < succinctCfg.privilege_7 then
                num=award.num
            elseif level < succinctCfg.privilege_11 then
                num=award.num*0.9
            else
                num=award.num*0.8
            end
        elseif award.key=="gems" then
           if level < succinctCfg.privilege_8 then
                num=award.num
            else
                num=award.num*0.9
            end
        end
    elseif self.doType == 2 and award then
        num = award.num
    end
    return award,num
end

function begingPurifyingDialog:initTableView()
	self:initTypeLb()
    self:initLayer()
	local function callBack(...)
       -- return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,G_VisibleSizeHeight-300),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function begingPurifyingDialog:initTypeLb()
	self.typeStrTb={}
    self.typeNumTb={}
    
    if self.doType == 1 then
        local level = accessoryVoApi:getSuccinct_level()

    	if level < succinctCfg.privilege_2 then
    		self.typeStrTb[1]=getlocal("auto_purifying")
    	elseif level < succinctCfg.privilege_4 then
    		self.typeStrTb[1]=getlocal("auto_purifying")
    		self.typeStrTb[2]=getlocal("privilege_2")
    	else
    		self.typeStrTb[1]=getlocal("auto_purifying")
    		self.typeStrTb[2]=getlocal("privilege_2")
    		self.typeStrTb[3]=getlocal("privilege_4")
    	end
    	
    	if level < succinctCfg.privilege_3 then
    		self.typeNumTb[1]=10
    	elseif level < succinctCfg.privilege_6 then
    		self.typeNumTb[1]=10
    		self.typeNumTb[2]=20
    	elseif level < succinctCfg.privilege_9 then
    		self.typeNumTb[1]=10
    		self.typeNumTb[2]=20
    		self.typeNumTb[3]=50
    	else
    		self.typeNumTb[1]=10
    		self.typeNumTb[2]=20
    		self.typeNumTb[3]=50
    		self.typeNumTb[4]=100
    	end
    elseif self.doType == 2 then
        self.typeStrTb[1] = getlocal("superEquip_master_washType1")
        self.typeStrTb[2] = getlocal("superEquip_master_washType2")
        self.typeNumTb = superEquipVoApi:getMasterAutoWashTimes()
    end
end

function begingPurifyingDialog:refresh()   
	self.parent:refresh()
	self.parent:refreshType()
    self:refreshConsume(true)
end	

function begingPurifyingDialog:refreshConsume(refreshTimes)
    local award,num = self:getConsumeKeyAndNum()
    if award == nil then
        do return end
    end
    local numStr = FormatNumber(self.typeNumTb[self.numFlag]*num)
    self.numConsume:setString(numStr)
    
    if self.doType == 1 then
        if self.typeFlag==1 then
            -- self.consumeSp:initWithSpriteFrameName("resource_r4.png")
            local frame =CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("resource_r4.png")
            if frame then
                self.consumeSp:setDisplayFrame(frame)
            end
            self.consumeSp:setScale(1)
            local r4 = playerVoApi:getR4()
            if num*self.typeNumTb[self.numFlag]>r4 then
                self.numConsume:setColor(G_ColorRed)
            else
                self.numConsume:setColor(G_ColorWhite)
            end
        elseif self.typeFlag==2 then
            if award.key=="p8" then
                -- self.consumeSp:initWithSpriteFrameName("accessoryP8_1.png")
                local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("accessoryP8_1.png")
                if frame then
                    self.consumeSp:setDisplayFrame(frame)
                end
                local shopProps = accessoryVoApi:getShopPropNum()
                if num*self.typeNumTb[self.numFlag]>shopProps.p8 then
                    self.numConsume:setColor(G_ColorRed)
                else
                    self.numConsume:setColor(G_ColorWhite)
                end
            elseif award.key=="p9" then
                -- self.consumeSp:initWithSpriteFrameName("accessoryP9_1.png")
                local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("accessoryP9_1.png")
                if frame then
                    self.consumeSp:setDisplayFrame(frame)
                end
                local shopProps = accessoryVoApi:getShopPropNum()
                if num*self.typeNumTb[self.numFlag]>shopProps.p9 then
                    self.numConsume:setColor(G_ColorRed)
                else
                    self.numConsume:setColor(G_ColorWhite)
                end
            else
                -- self.consumeSp:initWithSpriteFrameName("accessoryP10_1.png")
               local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("accessoryP10_1.png")
                if frame then
                    self.consumeSp:setDisplayFrame(frame)
                end
                local shopProps = accessoryVoApi:getShopPropNum()
                if num*self.typeNumTb[self.numFlag]>shopProps.p10 then
                    self.numConsume:setColor(G_ColorRed)
                else
                    self.numConsume:setColor(G_ColorWhite)
                end
            end
            self.consumeSp:setScale(0.3)
        else
            -- self.consumeSp:initWithSpriteFrameName("IconGold.png")
            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("IconGold.png")
            if frame then
                self.consumeSp:setDisplayFrame(frame)
            end
            self.consumeSp:setScale(1)
             if playerVoApi:getGems()<num*self.typeNumTb[self.numFlag] then
                self.numConsume:setColor(G_ColorRed)
            else
                self.numConsume:setColor(G_ColorYellow)
            end 
        end
    elseif self.doType == 2 then
        if award.key=="gems" then
            -- self.consumeSp:initWithSpriteFrameName("IconGold.png")
            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("IconGold.png")
            if frame then
                self.consumeSp:setDisplayFrame(frame)
            end
            self.consumeSp:setScale(1)
             if playerVoApi:getGems()<self:getCurCost() then
                self.numConsume:setColor(G_ColorRed)
            else
                self.numConsume:setColor(G_ColorYellow)
            end
        else
            -- self.consumeSp:initWithSpriteFrameName(award.pic)
            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(award.pic)
            if frame then
                self.consumeSp:setDisplayFrame(frame)
            end
            self.consumeSp:setScale(30/self.consumeSp:getContentSize().width)
            local hadNum = bagVoApi:getItemNumId(award.id)
            if num*self.typeNumTb[self.numFlag]>hadNum then
                self.numConsume:setColor(G_ColorRed)
            else
                self.numConsume:setColor(G_ColorWhite)
            end
        end
    end
    self.consumeSp:setPosition(ccp(self.numConsume:getContentSize().width+20,self.numConsume:getContentSize().height/2))
    
    --刷新精炼次数显示
    if ((base.harmonyversion == 1 and self.doType == 1) or self.doType == 2) and self.timesLimit and refreshTimes == true then
        local usedTimes,maxTimes
        if self.doType == 2 then
            usedTimes = superEquipVoApi:getMasterWashTimes(self.typeFlag)
            maxTimes = superEquipVoApi:getMasterWashMaxTimes(self.typeFlag)
        elseif base.harmonyversion == 1 and self.doType == 1 then
            usedTimes =  accessoryVoApi:getSuccinct_nums(self.typeFlag)
            maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.typeFlag)
        end
        if usedTimes and maxTimes then
            local lastTimes = 0
            if maxTimes > usedTimes then
                lastTimes = maxTimes - usedTimes
            end
            local str
            if self.doType == 2 then
                str = getlocal("superEquip_master_washType"..self.typeFlag)
                self.timesLimit:setString(getlocal("superEquip_master_wash_limitCurrent",{str,lastTimes}))
            else
                if self.typeFlag==1 then
                    str = getlocal("purifying_common")
                elseif self.typeFlag==2 then
                    str = getlocal("purifying_expert")
                else
                    str = getlocal("purifying_master")
                end
                self.timesLimit:setString(getlocal("purifying_limitCurrent",{str,lastTimes}))
                self:refreshTimesAddBtn()
            end
            if lastTimes == 0 then
                self.timesLimit:setColor(G_ColorRed)
            else
                self.timesLimit:setColor(G_ColorWhite)
            end
        end
    end

    self:checkBuff()
end 

function begingPurifyingDialog:getLeftAction(leftMenu1)
	local posX,posY=leftMenu1:getPosition()
	local posX2=posX+20

	local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
	local fadeIn=CCFadeIn:create(0.5)
	local carray=CCArray:create()
	carray:addObject(mvTo)
	carray:addObject(fadeIn)
	local spawn=CCSpawn:create(carray)

	local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
	local fadeOut=CCFadeOut:create(0.5)
	local carray2=CCArray:create()
	carray2:addObject(mvTo2)
	carray2:addObject(fadeOut)
	local spawn2=CCSpawn:create(carray2)

	local seq=CCSequence:createWithTwoActions(spawn2,spawn)
	return CCRepeatForever:create(seq)
end	
function begingPurifyingDialog:getRightAction(rightMenu)
	local posX,posY=rightMenu:getPosition()
    local posX2=posX-20

    local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
    local fadeIn=CCFadeIn:create(0.5)
    local carray=CCArray:create()
    carray:addObject(mvTo)
    carray:addObject(fadeIn)
    local spawn=CCSpawn:create(carray)

    local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
    local fadeOut=CCFadeOut:create(0.5)
    local carray2=CCArray:create()
    carray2:addObject(mvTo2)
    carray2:addObject(fadeOut)
    local spawn2=CCSpawn:create(carray2)

    local seq=CCSequence:createWithTwoActions(spawn2,spawn)
    return CCRepeatForever:create(seq)
end	



function begingPurifyingDialog:eventHandler(handler,fn,idx,cel)
end	

function begingPurifyingDialog:dispose()
    if self.callback~=nil then
        self.callback()
    end
    self.parent=nil
    self.itemVo=nil
    self.position=nil
    self.tankId=nil
    self.consumeSp=nil
    self.numConsume=nil
    self.typeNumTb=nil
    self.typeStrTb=nil
    self.numLb=nil
    self.consumeLb=nil
    self.typeFlag=nil
    self.numFlag=nil
end
