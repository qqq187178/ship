-- 大国重器 （版本3 齐鲁号航母）
acStormRocketV3Dialog=commonDialog:new()
function acStormRocketV3Dialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.partTb={}
	self.effectTb={}
	self.playingEffect=nil
	self.tagOffset=518
	self.cellHeight=nil

	return nc
end

function acStormRocketV3Dialog:initTableView()

	if self.panelLineBg then
		-- self.panelLineBg:setOpacity(0)
	end

	self:initShenHe()
	self:initData()
	self:initUp()

end

function acStormRocketV3Dialog:initData()
	local numTb=acStormRocketVoApi:getNumTb()
	local function onClickIcon(object,fn,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		if(tag)then
			self:buyFragment(tag-self.tagOffset)
		end
	end
	for i=1,acStormRocketVoApi.partNum do
		local data={}
		data.pic=LuaCCSprite:createWithSpriteFrameName("a"..acStormRocketVoApi:getComposeTankID().."_p"..i..".png",onClickIcon)
		data.pic:setTag(self.tagOffset+i)
		data.pic:setTouchPriority(-(self.layerNum-1)*20-4)
		data.num=numTb[i]
		data.numLb=GetTTFLabel("x"..data.num,20)
		data.id=i
		self.partTb[i]=data
	end
	local criticalPercent=acStormRocketVoApi:getCriticalPercent()
	self.effectTb={}
	for i=1,criticalPercent do
		self.effectTb[i]={}
		for j=1,acStormRocketVoApi.partNum do
			local sp=CCSprite:createWithSpriteFrameName("AperturePhoto.png")
			local spContent=CCSprite:createWithSpriteFrameName("a"..acStormRocketVoApi:getComposeTankID().."_p"..j..".png")
			spContent:setPosition(getCenterPoint(sp))
			spContent:setScale(0.8)
			sp:addChild(spContent)
			sp:setVisible(false)
			sp:setPosition(ccp(999333,0))
			self.bgLayer:addChild(sp,4)
			self.effectTb[i][j]=sp
		end
	end
end

function acStormRocketV3Dialog:getShipName()
	local nameStr = ""
	local version = acStormRocketVoApi:getVersion()
	nameStr = getlocal("sample_ship_name_i2")
	if version>1 then
		nameStr = getlocal("sample_ship_name_i2_v"..version)
	end
	return nameStr
end

function acStormRocketV3Dialog:initUp()

	local function showInfo()
		PlayEffect(audioCfg.mouseClick)
		local tabColor ={}
		local td=smallDialog:new()
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,{},nil,nil,true)
		sceneGame:addChild(dialog,self.layerNum+1)
	end
	local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
	infoItem:setAnchorPoint(ccp(1,1))
	infoItem:setPosition(G_VisibleSizeWidth-10,G_VisibleSizeHeight-105)
	local infoBtn = CCMenu:createWithItem(infoItem)
	infoBtn:setPosition(0,0)
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(infoBtn,3)

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topContentBg =CCSprite:create("public/acStormrocket_v3_girl.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topContentBg:setAnchorPoint(ccp(0.5,1))
    topContentBg:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight-90)
    self.bgLayer:addChild(topContentBg,1)

    local desTv, desLabel = G_LabelTableView(CCSizeMake(320,105),self.descStr,G_getLS(20,16),kCCTextAlignmentLeft)
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setPosition(ccp(225,35))
    topContentBg:addChild(desTv,1)
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(50)

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local btnBg =CCSprite:create("public/acStormrocket_v3_boxCell.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    btnBg:setAnchorPoint(ccp(0.5,1))
    btnBg:setPosition(topContentBg:getPositionX(), topContentBg:getPositionY()-topContentBg:getContentSize().height-5)
    self.bgLayer:addChild(btnBg,1)

    self.btnBgHeight = btnBg:getContentSize().height

    self.boxImgX = btnBg:getPositionX()-165
	self.boxImgY = btnBg:getPositionY()-115

	local function onClickOnce()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		self:play(1)
	end
	local onceItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",onClickOnce,nil,self.btnLab1,G_getLS(24,18))
	onceItem:setAnchorPoint(ccp(1,1))
	onceItem:setPosition(btnBg:getContentSize().width-30,self.btnBgHeight-45)
	onceItem:setScale(0.85)

	local iconGold1=CCSprite:createWithSpriteFrameName("IconGold.png")
	iconGold1:setAnchorPoint(ccp(1,0))
	iconGold1:setPosition(onceItem:getPositionX()-onceItem:getContentSize().width*onceItem:getScale()/2-20,onceItem:getPositionY()+1)
	btnBg:addChild(iconGold1)

	local price1
	local priceFontSize = 23
	if(acStormRocketVoApi:hasFreeTime())then
		price1=getlocal("daily_lotto_tip_2")
		priceFontSize = G_getLS(23,18)
	else
		price1=acStormRocketVoApi:getSingleCost()
	end
	self.price1Lb=GetTTFLabelWrap(price1,priceFontSize,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	self.price1Lb:setAnchorPoint(ccp(0,0.5))
	self.price1Lb:setPosition(iconGold1:getPositionX()+5,iconGold1:getPositionY()+iconGold1:getContentSize().height/2)
	btnBg:addChild(self.price1Lb)

	local function onClickTen()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		self:play(2)
	end
	local tenItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",onClickTen,nil,self.btnLab2,G_getLS(24,18))
	tenItem:setAnchorPoint(ccp(1,1))
	tenItem:setPosition(onceItem:getPositionX(),onceItem:getPositionY()-onceItem:getContentSize().height*onceItem:getScale()-45)
	tenItem:setScale(0.85)

	local iconGold2=CCSprite:createWithSpriteFrameName("IconGold.png")
	iconGold2:setAnchorPoint(ccp(1,0))
	iconGold2:setPosition(tenItem:getPositionX()-tenItem:getContentSize().width*tenItem:getScale()/2-20,tenItem:getPositionY()+1)
	btnBg:addChild(iconGold2)

	local price2Lb=GetTTFLabelWrap(acStormRocketVoApi:getTuhaoCost(),23,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	price2Lb:setAnchorPoint(ccp(0,0.5))
	price2Lb:setPosition(iconGold2:getPositionX()+5,iconGold2:getPositionY()+iconGold2:getContentSize().height/2)
	btnBg:addChild(price2Lb)

	local lotteryBtn = CCMenu:createWithItem(tenItem)
	lotteryBtn:addChild(onceItem)
	lotteryBtn:setPosition(0,0)
	lotteryBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	btnBg:addChild(lotteryBtn)

	self.shenHedescLb=GetTTFLabelWrap(self.shenheLb,G_getLS(20,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.shenHedescLb:setAnchorPoint(ccp(0,1))
    self.shenHedescLb:setPosition(10,btnBg:getContentSize().height-10)
    self.shenHedescLb:setColor(G_orangeBtnColor)
    btnBg:addChild(self.shenHedescLb)

    local panelBgHeight=btnBg:getPositionY()-btnBg:getContentSize().height
	self.panelLineBg:setAnchorPoint(ccp(0,0))
	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-10,panelBgHeight))
	self.panelLineBg:setPosition(5,0)
	self.composeLb=GetTTFLabelWrap(getlocal("activity_stormrocket_compose",{acStormRocketVoApi:getComposeNum(),self:getShipName()}),G_getLS(23,18),CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	self.composeLb:setAnchorPoint(ccp(0,1))
	self.composeLb:setPosition(10,panelBgHeight-15)
	self.composeLb:setColor(G_ColorYellowPro)
	self.panelLineBg:addChild(self.composeLb,2)
	self.panelLineBg:setOpacity(0)

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local btnBg =CCSprite:create("public/acStormrocket_v3_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    btnBg:setAnchorPoint(ccp(0.5,0))
    btnBg:setPosition(self.panelLineBg:getContentSize().width/2,0)
    self.panelLineBg:addChild(btnBg,1)

	local iconWidth = G_is5x(140,100) 
	local startX = G_is5x(90,185)+iconWidth
	local posXTb = G_getIconSequencePosx(2,iconWidth+3,self.panelLineBg:getContentSize().width/2,3)
	local startY = G_is5x(panelBgHeight-140,panelBgHeight-110) 
	for k,v in pairs(self.partTb) do
		local scale=iconWidth/v.pic:getContentSize().width
		v.pic:setScale(scale)
		if(v.num<=0)then
			v.pic:setColor(G_ColorGray)
		else
			v.pic:setColor(G_ColorWhite)
		end
		v.pic:setAnchorPoint(ccp(0.5,0.5))
		v.pic:setPosition(posXTb[(k-1)%3+1],startY-math.floor((v.id-1)/3)*(iconWidth+3))
		v.numLb:setAnchorPoint(ccp(1,0))
		v.numLb:setPosition(iconWidth/scale-5,5)
		v.pic:addChild(v.numLb)
		self.panelLineBg:addChild(v.pic,2)
	end

	local function onClickDetail()
		require "luascript/script/componet/tankInfoDialog"
        tankInfoDialog:create(self.bgLayer,acStormRocketVoApi:getComposeTankID(),self.layerNum+1)
	end
	local detailItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",onClickDetail,nil,getlocal("playerInfo"),25)
	detailItem:setAnchorPoint(ccp(1,0))
	detailItem:setPosition((G_VisibleSizeWidth-40)/2-30,G_is5x(40,5))

	local function onClickCompose()
		self:compose()
	end
	self.composeItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",onClickCompose,nil,getlocal("compose"),25)
	self.composeItem:setAnchorPoint(ccp(0,0))
	self.composeItem:setPosition((G_VisibleSizeWidth-40)/2+30,G_is5x(40,5))
	if(acStormRocketVoApi:getComposeNum()<=0)then
		self.composeItem:setEnabled(false)
	else
		self.composeItem:setEnabled(true)
	end
	local composeBtn=CCMenu:createWithItem(self.composeItem)
	composeBtn:addChild(detailItem)
	composeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	composeBtn:setAnchorPoint(ccp(0,0))
	composeBtn:setPosition(0,0)
	self.panelLineBg:addChild(composeBtn,2)
end

function acStormRocketV3Dialog:buyFragment(id)
	if(self.partTb[id].num<=0)then
		if(playerVoApi:getGems()<acStormRocketVoApi.buyGemCost)then
			self:gemNotEnough(acStormRocketVoApi.buyGemCost)
			do return end
		end
		local function realBuyFragment()
			local function callback()
				self:refresh()
			end
			acStormRocketVoApi:buyFragment(id,callback)
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realBuyFragment,getlocal("dialog_title_prompt"),getlocal("activity_stormrocket_buyFragment",{acStormRocketVoApi.buyGemCost,acStormRocketVoApi.buyPartNum}),nil,self.layerNum+1)
	end
end

function acStormRocketV3Dialog:play(type)
	if(self.playingEffect)then
		do return end
	end
	local paramType
	if(type==1)then
		if(acStormRocketVoApi:hasFreeTime())then
			paramType=0
		else
			if(playerVoApi:getGems()<acStormRocketVoApi:getSingleCost())then
				self:gemNotEnough(acStormRocketVoApi:getSingleCost())
				do return end
			end
			paramType=1
		end
	else
		if(playerVoApi:getGems()<acStormRocketVoApi:getTuhaoCost())then
			self:gemNotEnough(acStormRocketVoApi:getTuhaoCost())
			do return end
		end
		paramType=type
	end
	local function callback(isCritical,reward)
		self:showPlayEffect(isCritical,reward)
	end
	self.playingEffect=true
	acStormRocketVoApi:play(paramType,callback)
end

function acStormRocketV3Dialog:showPlayEffect(isCritical,reward)
	local function endFunc()
		self.playingEffect=false
		self:refresh()
	end
	if(reward==nil)then
		endFunc()
		do return end
	end
	local size1=100
	local bgX,bgY=self.panelLineBg:getPosition()
	self.effectNum=0
	local endIndex
	if(isCritical)then
		endIndex=#self.effectTb
	else
		endIndex=1
	end
	for i=1,endIndex do
		for k,v in pairs(reward) do
			self.effectNum=self.effectNum+1
			local id=tonumber(string.sub(k,5))
			local sp=self.effectTb[i][id]
			sp:setScale(30/sp:getContentSize().height)
			sp:setPosition(ccp(self.boxImgX,self.boxImgY))
			sp:setVisible(true)
			local acArr=CCArray:create()
			if(i>1)then
				local delay0=CCDelayTime:create(0.4*(i-1))
				acArr:addObject(delay0)
			end
			local scaleTo1=CCScaleTo:create(0.2,size1*1.1/sp:getContentSize().height)
			local scaleTo2=CCScaleTo:create(0.1,size1/sp:getContentSize().height)
			local delay=CCDelayTime:create(0.3)
			local moveTo=CCMoveTo:create(0.5,ccp(bgX+self.partTb[id].pic:getPositionX(),bgY+self.partTb[id].pic:getPositionY()))
			local function playEnd()
				sp:setPosition(ccp(999333,0))
				self.effectNum=self.effectNum-1
				if(self.effectNum<=0)then
					endFunc()
				end
			end
			local callFunc=CCCallFunc:create(playEnd)
			acArr:addObject(scaleTo1)
			acArr:addObject(scaleTo2)
			acArr:addObject(delay)
			acArr:addObject(moveTo)
			acArr:addObject(callFunc)
			local seq=CCSequence:create(acArr)
			sp:runAction(seq)
		end
	end
end

function acStormRocketV3Dialog:compose()
	for k,v in pairs(self.partTb) do
		if(v.num<=0)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage404"),30)
			do return end
		end
	end
	local function callback()
		local nameData={key=tankCfg[acStormRocketVoApi:getComposeTankID()].name,param={}}
		local message={key="chatSystemMessage6",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),nameData}}
		chatVoApi:sendSystemMessage(message)
		eventDispatcher:dispatchEvent("tank.showToWarehouse")--得到新船进入码头/地库时，码头/地库播放动画
		self:refresh()
	end
	acStormRocketVoApi:compose(callback)
end

function acStormRocketV3Dialog:refresh()
	local price1
	if(acStormRocketVoApi:hasFreeTime())then
		price1=getlocal("daily_lotto_tip_2")
	else
		price1=acStormRocketVoApi:getSingleCost()
	end
	self.price1Lb:setString(price1)
	self.composeLb:setString(getlocal("activity_stormrocket_compose",{acStormRocketVoApi:getComposeNum(),self:getShipName()}))
	if(acStormRocketVoApi:getComposeNum()<=0)then
		self.composeItem:setEnabled(false)
	else
		self.composeItem:setEnabled(true)
	end


	local numTb=acStormRocketVoApi:getNumTb()
	for i=1,acStormRocketVoApi.partNum do
		self.partTb[i].num=numTb[i]
	end

	for k,v in pairs(self.partTb) do
		if(v.num<=0)then
			v.pic:setColor(G_ColorGray)
		else
			v.pic:setColor(G_ColorWhite)
		end
		v.numLb:setString("x"..v.num)
	end
end

function acStormRocketV3Dialog:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acStormRocketVoApi.voName)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_active_stormrocket_shenHeDesc",{reward.name})
        -- local cost=acJunshijiangtanVoApi:getOneCost(self.flag)
        self.tabStr = {"\n",getlocal("sh_activity_stormrocket_info5"),"\n",getlocal("sh_activity_stormrocket_info4"),"\n",getlocal("sh_activity_stormrocket_info3",{self:getShipName()}),"\n",getlocal("sh_activity_stormrocket_info2",{self:getShipName()}),"\n",getlocal("sh_activity_stormrocket_info1",{reward.name}),"\n"}
        self.descStr=getlocal("sh_activity_stormrocket_desc",{reward.name,self:getShipName()})
    else
        self.btnLab1=getlocal("active_lottery_btn1")
        self.btnLab2=getlocal("active_lottery_btn2")
        self.shenheLb=""
        self.tabStr = {"\n",getlocal("activity_stormrocket_info4"),"\n",getlocal("activity_stormrocket_info3",{self:getShipName()}),"\n",getlocal("activity_stormrocket_info2",{self:getShipName()}),"\n",getlocal("activity_stormrocket_info1"),"\n"}
        self.descStr=getlocal("activity_stormrocket_desc",{self:getShipName()})
    end

    local ssx=G_VisibleSizeWidth-40
    local ssy=G_VisibleSizeHeight-235
    local lbTb={self.btnLab1,self.btnLab2}
    
    G_addHistoryBtn2(8,self.bgLayer,self.layerNum,ssx,ssy,lbTb,"adj_icon_record.png","")
end

function acStormRocketV3Dialog:gemNotEnough(needGems)
	local function buyGems()
        vipVoApi:showRechargeDialog(self.layerNum+1)
		self:close()
	end
	local num=needGems-playerVoApi:getGems()
	local sd=smallDialog:new()
	sd:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{needGems,playerVoApi:getGems(),num}),nil,self.layerNum+1)
end

function acStormRocketV3Dialog:dispose()
	self.cellHeight=nil
	self.composeItem=nil
	self.playingEffect=nil
	self.effectTb=nil
	self.price1Lb=nil
	self.partTb=nil
end
