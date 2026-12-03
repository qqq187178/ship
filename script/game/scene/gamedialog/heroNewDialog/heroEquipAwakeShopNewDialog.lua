heroEquipAwakeShopNewDialog = commonDialog:new()

function heroEquipAwakeShopNewDialog:new(closeCallback)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.normalHeight=150
    -- if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
    --     self.normalHeight=220
    -- end
    self.closeCallback=closeCallback
    return nc
end

function heroEquipAwakeShopNewDialog:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))

end

function heroEquipAwakeShopNewDialog:initTableView()
	self.pShopItems=heroEquipAwakeShopCfg.pShopItems
	local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-100-300),nil)
 	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(5,100))
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroEquipAwakeShopNewDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return SizeOfTable(self.pShopItems) or 0
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,self.normalHeight + 5)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local cellWidth=self.bgLayer:getContentSize().width-20
        local cellHeight=120

	    local rect = CCRect(0, 0, 50, 50)
        local capInSet = CCRect(285, 100, 10, 5)
        local function cellClick(hd,fn,idx)
        end
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg.png",capInSet,cellClick)
	    backSprie:setContentSize(CCSizeMake(cellWidth-10, self.normalHeight))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0.5,0))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
	    backSprie:setPosition(ccp((self.bgLayer:getContentSize().width-20)/2,5))
        cell:addChild(backSprie,1)
        backSprie:setOpacity(0)

        local descLbSp1 =CCSprite:createWithSpriteFrameName("hero_new_equip_lab_shop_list_bg.png");
	    descLbSp1:setAnchorPoint(ccp(0,0))
	    -- descLbSp1:setPosition(ccp(self.bgLayer:getContentSize().width/2,guidSp1:getPositionY()+20))
	    cell:addChild(descLbSp1)

        local tId = "i" .. idx+1
        local reward = self.pShopItems[tId].reward
        local price = self.pShopItems[tId].price

        local item = FormatItem(reward)


        local propIcon=""
        local namestr=""
        local descStr=""
        local propSp=""
        local hid=""

        namestr=item[1].name
        descStr=getlocal(item[1].desc)
        -- propSp=CCSprite:createWithSpriteFrameName(item[1].pic)
        propSp=G_getItemIcon(item[1],100,nil,self.layerNum+1)
        propSp:setAnchorPoint(ccp(0,0.5))
        propSp:setPosition(ccp(10,backSprie:getContentSize().height/2))
        backSprie:addChild(propSp,1)

        local needWidh = 0
        local lbSortHeight = 50
        local neddHeight = 0
        if G_getCurChoseLanguage() =="ar" then
          needWidh = 0
        elseif G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw" then
        	needWidh =180
          lbSortHeight =80
          neddHeight =80
        end
        local lbName=GetTTFLabelWrap(namestr,20,CCSizeMake(26*12+needWidh,neddHeight),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        lbName:setPosition(150,backSprie:getContentSize().height-40)
        lbName:setAnchorPoint(ccp(0,1));
        backSprie:addChild(lbName,2)
        lbName:setColor(G_ColorYellowPro)
        
           
     --    local lbSize=22
	    -- if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
	    --     lbSize=18
	    -- end
        local labelSize = CCSize(270, 60);
        local lbDescription=GetTTFLabelWrap(descStr,18,labelSize, kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        lbDescription:setPosition(150,backSprie:getContentSize().height-70)
        lbDescription:setAnchorPoint(ccp(0,1));
        backSprie:addChild(lbDescription,2)

        -- local scale = 40/80
		local bgSp =LuaCCScale9Sprite:createWithSpriteFrameName("heroEquip_scoreBg.png",CCRect(20, 20, 1, 1),function () do return end end)
		bgSp:setContentSize(CCSizeMake(80, 40))
		bgSp:setAnchorPoint(ccp(1,0.5));
		bgSp:setIsSallow(false)
		bgSp:setTouchPriority(-(self.layerNum-1)*20-1)
		bgSp:setPosition(backSprie:getContentSize().width-35, backSprie:getContentSize().height/4*3-30)
		-- bgSp:setScaleY(scale)
		backSprie:addChild(bgSp)
		bgSp:setOpacity(0)

		local pointSp = CCSprite:createWithSpriteFrameName("icon_awaken_fragment.png")
		pointSp:setScale(0.7)
		pointSp:setAnchorPoint(ccp(0,0.5))
		pointSp:setPosition(ccp(-65+20,bgSp:getContentSize().height/2+20))
		bgSp:addChild(pointSp,6)

		local num = price
		local numLb = GetTTFLabel(num,20)
		numLb:setAnchorPoint(ccp(0.5,0.5))
		numLb:setPosition(ccp(bgSp:getContentSize().width/2,bgSp:getContentSize().height/2+20))
		-- numLb:setScaleY(1/scale)
		bgSp:addChild(numLb)
		numLb:setColor(G_ColorYellowPro)


        local function exchange()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			    if G_checkClickEnable()==false then
			        do
			            return
			        end
			    else
			        base.setWaitTime=G_getCurDeviceMillTime()
			    end

			    if self.num<price then
			    	smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage1996"),nil,self.layerNum+1)
			    	return
			    end
				local function buycallback()
	                local function callback(fn,data)
	                    local ret,sData=base:checkServerData(data)
	                    if ret==true then

	                        -- bagVoApi:addBag(item[1].id,item[1].num)
	                        -- bagVoApi:useItemNumId(self.id,self.num)

	                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionBuySuccess",{namestr}),30)

	                        self.num = bagVoApi:getItemNumId(self.id)
	                        self:refresh()
	                    end
	                end
	                socketHelper:awakeShopBuy(tId,callback)
		        end

				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buycallback,getlocal("dialog_title_prompt"),getlocal("equip_shopBuy",{num  .. self.name,namestr}),nil,self.layerNum+1)
			end
        end
        local exchangeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",exchange,nil,getlocal("code_gift"),25)
        local exchangeBtn=CCMenu:createWithItem(exchangeItem)
        exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        exchangeItem:setAnchorPoint(ccp(1,0))
        exchangeItem:setScale(0.8)
        exchangeBtn:setPosition(ccp(backSprie:getContentSize().width-20,10))
        backSprie:addChild(exchangeBtn,1)

		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

function heroEquipAwakeShopNewDialog:doUserHandler()
	local backSprie1=LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(65, 25, 1, 1),function () do return end end)
	backSprie1:setContentSize(CCSizeMake(600,200))
	backSprie1:setAnchorPoint(ccp(0.5,1))
	backSprie1:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-95)
	self.bgLayer:addChild(backSprie1)
	backSprie1:setOpacity(0)

	local topBg =CCSprite:createWithSpriteFrameName("hero_new_equip_lab_up_bg.png");
    topBg:setAnchorPoint(ccp(0.5,0))
    topBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-275))
    self.bgLayer:addChild(topBg)
    topBg:setScaleY(200/topBg:getContentSize().height)

	local propKey = heroEquipAwakeShopCfg.buyitem
	local name,pic,desc=getItem(propKey,"p")
	local id = tonumber(propKey) or tonumber(RemoveFirstChar(propKey))
	local num = bagVoApi:getItemNumId(id)
	self.name=name
	self.num = num
	self.id = id

	local girl = CCSprite:createWithSpriteFrameName("hero_new_equip_lab_shop_icon.png")
	girl:setAnchorPoint(ccp(0,0))
	girl:setPosition(ccp(40,G_VisibleSizeHeight-289))
	self.bgLayer:addChild(girl,6)

	local textBg = CCSprite:createWithSpriteFrameName("hero_new_equip_lab_shop_text_bg.png")
	textBg:setAnchorPoint(ccp(0,1))
	textBg:setPosition(ccp(230,G_VisibleSizeHeight-87))
	self.bgLayer:addChild(textBg)	
	textBg:setScaleY(0.85)
   
	-- local iconSp = CCSprite:createWithSpriteFrameName(pic)
	-- iconSp:setScale(130/iconSp:getContentSize().width)
	-- iconSp:setAnchorPoint(ccp(0,0.5))
	-- iconSp:setPosition(ccp(35,backSprie1:getContentSize().height/2+30))
	-- backSprie1:addChild(iconSp,2)

	local pointSp = CCSprite:createWithSpriteFrameName("icon_awaken_fragment.png")
	pointSp:setScale(0.7)
	pointSp:setAnchorPoint(ccp(0.5,0.5))
	pointSp:setPosition(ccp(G_VisibleSizeWidth-105,G_VisibleSizeHeight-263+10))
	self.bgLayer:addChild(pointSp,6)

	-- -- local scale = 40/80
	-- local bgSp =LuaCCScale9Sprite:createWithSpriteFrameName("heroEquip_scoreBg.png",CCRect(20, 20, 1, 1),function () do return end end)
	-- bgSp:setContentSize(CCSizeMake(100, 40))
	-- bgSp:setAnchorPoint(ccp(0.5,0));
	-- bgSp:setIsSallow(false)
	-- bgSp:setTouchPriority(-(self.layerNum-1)*20-2)
	-- bgSp:setPosition(100, 40)
	-- -- bgSp:setScaleY(scale)
	-- backSprie1:addChild(bgSp)

	local num = num
	local numLb = GetTTFLabel(num,20)
    numLb:setAnchorPoint(ccp(0,0.5))
    numLb:setPosition(ccp(560,G_VisibleSizeHeight-263+10))
    -- numLb:setScaleY(1/scale)
    self.bgLayer:addChild(numLb)
    numLb:setColor(G_ColorYellowPro)
    self.numLb=numLb

 --    local nameLb = GetTTFLabelWrap(name,30,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	-- backSprie1:addChild(nameLb)
	-- nameLb:setAnchorPoint(ccp(0,0.5))
	-- nameLb:setPosition(200, backSprie1:getContentSize().height/4*3)
	-- nameLb:setColor(G_ColorYellowPro)

	local upLb = getlocal(desc)
	local desTv, desLabel = G_LabelTableView(CCSizeMake(310, 100),upLb,20,kCCTextAlignmentLeft)
    desTv:setPosition(ccp(290,G_VisibleSizeHeight-210))
    desTv:setAnchorPoint(ccp(0,1))
	desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	desTv:setMaxDisToBottomOrTop(130)
    self.bgLayer:addChild(desTv)

 
    local function callback4()
        self:close()
    end
    local btnItem4=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",callback4,nil,getlocal("fight_close"),25)
    btnItem4:setAnchorPoint(ccp(0.5,0.5))
    btnItem4:setScale(0.9)
    local btnMenu4=CCMenu:createWithItem(btnItem4);
    btnMenu4:setTouchPriority(-(self.layerNum-1)*20-3);
    btnMenu4:setPosition(ccp(564,55))
    self.bgLayer:addChild(btnMenu4)
end

function heroEquipAwakeShopNewDialog:refresh()
	self.numLb:setString(self.num)
end

function heroEquipAwakeShopNewDialog:tick()
end

function heroEquipAwakeShopNewDialog:dispose()
	if self and self.closeCallback then
		self.closeCallback()
	end
	self.numLb=nil
	self.refreshTimeLb=nil
	self.name=nil
	self.num=nil
end