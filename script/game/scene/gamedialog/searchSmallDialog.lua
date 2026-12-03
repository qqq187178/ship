searchSmallDialog=smallDialog:new()

function searchSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	G_ap("public/newNearSearchImage")
	self.reward={}
	nc.dialogWidth=508
	nc.dialogHeight=555
	-- self.pageCellNum=10
	self.cellHeight=120
	return nc
end

function searchSmallDialog:dispose()
	G_rp("public/newNearSearchImage")
end

function searchSmallDialog:init(layerNum,pid,callback,targetStr)
	self.layerNum=layerNum
	self.pid=pid

	local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("nnsImage_bg5.png",CCRect(168, 86, 10, 10),nilFunc)
	self.dialogLayer=CCLayer:create()
	
	local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgSize=size
	self.bgLayer=dialogBg
	self.bgLayer:setContentSize(size)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer,2);
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true);

	-- 图标
    local iconSp = CCSprite:createWithSpriteFrameName("nnsImage_sat.png")
    iconSp:setAnchorPoint(ccp(0.5,0.5))
    iconSp:setPosition(110,self.dialogHeight-50)
    dialogBg:addChild(iconSp)

	local lbSize2 = G_getLS(25,20)
	if propCfg[self.pid] then
		local nameStr=getlocal(propCfg[self.pid].name)
		local titleLb=GetTTFLabelWrap(nameStr,lbSize2,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
		titleLb:setAnchorPoint(ccp(1,0.5))
		titleLb:setPosition(ccp(self.dialogWidth-40,self.dialogHeight-32))
		dialogBg:addChild(titleLb)
	end

	local inputLable = GetTTFLabelWrap(getlocal("target_name"),G_getLS(20,18),CCSizeMake(120,0),kCCTextAlignmentRight,kCCTextAlignmentCenter)
	-- local inputLable = GetTTFLabelWrap("啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊",25,CCSizeMake(180,0),kCCTextAlignmentLeft,kCCTextAlignmentCenter)
    inputLable:setAnchorPoint(ccp(1,0.5))
    inputLable:setPosition(ccp(135,self.bgSize.height-200))
    self.bgLayer:addChild(inputLable,1)
	inputLable:setColor(ccc3(249,169,98))
    
    local function callBackTargetHandler(fn,eB,str)

    end
    local function tthandler()
    end
    local editTargetBox=LuaCCScale9Sprite:createWithSpriteFrameName("nnsImage_inputbg1.png",CCRect(150,20,5,5),tthandler)
    editTargetBox:setContentSize(CCSizeMake(339,42))
    editTargetBox:setIsSallow(false)
    editTargetBox:setTouchPriority(-(layerNum-1)*20-4)
    -- editTargetBox:setPosition(ccp(editTargetBox:getContentSize().width/2+220,self.bgSize.height-200))
	editTargetBox:setAnchorPoint(ccp(0,0.5))
    editTargetBox:setPosition(ccp(135,self.bgSize.height-200))
	
    
	if not targetStr then
    	targetStr=""
    end
    local targetBoxLabel=GetTTFLabel(targetStr,25)
    targetBoxLabel:setAnchorPoint(ccp(0,0.5))
    targetBoxLabel:setPosition(ccp(10,editTargetBox:getContentSize().height/2))
    local customEditBox=customEditBox:new()
    local length=100
    local editBox=customEditBox:init(editTargetBox,targetBoxLabel,"nnsImage_inputbg1.png",nil,-(layerNum-1)*20-4,length,callBackTargetHandler,nil,nil)
    self.bgLayer:addChild(editTargetBox,2)

    if self.pid then
		local descLbBg = G_addSp(dialogBg, ccp(self.dialogWidth/2, self.dialogHeight-350), "nnsImage_descbg2.png", {anchorCcp=ccp(0.5,0.5)})
    	local pid=(tonumber(self.pid) or tonumber(RemoveFirstChar(self.pid)))
	    local decsLb=GetTTFLabelWrap(getlocal("use_prop_"..pid.."_desc"),G_getLS(20,16),CCSizeMake(G_getW(descLbBg)-10,G_getH(descLbBg)-10),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    decsLb:setAnchorPoint(ccp(0,1))
	    decsLb:setPosition(ccp(5,G_getH(descLbBg)-5))
	    descLbBg:addChild(decsLb,1)
	end

	--确定
    local function sureHandler()
    	if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)

        local function mapRadarscanCallback()
        	self:close()
        end
        local function errorCallback()
        	if targetBoxLabel then
	        	targetBoxLabel:setString("")
	        end
	        if editBox then
				editBox:setText("")
			end
        end	
        local targetName=targetBoxLabel:getString()
	    bagVoApi:mapRadarscan(self.pid,targetName,layerNum,mapRadarscanCallback,errorCallback)
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.dialogWidth/2,50))
    sureMenu:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(sureMenu)

	--遮罩层
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close);
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(touchDialogBg,1);

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
end
