serverWarTeamDialogSubTab32={}

function serverWarTeamDialogSubTab32:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.parent=nil

	self.cellHeght=158
	self.hSpace=20
	self.maskSp=nil
	self.descLb=nil

	self.priceTb=nil
	
    return nc
end

function serverWarTeamDialogSubTab32:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.parent=parent
	self:initDesc()
	self:initTableView()
    return self.bgLayer
end

function serverWarTeamDialogSubTab32:initDesc()
	local str=getlocal("serverwar_shop_desc2")
	local descLb=GetTTFLabelWrap(str,22,CCSizeMake(G_VisibleSizeWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	descLb:setAnchorPoint(ccp(0,0.5))
	descLb:setPosition(ccp(30,G_VisibleSizeHeight-225-self.hSpace-20))
	descLb:setColor(G_weakWarningColor)
	self.bgLayer:addChild(descLb)

	local function showInfo()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		local tabStr={"\n",getlocal("serverwarteam_shop_tip_3"),"\n",getlocal("serverwarteam_shop_tip_2"),"\n",getlocal("serverwarteam_shop_tip_1"),"\n"}
		local tabColor={nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil}
		PlayEffect(audioCfg.mouseClick)
		local td=smallDialog:new()
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
		sceneGame:addChild(dialog,self.layerNum+1)
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
	local infoBtn = CCMenu:createWithItem(infoItem);
	infoBtn:setPosition(ccp(G_VisibleSizeWidth-80,G_VisibleSizeHeight-210-self.hSpace-15))
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(infoBtn)	

	local function tmpFunc()
    end
    self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
    self.maskSp:setOpacity(255)
    local size=CCSizeMake(G_VisibleSizeWidth-0,self.bgLayer:getContentSize().height-270-self.hSpace-0)
    self.maskSp:setContentSize(size)
    self.maskSp:setAnchorPoint(ccp(0,0))
    self.maskSp:setPosition(ccp(0,0))
    self.maskSp:setIsSallow(true)
    self.maskSp:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.maskSp,3)

	self.descLb=GetTTFLabelWrap(getlocal("serverwarteam_shop_can_buy_treasure"),30,CCSizeMake(self.maskSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	self.descLb:setAnchorPoint(ccp(0.5,0.5))
	self.descLb:setPosition(getCenterPoint(self.maskSp))
	self.descLb:setColor(G_ColorRed)
	self.maskSp:addChild(self.descLb,1)

	local buyStatus=serverWarTeamVoApi:getBuyStatus()
	if buyStatus==1 then
		self.maskSp:setPosition(ccp(10000,0))
	else
		self.maskSp:setPosition(ccp(0,0))
	end
end

function serverWarTeamDialogSubTab32:initTableView()
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,self.bgLayer:getContentSize().height-270-self.hSpace),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(0,0))
	self.tv:setMaxDisToBottomOrTop(120)
	self.bgLayer:addChild(self.tv)
end

function serverWarTeamDialogSubTab32:eventHandler(handler,fn,idx,cel)
	local strSize2 = 20
	if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =25
    end
	if fn=="numberOfCellsInTableView" then
		local rareList=serverWarTeamVoApi:getRareList()
		local num=SizeOfTable(rareList)
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize = CCSizeMake(G_SW,self.cellHeght)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_shopBg.png",CCRect(20,20,10,10),function () end)
		backSprie:setContentSize(CCSizeMake(620,154))
		backSprie:setPosition(ccp((G_SW)/2,self.cellHeght/2))
		backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

		local showList=serverWarTeamVoApi:getRareList()
		local shopVo=showList[idx+1]
		local id=shopVo.id
		local num=shopVo.num or 0

		local rareItems=serverWarTeamVoApi:getShopRareItems()
		local cfg=rareItems[id]
		local rewardTb=FormatItem(cfg.reward)
		local price=cfg.price
		local maxNum=cfg.buynum
		local warTechID=cfg.warTech -- 需要解锁的天梯科技点

		local nameStrTb={}
		for k,v in pairs(rewardTb) do
			table.insert(nameStrTb,v.name.." x"..FormatNumber(v.num))
		end
		local nameLb=GetTTFLabel(table.concat(nameStrTb, ", "),22)
		nameLb:setAnchorPoint(ccp(0,0.5))
		-- nameLb:setColor(G_ColorGreen)
		nameLb:setPosition(ccp(10,(self.cellHeght/2+50+self.cellHeght)/2 - 10))
		backSprie:addChild(nameLb)

		local limitLb=GetTTFLabel("("..num.."/"..maxNum..")",22)
		limitLb:setAnchorPoint(ccp(0,0.5))
		limitLb:setPosition(ccp(10+nameLb:getContentSize().width+5,(self.cellHeght/2+50+self.cellHeght)/2 - 10))
		backSprie:addChild(limitLb)

		local award=rewardTb[1]
		local iconSize=100
		local icon=G_getItemIcon(award,iconSize,false,self.layerNum)
		if icon then
			icon:setAnchorPoint(ccp(0,0.5))
			icon:setPosition(ccp(10,self.cellHeght/2-20))
			backSprie:addChild(icon)
		end
		icon:setScale(0.8)

		local descLb=GetTTFLabelWrap(getlocal(rewardTb[1].desc),22,CCSizeMake(G_VisibleSizeWidth-335,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		descLb:setAnchorPoint(ccp(0,0.5))
		descLb:setPosition(ccp(100,self.cellHeght/2-20))
		backSprie:addChild(descLb)

		local priceDescLb=GetTTFLabel(getlocal("serverwar_point"),22)
		priceDescLb:setPosition(ccp(G_VisibleSizeWidth-160,self.cellHeght/2+50))
		backSprie:addChild(priceDescLb)

		local priceLb=GetTTFLabel(price,22)
		priceLb:setPosition(ccp(priceDescLb:getPositionX() + G_getW(priceDescLb),self.cellHeght/2+50))
		if(serverWarTeamVoApi:getPoint()<price)then
			priceLb:setColor(G_ColorRed)
		else
			priceLb:setColor(G_ColorYellowPro)
		end
		backSprie:addChild(priceLb)
		if self.priceTb==nil then
			self.priceTb={}
		end
		self.priceTb[idx+1]=priceLb

		local function onClick(tag,object)
			if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
		            do
		                return
		            end
		        else
		            base.setWaitTime=G_getCurDeviceMillTime()
		        end
				-- 天梯科技处理
				if warTechID then
					local canBuy = warTechVoApi:checkCanBuy(warTechID)
					if canBuy == false then
						do return end
					end
				end

				local showList=serverWarTeamVoApi:getRareList()
				local shopVo=showList[idx+1]
				local id=shopVo.id
				local num=shopVo.num or 0
				if(num>=maxNum)then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_buy_num_full"),30)
					do return end
				end
				if(serverWarTeamVoApi:getPoint()<price)then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_point_not_enough"),30)
					do return end
				end
				-- if(tag)then
					self:buyItem(shopVo)
				-- end
			end
		end
		local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,nil,getlocal("code_gift"),25)
		buyItem:setTag(idx+1)
		buyItem:setScale(1)
		if(num>=maxNum)then
			buyItem:setEnabled(false)
		end
		local buyBtn = CCMenu:createWithItem(buyItem)
		buyBtn:setPosition(ccp(G_VisibleSizeWidth-125,self.cellHeght/2-20))
		buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:addChild(buyBtn)

		cell:addChild(backSprie,1)
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	end
end

function serverWarTeamDialogSubTab32:buyItem(shopVo)
	local id=shopVo.id
	local num=shopVo.num
	local rareItems=serverWarTeamVoApi:getShopRareItems()
	local cfg=rareItems[id]
	local rewardTb=FormatItem(cfg.reward)
	local price=cfg.price
	local maxNum=cfg.buynum

	if (num<maxNum) and (serverWarTeamVoApi:getPoint()>=price) then
		local function callback()
			-- local function onGetData(data)
			-- 	self:initWithData(data)
				local recordPoint = self.tv:getRecordPoint()
				self.tv:reloadData()
				self.tv:recoverToRecordPoint(recordPoint)
				if self.parent and self.parent.doUserHandler then
					self.parent:doUserHandler()
				end
			-- end
			-- allianceShopVoApi:getAShopData(onGetData)
		end
		serverWarTeamVoApi:buyItem(2,id,callback)
	end
end

function serverWarTeamDialogSubTab32:doUserHandler()

end

function serverWarTeamDialogSubTab32:tick()
	if self and self.maskSp then
		local buyStatus=serverWarTeamVoApi:getBuyStatus()
		if buyStatus==1 then
			self.maskSp:setPosition(ccp(10000,0))
		else
			self.maskSp:setPosition(ccp(0,0))
		end
	end

	if self and self.priceTb then
		for k,v in pairs(self.priceTb) do
			if v then
				local lb=tolua.cast(v,"CCLabelTTF")
				if lb then
					local price=tonumber(lb:getString())
					if price and serverWarTeamVoApi:getPoint()<price then
						lb:setColor(G_ColorRed)
					else
						lb:setColor(G_ColorYellowPro)
					end
				end
			end
		end
	end
end

function serverWarTeamDialogSubTab32:refresh()

end

function serverWarTeamDialogSubTab32:dispose()
	self.priceTb=nil
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.cellHeght=nil
	self.hSpace=nil
	self.maskSp=nil
	self.descLb=nil
end






