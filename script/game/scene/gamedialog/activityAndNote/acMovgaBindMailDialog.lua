acMovgaBindMailDialog=smallDialog:new()

function acMovgaBindMailDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

-- isXiushi:是否有顶部的修饰
function acMovgaBindMailDialog:init(reward,parent)
	self.layerNum=3
	self.reward=reward or {}

	self.parent=parent
	self.isTouch=true
    self.isUseAmi=true
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(600,600)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local function close()
        PlayEffect(audioCfg.mouseClick)    
        self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    closeBtn:setPosition(ccp(dialogBg:getContentSize().width-closeBtnItem:getContentSize().width,dialogBg:getContentSize().height-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)
	
	local titleLb=GetTTFLabelWrap(getlocal("movgaBindEmail_title"),28,CCSizeMake(G_VisibleSizeWidth-180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setColor(G_ColorYellowPro)
	titleLb:setPosition(ccp(self.bgLayer:getContentSize().width*0.4,self.bgLayer:getContentSize().height-50))
	self.bgLayer:addChild(titleLb)

	local dLable=GetTTFLabelWrap(getlocal("movgaBindEmail_desc"),20,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	dLable:setAnchorPoint(ccp(0.5,0.5))
	dLable:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-160))
	dialogBg:addChild(dLable)

	local spriteShapeDialog = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
	spriteShapeDialog:setAnchorPoint(ccp(0.5,0))
	spriteShapeDialog:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,230))
	spriteShapeDialog:setPosition(self.bgLayer:getContentSize().width*0.5,130)
	dialogBg:addChild(spriteShapeDialog)
	spriteShapeDialog:setOpacity(120)

	local titleLb2=GetTTFLabelWrap(getlocal("movgaBindEmail_title2"),20,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb2:setAnchorPoint(ccp(0.5,1))
	titleLb2:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,330))
	self.bgLayer:addChild(titleLb2)
	titleLb2:setColor(ccc3(101,227,254))

	local iconW=100
	local sx=self.bgSize.width*0.5-SizeOfTable(reward)*iconW*0.5
    for k,v in pairs(reward) do
		local icon,scale = G_getItemIcon(v,iconW-20,true,self.layerNum+1)
		icon:setTouchPriority(-(self.layerNum-1)*20-3)
		self.bgLayer:addChild(icon)
		icon:setAnchorPoint(ccp(0,0.5))
		icon:setPosition(sx+iconW*(k-1), 210)

		local numLabel=GetTTFLabelWrap("x"..v.num,25,CCSizeMake(90,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
		numLabel:setAnchorPoint(ccp(1,0))
		numLabel:setPosition(icon:getContentSize().width-10,-5)
		icon:addChild(numLabel,1)
		numLabel:setScale(1/scale)
    end

    --确定
    local isBind=G_movgaIsUserBindEmail()
    local function sureHandler()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
		
		if isBind==false then
	    	G_bindEmail()
	    	self:close()
	    else
	    	local function getRawardCallback(fn,data)
		        local ret,sData = base:checkServerData(data)
		        if ret==true then
		        	local report = sData.data.reward
					local awardTb = FormatItem(report)
                    for k,v in pairs(awardTb) do
                        if v.type=="u" and (v.key=="gem" or v.key=="gems") then
                            
                        else
                            G_addPlayerAward(v.type,v.key,v.id,v.num,true)
                        end
                    end
                    G_showRewardTip(awardTb,true)

                    if self.parent.resetBtn then
                    	self.parent:resetBtn()
                    end
                    self:close()
		        end
		    end
		    socketHelper:movga_drawBindEmailAward(getRawardCallback)
	    end
    end
    local btnstr=""
    local btnFun=nil
    if isBind==false then
    	btnstr=getlocal("movgaBindEmail_bnt2")
    else
    	btnstr=getlocal("movgaBindEmail_btn3")
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,btnstr,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5,65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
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

function acMovgaBindMailDialog:dispose()
	self.id = nil
	self.checkSp = nil
	self.item = nil
end
