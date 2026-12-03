acEquipSearchAwardSmallDialog=smallDialog:new()

function acEquipSearchAwardSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.cellHight=600
	self.spSize=100
	return nc
end

-- isXiushi:是否有顶部的修饰
function acEquipSearchAwardSmallDialog:init(isTouch,isuseami,layerNum,titleStr,bgSrc,dialogSize,bgRect,reward,isXiushi,btnStr,confirmCallback,hideDescLb)
	local strHeight2 = 25
	if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strHeight2 =40
    end
	self.layerNum=layerNum
	self.reward=reward or {}

	self.dialogWidth=500
	self.dialogHeight=550
	self.isTouch=istouch
    self.isUseAmi=isuseami
    if bgSrc==nil then
    	bgSrc="TankInforPanel.png"
    end
    if dialogSize==nil then
    	dialogSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    end
    if bgRect then
    	bgRect=CCRect(130, 50, 1, 1)
    end
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,bgRect,nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)
	-- self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	

	-- title
	local titleLb=GetTTFLabelWrap(titleStr,30,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,1))
	titleLb:setColor(G_ColorYellowPro)
	titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-strHeight2))
	self.bgLayer:addChild(titleLb,1)

	local descLab=GetTTFLabelWrap(getlocal("activity_EquipSearch_bigReward_desc"),25,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLab:setAnchorPoint(ccp(0.5,1))
	descLab:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-strHeight2-45))
	self.bgLayer:addChild(descLab,1)

	local function nilFunc()
	end
	local descBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(50, 50, 1, 1),nilFunc)
	descBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgLayer:getContentSize().height-240))
	descBg:setPosition(ccp(15,115))
	descBg:setAnchorPoint(ccp(0,0))
	self.bgLayer:addChild(descBg)

	if hideDescLb then
		descLab:setVisible(false)
	end

	--物品列表
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,self.bgLayer:getContentSize().height-260),nil) 
    self.tv:setPosition(ccp(10,125))
    self.tv:setMaxDisToBottomOrTop(100)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv,1)

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(640,120)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,descLab:getPositionY()-descLab:getContentSize().height-10))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,120)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,0))
	dialogBg:addChild(bottomBg)


	 --确定
    local function sureHandler()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
		if(confirmCallback)then
			confirmCallback()
		end
        self:close()
    end
    local str
    if(btnStr)then
    	str=btnStr
    else
    	str=getlocal("confirm")
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,str,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5,65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)

    local function nilFunc()
	end
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:show()


	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function acEquipSearchAwardSmallDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
	    local awardPool=acEquipSearchVoApi:getEquipSearchPool() or {}
	    local row=math.ceil(SizeOfTable(awardPool)/5)
	    for k,v in pairs(awardPool) do
	        local px=20+self.spSize/2+((k-1)%5)*110
	        local space=135
	        local py=self.cellHight-(math.ceil(k/5)-1)*space-self.spSize/2-23
	        local function touch()
	        	if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		            if G_checkClickEnable()==false then
		                do
		                    return
		                end
		            else
		                base.setWaitTime=G_getCurDeviceMillTime()
		            end
		            PlayEffect(audioCfg.mouseClick)

		            local content=acEquipSearchVoApi:formatContent(k)
		            if content and SizeOfTable(content)>0 then
		                smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_equipSearch_reward_include"),content,true,true,self.layerNum+1,nil,nil,nil,true)
		            end
		        end

	        end
	        if v.aid then
	            local icon
	            print("v.aid: ",v.aid,"itemType: ",v.type)
	            local aid=v.aid
	            local itemType=v.type
	          	local iconBg
	          	local iconsg
	          	local isShowSui=false
	            local eType=string.sub(aid,1,1)
	            if eType=="a" then
	                icon=accessoryVoApi:getAccessoryIcon(aid,80,100,touch)
	            elseif eType=="f" then
	                icon=accessoryVoApi:getFragmentIcon(aid,80,100,touch)
	            elseif eType=="p" then
	                local pic
                    if itemType and itemType=="p" then
                        pic=propCfg[aid].icon 
                        iconBg=LuaCCSprite:createWithSpriteFrameName(propCfg[aid].iconbg,touch)
                        if propCfg[aid].composeGetProp~=nil then
                        	isShowSui=true
                        end
                        iconsg=propCfg[aid].iconsg
                    else
                        pic=accessoryCfg.propCfg[aid].icon 
                    end
                    icon=LuaCCSprite:createWithSpriteFrameName(pic,touch)
	            end
	            if icon then
	            	if iconBg then
	            		iconBg:setAnchorPoint(ccp(0.5,0.5))
		                local scale=self.spSize/iconBg:getContentSize().width
		                iconBg:setScale(scale)
		                iconBg:setPosition(ccp(px,py))
		                cell:addChild(iconBg,19)
	            	end
	            	if isShowSui==true then
                        local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
                        fragmentSp:setAnchorPoint(ccp(0,1))
                        fragmentSp:setScale(0.6)
                        fragmentSp:setPosition(ccp(5,icon:getContentSize().height-5))
                        icon:addChild(fragmentSp)
                    end
                    if iconsg ~= nil then
	                    local addSp = CCSprite:createWithSpriteFrameName(iconsg)
	                    if addSp then
	                        addSp:setAnchorPoint(ccp(0.5,0.5))
	                        addSp:setPosition(getCenterPoint(icon))
	                        icon:addChild(addSp)
	                    end
	                end

	                icon:setAnchorPoint(ccp(0.5,0.5))
	                local scale=self.spSize/icon:getContentSize().width
	                icon:setScale(scale)
	                icon:setPosition(ccp(px,py))
	                icon:setTouchPriority(-(self.layerNum-1)*20-4)
	                cell:addChild(icon,20)

	                local fangdajinSp=CCSprite:createWithSpriteFrameName("datebaseShow2.png")
	                fangdajinSp:setAnchorPoint(ccp(1,0))
	                fangdajinSp:setPosition(icon:getContentSize().width-5,5)
	                icon:addChild(fangdajinSp,2)
	            end
	        end
	    end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acEquipSearchAwardSmallDialog:dispose()
	self.id = nil
	self.checkSp = nil
	self.item = nil
end