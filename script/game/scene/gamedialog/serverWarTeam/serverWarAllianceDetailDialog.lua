serverWarAllianceDetailDialog=smallDialog:new()

function serverWarAllianceDetailDialog:new(data)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=540
	self.dialogHeight=360

	self.data=data
	return nc
end

function serverWarAllianceDetailDialog:init(layerNum)
	self.isTouch=nil
	self.layerNum=layerNum
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-40,self.dialogHeight-40))
	dialogBg:addChild(self.closeBtn)
	
	local titleLb=GetTTFLabel(getlocal("playerInfo"),G_t4)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-22.5))
	dialogBg:addChild(titleLb,1)

	local serverName=""
	local name=""
	local leaderName=""
	local level=0
	local memNum=0
	local power=0
	if self.data then
		serverName=self.data.serverName or ""
		name=self.data.name or ""
		leaderName=self.data.commander or ""
		level=self.data.level or 0
		memNum=self.data.num or 0
		power=self.data.fight or 0
		power=FormatNumber(power)
	end

    local lbSize=G_getLS(20,18)
    local lbPosX=130
    local lbPosX1=self.bgSize.width-160
    local lbWidth=260
    local lbWidth1=320
    local hSpace=31
    local poxYSpace=8
    local lbTab={
        {getlocal("serverwar_server_name"),lbSize,ccp(0.5,0.5),ccp(lbPosX,self.dialogHeight-hSpace*2-poxYSpace),self.bgLayer,1,G_ColorWhite,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {serverName,lbSize,ccp(0.5,0.5),ccp(lbPosX1,self.dialogHeight-hSpace*2-poxYSpace),self.bgLayer,1,G_ColorGreen,CCSize(lbWidth1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},

        {getlocal("alliance_scene_button_info_name"),lbSize,ccp(0.5,0.5),ccp(lbPosX,self.dialogHeight-hSpace*3-poxYSpace),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {name,lbSize,ccp(0.5,0.5),ccp(lbPosX1,self.dialogHeight-hSpace*3-poxYSpace),self.bgLayer,1,G_ColorYellowPro,CCSize(lbWidth1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},

        {getlocal("alliance_role2"),lbSize,ccp(0.5,0.5),ccp(lbPosX,self.dialogHeight-hSpace*4-poxYSpace),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {leaderName,lbSize,ccp(0.5,0.5),ccp(lbPosX1,self.dialogHeight-hSpace*4-poxYSpace),self.bgLayer,1,G_ColorYellowPro,CCSize(lbWidth1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},

        {getlocal("alliance_scene_level"),lbSize,ccp(0.5,0.5),ccp(lbPosX,self.dialogHeight-hSpace*5-poxYSpace),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {"Lv. "..level,lbSize,ccp(0.5,0.5),ccp(lbPosX1,self.dialogHeight-hSpace*5-poxYSpace),self.bgLayer,1,G_ColorYellowPro,CCSize(lbWidth1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},

        {getlocal("alliance_list_scene_number"),lbSize,ccp(0.5,0.5),ccp(lbPosX,self.dialogHeight-hSpace*6-poxYSpace),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {memNum,lbSize,ccp(0.5,0.5),ccp(lbPosX1,self.dialogHeight-hSpace*6-poxYSpace),self.bgLayer,1,G_ColorYellowPro,CCSize(lbWidth1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},

        {getlocal("city_info_power"),lbSize,ccp(0.5,0.5),ccp(lbPosX,self.dialogHeight-hSpace*7-poxYSpace),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {power,lbSize,ccp(0.5,0.5),ccp(lbPosX1,self.dialogHeight-hSpace*7-poxYSpace),self.bgLayer,1,G_ColorYellowPro,CCSize(lbWidth1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
    }
    for k,v in pairs(lbTab) do
        GetAllTTFLabel(v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],v[11])
    end

	for i=1,6 do
		local lineSp = CCSprite:createWithSpriteFrameName("serverWar_logTitleBg2.png")
		lineSp:setScaleX((self.dialogWidth - 16)/lineSp:getContentSize().width)
		lineSp:setScaleY(30/lineSp:getContentSize().height)
		lineSp:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-65-hSpace*(i-1)-poxYSpace))
		self.bgLayer:addChild(lineSp,0)
		if i%2 == 0 then
			lineSp:setOpacity(100)
		end
	end

	local confirmItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",close,2,getlocal("confirm"),25)
	confirmItem:setScale(0.9)
	local confirmBtn=CCMenu:createWithItem(confirmItem)
	confirmBtn:setPosition(ccp(self.dialogWidth/2,60))
	confirmBtn:setTouchPriority(-(layerNum-1)*20-2)
	self.bgLayer:addChild(confirmBtn)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end