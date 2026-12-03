platWarDialogSubTab32={}

function platWarDialogSubTab32:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.parent=nil

	self.cellHeght=180
	self.hSpace=50
	self.maskSp=nil
	self.descLb=nil
	
    return nc
end

function platWarDialogSubTab32:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.parent=parent
	self:initDesc()
	self:initTableView()
    return self.bgLayer
end

function platWarDialogSubTab32:initDesc()
	local str=getlocal("platWar_shop_desc2")
	local descLb=GetTTFLabelWrap(str,G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	descLb:setAnchorPoint(ccp(0,0.5))
	descLb:setPosition(ccp(20,G_VisibleSizeHeight-200-self.hSpace-20))
	descLb:setColor(G_ColorYellowPro)
	self.bgLayer:addChild(descLb)

	local function showInfo()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		PlayEffect(audioCfg.mouseClick)
		local tabStr={"\n",getlocal("platWar_shop_info4"),"\n",getlocal("platWar_shop_info3",{platWarVoApi:getPlatWarCfg("shoppingtime")}),"\n",getlocal("platWar_shop_info2"),"\n",getlocal("platWar_shop_info1"),"\n"}
		local td=smallDialog:new()
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
		sceneGame:addChild(dialog,self.layerNum+1)
	end
	local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
	infoItem:setPosition(G_VisibleSizeWidth-45,G_VisibleSizeHeight-200-self.hSpace)
	infoItem:setScale(0.9)
	local infoBtn = CCMenu:createWithItem(infoItem)
	infoBtn:setPosition(0,0)
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(infoBtn)	

	local function tmpFunc()
    end
    self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
    self.maskSp:setOpacity(255)
    local size=CCSizeMake(G_VisibleSizeWidth,self.bgLayer:getContentSize().height-250-self.hSpace-10)
    self.maskSp:setContentSize(size)
    self.maskSp:setAnchorPoint(ccp(0,0))
    self.maskSp:setPosition(ccp(0,10))
    self.maskSp:setIsSallow(true)
    self.maskSp:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.maskSp,3)

	self.descLb=GetTTFLabelWrap(getlocal("platWar_shop_desc2"),24,CCSizeMake(self.maskSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	self.descLb:setAnchorPoint(ccp(0.5,0.5))
	self.descLb:setPosition(getCenterPoint(self.maskSp))
	self.descLb:setColor(G_ColorRed)
	self.maskSp:addChild(self.descLb,1)

	local status=platWarVoApi:getShopShowStatus()
	if status<=0 then
		self.maskSp:setPosition(ccp(0,10))
		self.descLb:setString(getlocal("world_war_shop_open_1"))
	else
		if status==2 then
			self.maskSp:setPosition(ccp(10000,0))
		else
			self.maskSp:setPosition(ccp(0,10))
			self.descLb:setString(getlocal("platWar_shop_desc2"))
		end
	end
end

function platWarDialogSubTab32:initTableView()

	self.cellWidth = G_VisibleSizeWidth
	self.rareList = platWarVoApi:getRareList()
	self.tvNum = SizeOfTable(self.rareList)

	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-250-self.hSpace-15),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(0,15)
	self.tv:setMaxDisToBottomOrTop(80)
	self.bgLayer:addChild(self.tv)
end

function platWarDialogSubTab32:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(self.cellWidth,self.cellHeght)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("platWar_blueCellBg.png", CCRect(393, 0, 2, 152),function () end)
		backSprie:setContentSize(CCSizeMake(self.cellWidth-10,self.cellHeght))
		backSprie:setPosition(ccp(self.cellWidth/2,self.cellHeght/2))
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		cell:addChild(backSprie,1)

		local showList=platWarVoApi:getRareList()
		local shopVo=showList[idx+1]
		local id=shopVo.id
		local num=shopVo.num or 0

		local rareItems=platWarVoApi:getShopRareItems()
		local cfg=rareItems[id]
		local rewardTb=FormatItem(cfg.reward)
		local price=cfg.price
		local maxNum=cfg.buynum

		local nameStrTb={}
		for k,v in pairs(rewardTb) do
			table.insert(nameStrTb,v.name.." x"..FormatNumber(v.num))
		end
		local nameLb=GetTTFLabel(table.concat(nameStrTb, ", "),25)
		nameLb:setAnchorPoint(ccp(0,0.5))
		nameLb:setColor(G_ColorGreen)
		nameLb:setPosition(ccp(30,(self.cellHeght/2+50+self.cellHeght)/2))
		backSprie:addChild(nameLb)

		local limitLb=GetTTFLabel("("..num.."/"..maxNum..")",25)
		limitLb:setAnchorPoint(ccp(0,0.5))
		limitLb:setPosition(ccp(nameLb:getPositionX()+nameLb:getContentSize().width+5,(self.cellHeght/2+50+self.cellHeght)/2))
		backSprie:addChild(limitLb)

		local award=rewardTb[1]
		local iconSize=100
		local icon=G_getItemIcon(award,iconSize,false,self.layerNum)
		if icon then
			icon:setAnchorPoint(ccp(0,0.5))
			icon:setPosition(ccp(nameLb:getPositionX(),self.cellHeght/2-10))
			backSprie:addChild(icon)
		end

		local descLb=GetTTFLabelWrap(getlocal(rewardTb[1].desc),22,CCSizeMake(G_VisibleSizeWidth-335,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		descLb:setAnchorPoint(ccp(0,1))
		descLb:setPosition(ccp(icon:getPositionX()+100+10,self.cellHeght/2-15))
		backSprie:addChild(descLb)

		local function onClick()
			if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
		            do
		                return
		            end
		        else
		            base.setWaitTime=G_getCurDeviceMillTime()
		        end
				local showList=platWarVoApi:getRareList()
				local shopVo=showList[idx+1]
				local id=shopVo.id
				local num=shopVo.num or 0
				if(num>=maxNum)then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_buy_num_full"),30)
					do return end
				end
				if(platWarVoApi:getPoint()<price)then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_point_not_enough"),30)
					do return end
				end
				self:buyItem(shopVo)
			end
		end
		local buyItem = GetButtonItem("eliteShip_goldBtn.png","eliteShip_goldBtnDown.png","eliteShip_goldBtnDown.png",onClick,nil,getlocal("code_gift"),G_getLS(22, 16))
		buyItem:setPosition(self.cellWidth-100,self.cellHeght/3)
		
		local buyBtn = CCMenu:createWithItem(buyItem)
		buyBtn:setPosition(0,0)
		buyBtn:setTouchPriority(-(self.layerNum-1)*20-3)
		backSprie:addChild(buyBtn)

		local propSp = G_getItemIcon(platWarVoApi:getShopProp(), 50, false, self.layerNum + 1)
		propSp:setAnchorPoint(ccp(1, 0))
		propSp:setPosition(buyItem:getContentSize().width/2-5,buyItem:getContentSize().height+10)
		buyItem:addChild(propSp)

		local priceLb=GetTTFLabel(price,G_t5)
		priceLb:setPosition(propSp:getPositionX()+25+5,propSp:getPositionY()+20)
		if(platWarVoApi:getPoint()<price)then
			priceLb:setColor(G_ColorRed)
			buyItem:setEnabled(false)
		end
		buyItem:addChild(priceLb)

		if(num>=maxNum)then
			buyItem:setEnabled(false)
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

function platWarDialogSubTab32:buyItem(shopVo)
	local id=shopVo.id
	local num=shopVo.num
	local rareItems=platWarVoApi:getShopRareItems()
	local cfg=rareItems[id]
	local rewardTb=FormatItem(cfg.reward)
	local price=cfg.price
	local maxNum=cfg.buynum

	if (num<maxNum) and (platWarVoApi:getPoint()>=price) then
		local function callback()
			local recordPoint = self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
			if self.parent and self.parent.doUserHandler then
				self.parent:doUserHandler()
			end
		end
		platWarVoApi:buyItem(2,id,callback)
	end
end

function platWarDialogSubTab32:doUserHandler()

end

function platWarDialogSubTab32:tick()
	if self and self.maskSp and self.descLb then
		local status=platWarVoApi:getShopShowStatus()
		if status<=0 then
			self.maskSp:setPosition(ccp(0,10))
			self.descLb:setString(getlocal("world_war_shop_open_1"))
		else
			if status==2 then
				self.maskSp:setPosition(ccp(10000,0))
			else
				self.maskSp:setPosition(ccp(0,10))
				self.descLb:setString(getlocal("platWar_shop_desc2"))
			end
		end
	end
end

function platWarDialogSubTab32:refresh()

end

function platWarDialogSubTab32:dispose()
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.cellHeght=nil
	self.hSpace=nil
	self.maskSp=nil
	self.descLb=nil
end






