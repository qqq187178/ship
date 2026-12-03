--在区域战向军团成员发送命令的面板
localWarCityOrderSmallDialog=newSmallDialog:new()

--param cityID: 城市ID, a1到a11
function localWarCityOrderSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.explodeArr={}
	return nc
end

function localWarCityOrderSmallDialog:initOtherParams(params)
    if params then
        if params.cityID then
            self.cityID = params.cityID
			self.data=localWarFightVoApi:getCity(self.cityID)
        end
    end
end

function localWarCityOrderSmallDialog:disposeOther()
    
end

function localWarCityOrderSmallDialog:initContent()
	self.isTouch=nil
	self.layerNum=layerNum
	self.curOrder=1
	self:initContent()
	local function eventListener(event,data)
		self:dealEvent(event,data)
	end
	self.eventListener=eventListener
	eventDispatcher:addEventListener("localWar.battle",eventListener)
	return self.dialogLayer
end

function localWarCityOrderSmallDialog:initContent()
	self.curOrder=1
	local bannerSp=G_addSp(self.contentBg, ccp(self.conW*0.5, self.conH), "localWarNew_landInfoBkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
	local cityIcon=G_addSp(bannerSp, ccp(100,G_getH(bannerSp)*0.5), self.data.cfg.icon, {anchorCcp=ccp(0.5,0.5), childNum=1})
	if(self.data.cfg.pos[1]>localWarMapScene.mapSize.width/2)then
		cityIcon:setFlipX(true)
	end
	cityIcon:setScale(120/cityIcon:getContentSize().height)

	local lbBkg=G_addSp(bannerSp, ccp(160+112+50, 120), "allianceWarNew_infoBg2_lbBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
	lbBkg:setFlipX(true)
	G_addLb(bannerSp, ccp(160+66, 120), getlocal("local_war_cityName_"..self.data.id), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

	local cityStatuStr = ""
	local fColor = nil
	if(self.data.allianceID==0)then
		cityStatuStr = getlocal("state")..": "..getlocal("local_war_cityStatus2")
	else
		local attackers=localWarFightVoApi:getAttackersInCity(self.data.id)
		if(#attackers>0)then
			cityStatuStr = getlocal("state")..": "..getlocal("local_war_cityStatus1")
			fColor = G_ColorRed
		else
			cityStatuStr = getlocal("state")..": "..getlocal("local_war_cityStatus3")
		end
	end
	G_addLb(bannerSp, ccp(160+66, 80), cityStatuStr, G_getLS(20,16), {anchorCcp=ccp(0,0.5), fColor=fColor})

	local posY = G_getPy(bannerSp)-G_getH(bannerSp) - 20
	local function onCheck(object,name,tag)
		local orderIndex=math.floor(tag/100)
		if(orderIndex~=self.curOrder)then
			local curCheckBox1=tolua.cast(self.bgLayer:getChildByTag(self.curOrder*100 + 1),"CCSprite")
			curCheckBox1:setPositionX(999333)
			curCheckBox1:setVisible(false)
			local curCheckBox2=tolua.cast(self.bgLayer:getChildByTag(self.curOrder*100 + 2),"CCSprite")
			curCheckBox2:setPositionX(40)
			curCheckBox2:setVisible(true)
			local newCheckBox1=tolua.cast(self.bgLayer:getChildByTag(orderIndex*100 + 1),"CCSprite")
			newCheckBox1:setPositionX(40)
			newCheckBox1:setVisible(true)
			local newCheckBox2=tolua.cast(self.bgLayer:getChildByTag(orderIndex*100 + 2),"CCSprite")
			newCheckBox2:setPositionX(999333)
			newCheckBox2:setVisible(false)
			self.curOrder=orderIndex
		end
	end
	local function nilFunc()
	end
	for i=1,4 do
		local lb=GetTTFLabelWrap(getlocal("local_war_order"..i),G_t5,CCSizeMake(self.dialogWidth - 100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		lb:setAnchorPoint(ccp(0,1))
		lb:setPosition(ccp(80,posY))
		self.bgLayer:addChild(lb)

		local checkBox1=LuaCCSprite:createWithSpriteFrameName("localWarNew_selectBox.png",nilFunc)
		checkBox1:setTag(i*100 + 1)
		checkBox1:setTouchPriority(-(self.layerNum-1)*20-4)
		self.bgLayer:addChild(checkBox1)
		local checkBox2=LuaCCSprite:createWithSpriteFrameName("localWarNew_selectBoxBkg.png",onCheck)
		checkBox2:setTag(i*100 + 2)
		checkBox2:setTouchPriority(-(self.layerNum-1)*20-4)
		self.bgLayer:addChild(checkBox2)
		local lbHeight=lb:getContentSize().height
		if(i==1)then
			checkBox1:setPosition(ccp(40,posY - lbHeight/2))
			checkBox2:setPosition(ccp(999333,posY - lbHeight/2))
			checkBox2:setVisible(false)
		else
			checkBox1:setPosition(ccp(999333,posY - lbHeight/2))
			checkBox1:setVisible(false)
			checkBox2:setPosition(ccp(40,posY - lbHeight/2))
		end
		local height=math.max(checkBox1:getContentSize().height,lbHeight)
		posY = posY - height - 10
	end
	local function onCancel()
		self:close()
	end
	local cancelItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onCancel,1,getlocal("cancel"),20)
	local cancelBtn=CCMenu:createWithItem(cancelItem)
	cancelBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	cancelBtn:setPosition(ccp(self.conW-150,60))
	self.bgLayer:addChild(cancelBtn)
	local function onConfirm()
		if(localWarFightVoApi:checkBaseBlock())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4202"),30)
			do return end
		end
		local function callback()
			self:close()
		end
		localWarFightVoApi:sendOrder(self.data.id,self.curOrder,callback)
	end
	local okItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onConfirm,1,getlocal("confirm"),20)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	okBtn:setPosition(ccp(150,60))
	self.bgLayer:addChild(okBtn)
end

function localWarCityOrderSmallDialog:dealEvent(event,data)
	if(data.type=="over")then
		self:close()
	end
end

function localWarCityOrderSmallDialog:dispose()
	eventDispatcher:removeEventListener("localWar.battle",self.eventListener)
end