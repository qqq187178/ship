--战机过载零件小面板
planeOverLoadPageDialog=smallDialog:new()

function planeOverLoadPageDialog:new(selectTb,selectIndex,posIndex,placeIndex,selectType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.selectTb=selectTb--可选集合
	nc.showIndex=selectIndex--当前显示零件index
	nc.posIndex = posIndex--在哪个槽位上
	nc.placeIndex = placeIndex--在哪个镶嵌孔上 装置用
	nc.selectType = selectType--类型 1 零件 2 装置 3 零件碎片
    nc.list = nil
	nc.dialogWidth=550
	nc.dialogHeight=600
	nc.tipH = nil
	spriteController:addPlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:addTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")
	return nc
end

function planeOverLoadPageDialog:init(layerNum)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false

	local fontSize = G_getLS(24,20)
    if self.selectType == 1 then
    	self.dialogHeight = self.dialogHeight + 100
    end
	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local function close()
		self:close()
	end
	local titleStr
	if self.selectType == 1 then
		titleStr = getlocal("plane2_part")
	elseif self.selectType == 2 then
		titleStr = getlocal("plane2_device")
	elseif self.selectType == 3 then
		titleStr = getlocal("plane2_partF")
	end
	self.bgLayer=G_getNewDialogBg(self.bgSize,titleStr,fontSize,nil,self.layerNum,true,close)
	self.dialogLayer=CCLayer:create()
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    self.tipH = 120
    local tipStr
    if self.selectType == 1 then
    	local btnMenu=CCMenu:create()
		--分解
		local function decomposHandler()
			if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
			PlayEffect(audioCfg.mouseClick)
			if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==115)then
                otherGuideMgr:toNextStep(116)
                do return end
            end
			local partId = self.selectTb[self.showIndex]
			if partId then
				local function callback()
					self:close()
				end
				planeOverLoadVoApi:showPartDecomposeSDialog(partId,self.layerNum+1,callback)
		    end
		end
		local decomposItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",decomposHandler,nil,getlocal("decompose"),G_t8)
        btnMenu:addChild(decomposItem)
        local function lockHandler()
			if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
			PlayEffect(audioCfg.mouseClick)
			local partId = self.selectTb[self.showIndex]
			if partId then
				local function callback()
					self:close()
				end
				planeOverLoadVoApi:partLock(partId,callback)
			end
		end
		self.lockItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",lockHandler,101,"",G_t8,102)
        btnMenu:addChild(self.lockItem)
        if self.posIndex then
	        --装配
	        local function posedHandler()
	        	if G_checkClickEnable()==false then
		            do
		                return
		            end
		        else
		            base.setWaitTime=G_getCurDeviceMillTime()
		        end
				PlayEffect(audioCfg.mouseClick)
				if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==116)then
	                otherGuideMgr:toNextStep()
	            end
				local partId = self.selectTb[self.showIndex]
				if partId then
					local function callback()
						self:close()
					end
					planeOverLoadVoApi:partPosed(partId,self.posIndex,callback)
				end
			end
			local posedItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",posedHandler,nil,getlocal("accessory_ware"),G_t8)
			btnMenu:addChild(posedItem)
			btnMenu:alignItemsHorizontallyWithPadding(30)
		else
			btnMenu:alignItemsHorizontallyWithPadding(100)
		end
		btnMenu:setPosition(ccp(self.dialogWidth*0.5,60))
		btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		self.bgLayer:addChild(btnMenu)

    	tipStr = getlocal("plane2_partLockTip")
    elseif self.selectType == 2 then
    	local btnMenu=CCMenu:create()
    	local function lockHandler()
			if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
			PlayEffect(audioCfg.mouseClick)
			local deviceIdAndNum = self.selectTb[self.showIndex]
			if deviceIdAndNum then
		        local deviceVo = planeOverLoadVoApi:getDeviceVoById(deviceIdAndNum[1])
                if deviceVo then
					local function callback()
						self:close()
					end
					planeOverLoadVoApi:deviceLock(deviceVo:getId(),callback)
				end
			end
		end
		self.lockItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",lockHandler,101,"",G_t8,102)
        btnMenu:addChild(self.lockItem)

        if self.posIndex and self.placeIndex then
	        --装配
	        local function posedHandler()
	        	if G_checkClickEnable()==false then
		            do
		                return
		            end
		        else
		            base.setWaitTime=G_getCurDeviceMillTime()
		        end
				PlayEffect(audioCfg.mouseClick)
				local deviceIdAndNum = self.selectTb[self.showIndex]
				if deviceIdAndNum then
					local deviceVo = planeOverLoadVoApi:getDeviceVoById(deviceIdAndNum[1])
	                if deviceVo then
						local function callback()
							self:close()
						end
	                	local dId = planeOverLoadVoApi:getHoleDeviceByPosAndId(self.posIndex,self.placeIndex)
                        if dId then
                        	local dVo = planeOverLoadVoApi:getDeviceVoById(dId)
                        	if dVo and deviceVo:getStrong() < dVo:getStrong()  then
                        		local function onConfirm( ... )
						    		planeOverLoadVoApi:devicePosed(deviceVo:getId(),self.posIndex,self.placeIndex,callback)
						    	end
						        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("plane2_selectDeviceLessStrong_tip"),nil,self.layerNum+1)
						        do return end
                        	end
                        end
                        planeOverLoadVoApi:devicePosed(deviceVo:getId(),self.posIndex,self.placeIndex,callback)				
					end
				end
			end
			local posedItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",posedHandler,nil,getlocal("accessory_ware"),G_t8)
			btnMenu:addChild(posedItem)
			btnMenu:alignItemsHorizontallyWithPadding(100)
		end
		btnMenu:setPosition(ccp(self.dialogWidth*0.5,60))
		btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		self.bgLayer:addChild(btnMenu)
    elseif self.selectType == 3 then
    	local btnMenu=CCMenu:create()
		--分解
		local function decomposHandler()
			if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
			PlayEffect(audioCfg.mouseClick)
			local pfId = self.selectTb[self.showIndex]
			if pfId and self.slider then
				local count = math.floor(self.slider:getValue())
				if count then
					local function callback()
						self:close()
					end
					planeOverLoadVoApi:pFDecompose(pfId,count,callback)
				end
		    end
		end
		local decomposItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",decomposHandler,101,getlocal("decompose"),G_t8)
        local decomposMenu = CCMenu:createWithItem(decomposItem)
		decomposMenu:setPosition(ccp(self.dialogWidth*0.5-140,60))
		decomposMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		self.bgLayer:addChild(decomposMenu)
		decomposMenu:setTag(30)

        local sellDesc=GetTTFLabelWrap(getlocal("accessory_sell_desc"),G_getLS(20,18),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    sellDesc:setAnchorPoint(ccp(0.5,0.5))
	    sellDesc:setPosition(ccp(self.dialogWidth*0.5 - 140,150))
	    self.bgLayer:addChild(sellDesc)
	    sellDesc:setTag(31)

	    local getIcon = CCSprite:createWithSpriteFrameName("plane_OL_expCard.png")
	    getIcon:setAnchorPoint(ccp(0,0.5))
	    getIcon:setScale(0.4)
	    getIcon:setPosition(ccp(0,120))
	    self.bgLayer:addChild(getIcon)
	    getIcon:setTag(32)

	    local getNumLb = GetTTFLabel("",G_getLS(20,18))
	    getNumLb:setAnchorPoint(ccp(0,0.5))
	    getNumLb:setPosition(ccp(getIcon:getPositionX()+40, getIcon:getPositionY()))
	    self.bgLayer:addChild(getNumLb)
	    getNumLb:setTag(33)
	    getNumLb:setColor(G_ownedColor)
        
        local function composeHandler()
			if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
			PlayEffect(audioCfg.mouseClick)
			local pfId = self.selectTb[self.showIndex]
			if pfId then
				local function callback()
					self:close()
				end
				planeOverLoadVoApi:partFragmentCompose(pfId,callback)
			end
		end
		local composeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",composeHandler,101,getlocal("alienWeapon_compose"),G_t8,102)
        local composeMenu = CCMenu:createWithItem(composeItem)
		composeMenu:setPosition(ccp(self.dialogWidth*0.5+140,60))
		composeMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		self.bgLayer:addChild(composeMenu)
		composeMenu:setTag(34)

		local composeLb = GetTTFLabel("",G_getLS(20,18))
	    composeLb:setAnchorPoint(ccp(0.5,0.5))
	    composeLb:setPosition(ccp(composeMenu:getPositionX(), 120))
	    self.bgLayer:addChild(composeLb)
	    composeLb:setTag(35)


		local function sliderTouch(handler,object)
	        local count = math.floor(object:getValue())
	        if count>0 then
	            if self.selectedNumLb then
	                self.selectedNumLb:setString(count)
	            end
	            local pfId = self.selectTb[self.showIndex]
				local partFVo = planeOverLoadVoApi:getPartFragmentVoById(pfId)
	            if partFVo then
	                local getNumLb = tolua.cast(self.bgLayer:getChildByTag(33),"CCLabelTTF")
					getNumLb:setString(tostring(partFVo:getDecomposExp() * count))
	            end
	        end
	    end
	    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
	    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
	    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
	    self.slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
	    self.slider:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.slider:setIsSallow(true)
	    self.slider:setPosition(ccp(self.dialogWidth/2,200))
	    self.bgLayer:addChild(self.slider)

	    self:resetSlider(0)

	    local function resetSliderValue(valueNum)
	      if valueNum and valueNum >= 0 then
	        self.slider:setValue(valueNum)
	      end
	    end
	    
	    local function touchNumBg(object,name,tag)
	        local pfId = self.selectTb[self.showIndex]
			local partFVo = planeOverLoadVoApi:getPartFragmentVoById(pfId)
            if partFVo then
	            local numLen = string.len(partFVo:getNum())
	            smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("dailyAnswer_tab1_btn"),getlocal("tactical_input_title"))
	        end
	    end

	    local numBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png",touchNumBg)
	    numBg:setAnchorPoint(ccp(0.5,0.5))
	    numBg:setTouchPriority(-(self.layerNum-1)*20-4)
	    numBg:setPosition(self.dialogWidth/2,self.slider:getPositionY() + 60)
	    self.bgLayer:addChild(numBg)

	    self.selectedNumLb=GetTTFLabel("",G_t5)
	    self.selectedNumLb:setPosition(getCenterPoint(numBg))
	    numBg:addChild(self.selectedNumLb)

	    local function touchAdd()
	      if G_checkClickEnable()==false then
	          do
	              return
	          end
	      else
	          base.setWaitTime=G_getCurDeviceMillTime()
	      end
	      self.slider:setValue(self.slider:getValue()+1)
	    end

	    local function touchMinus()
	        if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
	        if self.slider:getValue()-1>0 then
	            self.slider:setValue(self.slider:getValue()-1);
	        end
	    end

	    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
	    addSp:setPosition(ccp(self.dialogWidth/2 + 200,self.slider:getPositionY()))
	    self.bgLayer:addChild(addSp)
	    addSp:setTouchPriority(-(self.layerNum-1)*20-3)

	    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
	    minusSp:setPosition(ccp(self.dialogWidth/2-200,self.slider:getPositionY()))
	    self.bgLayer:addChild(minusSp)
	    minusSp:setTouchPriority(-(self.layerNum-1)*20-3)


		self.tipH = 300
    end
    if tipStr then
	    local tipLb=GetTTFLabelWrap(tipStr,G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	    tipLb:setAnchorPoint(ccp(0.5,1))
	    tipLb:setPosition(self.dialogWidth*0.5,120+tipLb:getContentSize().height)
	    self.bgLayer:addChild(tipLb)
	    self.tipH = tipLb:getPositionY() + 10
	end

	local function clickContentLayer( ... )
		if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==114)then
            otherGuideMgr:toNextStep(115)
        end
	end

    self.contentLayer=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),clickContentLayer)
    self.contentLayer:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-self.tipH-50))
    self.bgLayer:addChild(self.contentLayer)
    self.contentLayer:setAnchorPoint(ccp(0.5,0))
    self.contentLayer:setPosition(ccp(self.dialogWidth*0.5,self.tipH))
    self.contentLayer:setTouchPriority(-(layerNum-1)*20-3)

    if self.selectType == 1 then
        local barBg1 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        barBg1:setAnchorPoint(ccp(0, 0))
        barBg1:setPosition(20, self.tipH+250)
        self.bgLayer:addChild(barBg1)

        local tLb = GetTTFLabelWrap(getlocal("newhero_hero_detail"),G_t5,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tLb:setAnchorPoint(ccp(0,0.5))
        tLb:setPosition(10,barBg1:getContentSize().height*0.5)
        barBg1:addChild(tLb)

        local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
	    attBg:setContentSize(CCSizeMake(self.dialogWidth,100))
	    attBg:setAnchorPoint(ccp(0.5,1))
	    attBg:setPosition(ccp(self.dialogWidth/2,barBg1:getPositionY()))
	    self.bgLayer:addChild(attBg)
	    attBg:setTag(11)

        local barBg2 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        barBg2:setAnchorPoint(ccp(0, 0))
        barBg2:setPosition(20, self.tipH+150)
        self.bgLayer:addChild(barBg2)

        local tLb = GetTTFLabelWrap(getlocal("plane2_device"),G_t5,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tLb:setAnchorPoint(ccp(0,0.5))
        tLb:setPosition(10,barBg2:getContentSize().height*0.5)
        barBg2:addChild(tLb)
        
        local attBg2=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
	    attBg2:setContentSize(CCSizeMake(self.dialogWidth,100))
	    attBg2:setAnchorPoint(ccp(0.5,1))
	    attBg2:setPosition(ccp(self.dialogWidth/2,barBg2:getPositionY()))
	    self.bgLayer:addChild(attBg2)
	    attBg2:setTag(12)
    elseif self.selectType == 2 then
    	local barBg1 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        barBg1:setAnchorPoint(ccp(0, 0))
        barBg1:setPosition(20, self.tipH+150)
        self.bgLayer:addChild(barBg1)

        local tLb = GetTTFLabelWrap(getlocal("newhero_hero_detail"),G_t5,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tLb:setAnchorPoint(ccp(0,0.5))
        tLb:setPosition(10,barBg1:getContentSize().height*0.5)
        barBg1:addChild(tLb)

	    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
	    attBg:setContentSize(CCSizeMake(self.dialogWidth,100))
	    attBg:setAnchorPoint(ccp(0.5,1))
	    attBg:setPosition(ccp(self.dialogWidth/2,barBg1:getPositionY()))
	    self.bgLayer:addChild(attBg)
	    attBg:setTag(11)
	elseif self.selectType == 3 then
		local tipLb=GetTTFLabelWrap("",G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	    tipLb:setAnchorPoint(ccp(0.5,0))
	    tipLb:setPosition(self.dialogWidth*0.5,self.tipH+10)
	    self.bgLayer:addChild(tipLb)
	    tipLb:setTag(22)
	end
    
    local posY=self.contentLayer:getContentSize().height - 70
	self.list={}
	local len = 0
    if self.selectTb then
      len = SizeOfTable(self.selectTb)
    end
    if len > 0 then
		for i=1,len do
			local iconSp
			if self.selectType == 1 then
				iconSp = self:showPartIcon(i)
			elseif self.selectType == 2 then
				iconSp = self:showDeviceIcon(i)
			elseif self.selectType == 3 then
				iconSp = self:showPartFIcon(i)
			end
			self.list[i]=iconSp
			if self.selectType == 3 then
                iconSp:setAnchorPoint(ccp(0,0.5))
				iconSp:setPosition(ccp(100,posY))
			else
				iconSp:setAnchorPoint(ccp(0.5,0.5))
				iconSp:setPosition(ccp(self.contentLayer:getContentSize().width*0.5,posY))
			end
			self.contentLayer:addChild(iconSp,2)
		end
		-- 检测边界
		local function checkBound(toType,isTouch)
			-- 往左(减)
			if toType==1 then
				-- 如果达到最大值，则无法左滑
				if self.showIndex > 1 then
				  return true
				end 
			else -- 往右(加)
				if self.showIndex < len then -- 第一页为最新的，则无法往右
				  return true
				end
			end
			return false
		end
		require "luascript/script/componet/pageDialog"
		local selectLayer=pageDialog:new()
		local isShowBg=false
		local isShowPageBtn=true

		local function updateBtnByPage(selectPage)
			if selectLayer then
			    if len <= 1 then
			        selectLayer:setBtnEnabled(1,false)
			        selectLayer:setBtnEnabled(2,false)
			    elseif selectPage>=len then
			        selectLayer:setBtnEnabled(2,false)
			        selectLayer:setBtnEnabled(1,true)
			    elseif selectPage<=1 then
			        selectLayer:setBtnEnabled(1,false)
			        selectLayer:setBtnEnabled(2,true)
			    else
			        selectLayer:setBtnEnabled(1,true)
			        selectLayer:setBtnEnabled(2,true)
			    end
			end
		end

		local function onPage(topage)
			self.showIndex = topage
			if self.selectType == 1 then
				self:showPartInfo()
			elseif self.selectType == 2 then
				self:showDeviceInfo()
			elseif self.selectType == 3 then
				self:showPartFInfo()
			end
			updateBtnByPage(topage)
		end
		local leftBtnPos=ccp(40,posY)
		local rightBtnPos=ccp(self.contentLayer:getContentSize().width-40,posY)
		selectLayer:create("panelItemBg.png",CCSizeMake(self.contentLayer:getContentSize().width-80,200),CCRect(20, 20, 10, 10),self.contentLayer,ccp(40,posY-120),self.layerNum,self.showIndex,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,checkBound,nil,nil,"acc_left_btn.png")
		updateBtnByPage(self.showIndex)
    end

    if self.selectType == 1 then
		self:showPartInfo()
	elseif self.selectType == 2 then
		self:showDeviceInfo()
	elseif self.selectType == 3 then
		self:showPartFInfo()
	end
	
	self:show()	
	local function closeHandler()
	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),closeHandler)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.dialogLayer:addChild(touchDialogBg)
	
	sceneGame:addChild(self.dialogLayer,layerNum)
	return self.dialogLayer
end

function planeOverLoadPageDialog:resetSlider(maxNum)
    if maxNum > 0 then
        self.slider:setMinimumValue(1)
        self.slider:setMaximumValue(maxNum)
        self.slider:setValue(maxNum)
    else
        self.slider:setMinimumValue(0)
        self.slider:setMaximumValue(0)
        self.slider:setValue(0)
    end
    if self.selectedNumLb then
        self.selectedNumLb:setString(tostring(maxNum))
    end
end
function planeOverLoadPageDialog:showPartIcon(showIndex)
	local partId = self.selectTb[showIndex]
	local partVo = planeOverLoadVoApi:getPartVoById(partId)
	local partIcon = partVo:getIcon()

	local partName = GetTTFLabelWrap(partVo:getName(),G_t5,CCSizeMake(self.dialogWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    partName:setAnchorPoint(ccp(0.5,1))
    partName:setPosition(partIcon:getContentSize().width * 0.5,-5)
    partIcon:addChild(partName)
	partName:setColor(planeOverLoadVoApi:getNameColorByIndex(partVo:getColor()))
    
    if partVo:isLock() == true then
	    local lockLb=GetTTFLabelWrap(getlocal("plane2_part_locked"),G_t13,CCSizeMake(self.dialogWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    lockLb:setAnchorPoint(ccp(0.5,1))
	    lockLb:setPosition(ccp(partIcon:getContentSize().width * 0.5,-35))
	    partIcon:addChild(lockLb)
	end

    return partIcon
end

function planeOverLoadPageDialog:showPartInfo()
	local partId = self.selectTb[self.showIndex]
	local partVo = planeOverLoadVoApi:getPartVoById(partId)
	if partVo then
		local fontSize = G_getLS(24,20)
        local attBg = tolua.cast(self.bgLayer:getChildByTag(11),"LuaCCScale9Sprite")
		if attBg then
			attBg:removeAllChildrenWithCleanup(true)		
	        local curAtt = partVo:getAddAttBase()
	        if curAtt and SizeOfTable(curAtt) > 0 then
	            local posY = attBg:getContentSize().height - 10
	            local buffKey,buffStrTb,nextBuffStrTb
	            for k,v in pairs(curAtt) do
	                buffKey = G_getBuffKeyById(k)
	                if buffKey then
	                    buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)
	                    if buffStrTb and SizeOfTable(buffStrTb) > 1 then
	                        local attLb=GetTTFLabel(buffStrTb[1],fontSize)
	                        attLb:setAnchorPoint(ccp(0,0.5))
	                        attBg:addChild(attLb)
	                        attLb:setPosition(ccp(30,posY-attLb:getContentSize().height*0.5))

							buffStrTb[2] = "+"..buffStrTb[2]
	                        local attValueLb=GetTTFLabel(buffStrTb[2],fontSize)
	                        attValueLb:setAnchorPoint(ccp(0,0.5))
	                        attValueLb:setPosition(attLb:getPositionX() + attLb:getContentSize().width + 10,attLb:getPositionY())
	                        attBg:addChild(attValueLb)	                        
	                        posY = posY - attLb:getContentSize().height - 10
	                    end
	                end
	            end
	        end
	    end
	    local partType = partVo:getType()
	    local equipPosIndex
	    if partType then
	    	equipPosIndex = tonumber(RemoveFirstChar(partType))
	    end
        if equipPosIndex then
		    local attBg2 = tolua.cast(self.bgLayer:getChildByTag(12),"LuaCCScale9Sprite")
			if attBg2 then
				attBg2:removeAllChildrenWithCleanup(true)
				local placeCfg = planeOverLoadVoApi:getPosPlaceCfgByIndex(equipPosIndex)
				if placeCfg then
					local posY = attBg2:getContentSize().height - 10
					local placeNum = partVo:getPlaceNum()
				    for i=1,SizeOfTable(placeCfg) do
		    			local placeName = GetTTFLabel(getlocal("plane2_device_type"..placeCfg[i]),fontSize)
			            if placeName:getContentSize().width > 300 then
			                placeName = GetTTFLabelWrap(getlocal("plane2_device_type"..placeCfg[i]),fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			            end
			            placeName:setAnchorPoint(ccp(0,1))
			            placeName:setPosition(60,posY)
			            attBg2:addChild(placeName)

			            local lockStr = placeNum >= i and getlocal("command_finish_tip") or getlocal("plane2_placeUnlock",{getlocal("plane2_color_"..(i+1))})
			            local unlockLb = GetTTFLabelWrap(lockStr,fontSize,CCSizeMake(attBg2:getContentSize().width-(placeName:getPositionX() + placeName:getContentSize().width+10),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		                unlockLb:setAnchorPoint(ccp(0,0.5))
		                unlockLb:setPosition(placeName:getPositionX() + placeName:getContentSize().width+10,placeName:getPositionY()-placeName:getContentSize().height*0.5)
		                attBg2:addChild(unlockLb)
		                unlockLb:setColor(placeNum >= i and G_ownedColor or G_notOwnedColor)

		                local picName,iconAlpha
			            if placeNum < i then--未解锁
			                picName = "plane_OL_place_t"..placeCfg[i].."_lock.png"
			                iconAlpha = 1
			            else
			                picName = "plane_OL_place_t"..placeCfg[i]..".png"
			                iconAlpha = 0.5
			            end

			            placeIcon = CCSprite:createWithSpriteFrameName(picName)
			            placeIcon:setOpacity(255*iconAlpha)
			            
			            placeIcon:setAnchorPoint(ccp(0,0.5))
			            placeIcon:setPosition(30,posY - placeName:getContentSize().height*0.5)

			            attBg2:addChild(placeIcon)

			            posY = posY - math.max(placeName:getContentSize().height, unlockLb:getContentSize().height) - 10
		    		end
			    end
		    end
		end
		--锁定
		local lockStr = partVo:isLock() == false and getlocal("skill_lock_btn1") or getlocal("skill_lock_btn2")
		if self.lockItem then
        	local itemLb = tolua.cast(self.lockItem:getChildByTag(102),"CCLabelTTF")
        	if itemLb then
        		itemLb:setString(lockStr)
        	end
       	end
	end
end

function planeOverLoadPageDialog:showDeviceIcon(showIndex)
	local deviceIdAndNum = self.selectTb[showIndex]
	local deviceVo = planeOverLoadVoApi:getDeviceVoById(deviceIdAndNum[1])
	local deviceIcon = deviceVo:getIcon()
		
	local deviceName = GetTTFLabelWrap(deviceVo:getName(),G_t5,CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    deviceName:setAnchorPoint(ccp(0.5,1))
    deviceName:setPosition(deviceIcon:getContentSize().width * 0.5,-5)
    deviceIcon:addChild(deviceName)
    deviceName:setColor(planeOverLoadVoApi:getNameColorByIndex(deviceVo:getColor()))
    if deviceVo:isLock() == true then
	    local lockLb=GetTTFLabelWrap(getlocal("plane2_part_locked"),G_t13,CCSizeMake(self.dialogWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    lockLb:setAnchorPoint(ccp(0.5,1))
	    lockLb:setPosition(ccp(deviceIcon:getContentSize().width * 0.5,-35))
	    deviceIcon:addChild(lockLb)
	end
    return deviceIcon
end

function planeOverLoadPageDialog:showDeviceInfo()
	local deviceIdAndNum = self.selectTb[self.showIndex]
	if deviceIdAndNum then
		local fontSize = G_getLS(24,20)
        local deviceVo = planeOverLoadVoApi:getDeviceVoById(deviceIdAndNum[1])
        if deviceVo == nil then
        	do return end
        end

		local attBg = tolua.cast(self.bgLayer:getChildByTag(11),"LuaCCScale9Sprite")
		if attBg then
			attBg:removeAllChildrenWithCleanup(true)		
	        local curAtt = deviceVo:getAddAtt()
	        if curAtt and SizeOfTable(curAtt) > 0 then
	            local posY = attBg:getContentSize().height - 10
	            local buffKey,buffStrTb,nextBuffStrTb
	            for k,v in pairs(curAtt) do
	                buffKey = G_getBuffKeyById(k)
	                if buffKey then
	                    buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)
	                    if buffStrTb and SizeOfTable(buffStrTb) > 1 then
	                        local attLb=GetTTFLabel(buffStrTb[1],fontSize)
	                        attLb:setAnchorPoint(ccp(0,0.5))
	                        attBg:addChild(attLb)
	                        attLb:setPosition(ccp(30,posY-attLb:getContentSize().height*0.5))

							buffStrTb[2] = "+"..buffStrTb[2]
	                        local attValueLb=GetTTFLabel(buffStrTb[2],fontSize)
	                        attValueLb:setAnchorPoint(ccp(0,0.5))
	                        attValueLb:setPosition(attLb:getPositionX() + attLb:getContentSize().width + 10,attLb:getPositionY())
	                        attBg:addChild(attValueLb)
	                        
	                        posY = posY - attLb:getContentSize().height - 10
	                    end
	                end
	            end
	        end
	    end
		--锁定
		local lockStr = deviceVo:isLock() == false and getlocal("skill_lock_btn1") or getlocal("skill_lock_btn2")
		if self.lockItem then
        	local itemLb = tolua.cast(self.lockItem:getChildByTag(102),"CCLabelTTF")
        	if itemLb then
        		itemLb:setString(lockStr)
        	end
       	end
	end
end

function planeOverLoadPageDialog:showPartFIcon(showIndex)
	local pfId = self.selectTb[showIndex]
	local partFIcon = planeOverLoadVoApi:getPartFragmentIcon(pfId)
	local partFVo = planeOverLoadVoApi:getPartFragmentVoById(pfId)
    if partFVo then
		local partFName = GetTTFLabelWrap(partFVo:getName(),G_t5,CCSizeMake(self.dialogWidth - 100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    partFName:setAnchorPoint(ccp(0,1))
	    partFName:setPosition(-18,-5)
	    partFIcon:addChild(partFName)
	    partFName:setColor(planeOverLoadVoApi:getNameColorByIndex(partFVo:getColor()))

	    local posX = partFIcon:getContentSize().width + 10
	    local posY = partFIcon:getContentSize().height - 10
	    local curAtt = partFVo:getPartAddAtt()
	    if curAtt and SizeOfTable(curAtt) > 0 then
	        local buffKey,buffStrTb,nextBuffStrTb
	        for k,v in pairs(curAtt) do
	            buffKey = G_getBuffKeyById(k)
	            if buffKey then
	                buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)
	                if buffStrTb and SizeOfTable(buffStrTb) > 1 then
	                    local attLb=GetTTFLabel(buffStrTb[1],G_t5)
	                    attLb:setAnchorPoint(ccp(0,0.5))
	                    partFIcon:addChild(attLb)
	                    attLb:setPosition(ccp(posX,posY-attLb:getContentSize().height*0.5))

						buffStrTb[2] = "+"..buffStrTb[2]
	                    local attValueLb=GetTTFLabel(buffStrTb[2],G_t5)
	                    attValueLb:setAnchorPoint(ccp(0,0.5))
	                    attValueLb:setPosition(posX + attLb:getContentSize().width + 10,attLb:getPositionY())
	                    partFIcon:addChild(attValueLb)
	                    
	                    posY = posY - attLb:getContentSize().height - 10
	                end
	            end
	        end
	    end

	    local ownNumLb = GetTTFLabel(getlocal("ownedGem",{partFVo:getNum()}),G_t5)
	    ownNumLb:setAnchorPoint(ccp(0,0))
	    ownNumLb:setPosition(posX,10)
	    partFIcon:addChild(ownNumLb)
    end
    return partFIcon
end

function planeOverLoadPageDialog:showPartFInfo()
	local pfId = self.selectTb[self.showIndex]
	local partFVo = planeOverLoadVoApi:getPartFragmentVoById(pfId)
	if partFVo then
		local hadNum = partFVo:getNum()
		local partId = partFVo:getComponentPartId()
		local partVo = planeOverLoadVoApi:getPartVoById(partId)
        
	    local tipLb = tolua.cast(self.bgLayer:getChildByTag(22),"CCLabelTTF")
		if tipLb then
			if partVo then
				tipLb:setVisible(true)
				tipLb:setString(getlocal("backstage30426"))
			else
				tipLb:setVisible(false)
			end
		end

		self:resetSlider(hadNum)

		local decomposMenu = tolua.cast(self.bgLayer:getChildByTag(30),"CCMenu")
		local sellDesc = tolua.cast(self.bgLayer:getChildByTag(31),"CCLabelTTF")
		local getIcon = tolua.cast(self.bgLayer:getChildByTag(32),"CCSprite")
		local getNumLb = tolua.cast(self.bgLayer:getChildByTag(33),"CCLabelTTF")
		getNumLb:setString(tostring(partFVo:getDecomposExp() * hadNum))

		local composeMenu = tolua.cast(self.bgLayer:getChildByTag(34),"CCMenu")
		local composeLb = tolua.cast(self.bgLayer:getChildByTag(35),"CCLabelTTF")

		if partVo then
			decomposMenu:setPositionX(self.dialogWidth*0.5)

			composeMenu:setPositionX(-999)
			composeLb:setVisible(false)
		else
			decomposMenu:setPositionX(self.dialogWidth * 0.5 - 140)
			
			composeMenu:setPositionX(self.dialogWidth * 0.5 + 140)
			
			local costNum = partFVo:getComposeCost()
			composeLb:setString(hadNum.."/"..costNum)
			if hadNum < costNum then
				composeLb:setColor(G_notOwnedColor)
			else
				composeLb:setColor(G_ownedColor)
			end
			composeLb:setVisible(true)
		end

		sellDesc:setPositionX(decomposMenu:getPositionX())
        getIcon:setPositionX(decomposMenu:getPositionX() - (40+getNumLb:getContentSize().width)*0.5)
        getNumLb:setPositionX(getIcon:getPositionX()+40)
	end
end

function planeOverLoadPageDialog:dispose()
	spriteController:removePlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:removeTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")
	self.selectTb=nil--可选集合
	self.showIndex=nil--当前显示index
	self.posIndex = nil
	self.placeIndex = nil
	self.selectType = nil
    self.list = nil
	self.dialogWidth=nil
	self.dialogHeight=nil
	self.tipH = nil
end
