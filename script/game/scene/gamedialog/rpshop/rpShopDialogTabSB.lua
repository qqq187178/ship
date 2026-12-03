rpShopDialogTabSB={}
function rpShopDialogTabSB:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.data=nil
	self.limitTb={}
	self.buyItemTb={}
	self.buyLbTb={}
	self.cellHeght=180
	self.tagOffset=518
	self.countdown=nil
	self.choseSizeType=0
	return nc
end

function rpShopDialogTabSB:init(layerNum,parent)
	local function callback()
		self:initWithData(rpShopVoApi:getSbItemList())
		self:initTableView()
	end
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	rpShopVoApi:refresh(callback)
	return self.bgLayer
end

function rpShopDialogTabSB:initWithData(data)
	self.data={}
	self.limitTb={}
	self.buyItemTb={}
	self.buyLbTb={}
	if(data==nil)then
		return
	end
	local length=#data
	for i=1,length do
		local vo=data[i]
		local cellData={}
		cellData.id=vo.id
		cellData.rewardTb=FormatItem(vo.cfg.reward)
		cellData.rank=vo.cfg.rank
		cellData.price=vo.cfg.price
		cellData.maxTime=vo.cfg.buynum
		cellData.curTime=vo.buyNum
		table.insert(self.data,cellData)
	end
end

function rpShopDialogTabSB:initTableView()
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 60,G_VisibleSizeHeight - 510),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(30,100))
	self.tv:setMaxDisToBottomOrTop(120)
	self.bgLayer:addChild(self.tv)
end

function rpShopDialogTabSB:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return #self.data
	elseif fn=="tableCellSizeForIndex" then
        self.addNameH=0
		if G_getCurChoseLanguage() == "in" or G_getCurChoseLanguage() =="en" or G_getCurChoseLanguage() =="thai" or G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="fr" or G_getCurChoseLanguage() =="nl" then
			self.choseSizeType=1
           self.cellHeght = 390
           self.addNameH=-30
        elseif G_getCurChoseLanguage() == "ru" then
          self.cellHeght = 400
          self.choseSizeType=1
        elseif G_getCurChoseLanguage() =="ko" then
        	self.choseSizeType=0
        	self.cellHeght = 250
        end 
		local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",CCRect(20,20,10,10),function () end)
		backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-65,self.cellHeght))
		backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
		backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

		local cellData=self.data[idx+1]
		local nameStrTb={}
		for k,v in pairs(cellData.rewardTb) do
			table.insert(nameStrTb,v.name.." x"..FormatNumber(v.num))
		end
		local nameLb=GetTTFLabel(table.concat(nameStrTb, ", "),25)
		nameLb:setAnchorPoint(ccp(0,0.5))
		nameLb:setColor(G_ColorYellowPro)
		nameLb:setPosition(ccp(10,(self.cellHeght/2+50+self.cellHeght)/2))
		backSprie:addChild(nameLb)

		local limitLb=GetTTFLabel("("..cellData.curTime.."/"..cellData.maxTime..")",25)
		limitLb:setAnchorPoint(ccp(0,0.5))
		limitLb:setPosition(ccp(10+nameLb:getContentSize().width+5,(self.cellHeght/2+50+self.cellHeght)/2))
		backSprie:addChild(limitLb)
		self.limitTb[cellData.id]=limitLb

		local award=cellData.rewardTb[1]
		local icon
		local iconSize=100
		icon = G_getItemIcon(award,iconSize)
		if(icon)then
			icon:setAnchorPoint(ccp(0,0.5))
			icon:setPosition(ccp(10,self.cellHeght/2-10))
			backSprie:addChild(icon)
		end

		local descHeight =40
		if self.choseSizeType ~= 0 then
			if idx == #self.data -1 then
				print("yayayayyaay",idx,#self.data)
				descHeight =80
			end
		end
		local descLb=GetTTFLabelWrap(getlocal(cellData.rewardTb[1].desc),22,CCSizeMake(G_VisibleSizeWidth-335,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		descLb:setAnchorPoint(ccp(0,1))
		descLb:setPosition(ccp(130,self.cellHeght/2+descHeight))
		backSprie:addChild(descLb)

		local canBuyLb=GetTTFLabel(getlocal("activity_vipRight_can_buy",{rpShopVoApi:getPersonalMaxBuy(cellData.id) - rpShopVoApi:getPersonalBuy(cellData.id)}),25)
		canBuyLb:setPosition(ccp(G_VisibleSizeWidth-canBuyLb:getContentSize().width - 20,self.cellHeght*3/4 + 20-self.addNameH))
		backSprie:addChild(canBuyLb)
		self.buyLbTb[cellData.id]=canBuyLb

		local priceIcon=CCSprite:createWithSpriteFrameName("rpCoin.png")
		priceIcon:setPosition(ccp(G_VisibleSizeWidth - 175,self.cellHeght/2 + 10))
		priceIcon:setScale(50/priceIcon:getContentSize().width)
		backSprie:addChild(priceIcon)

		local priceLb=GetTTFLabel(FormatNumber(cellData.price),25)
		priceLb:setPosition(ccp(G_VisibleSizeWidth - 115,self.cellHeght/2 + 10))
		if(playerVoApi:getRpCoin()<cellData.price)then
			priceLb:setColor(G_ColorRed)
		else
			-- priceLb:setColor(G_ColorYellowPro)
		end
		backSprie:addChild(priceLb)

		local function onClick(tag,object)
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if(playerVoApi:getRpCoin()<cellData.price)then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage14005"),30)
					do return end
				end
				if(tag)then
					self:buyItem(tag-self.tagOffset)
				end
			end
		end
		local btnStr
		if(cellData.curTime>=cellData.maxTime)then
			btnStr=getlocal("soldOut")
		else
			btnStr=getlocal("code_gift")
		end
		local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,nil,btnStr,25)
		buyItem:setTag(self.tagOffset+idx+1)
		buyItem:setScale(0.8)
		if(cellData.curTime>=cellData.maxTime or rpShopVoApi:getPersonalBuy(cellData.id)>=rpShopVoApi:getPersonalMaxBuy(cellData.id))then
			buyItem:setEnabled(false)
		end
		self.buyItemTb[cellData.id]=buyItem
		local buyBtn = CCMenu:createWithItem(buyItem)
		buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,self.cellHeght/4))
		buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:addChild(buyBtn)

		local selfRank=playerVoApi:getRank()
		if(selfRank<cellData.rank)then
			local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
			mask:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght))
			mask:setOpacity(170)
			mask:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
			mask:setTouchPriority(-(self.layerNum-1)*20-3)
			cell:addChild(mask,2)
			local unlockIcon=CCSprite:createWithSpriteFrameName(playerVoApi:getRankIconName(cellData.rank))
			unlockIcon:setPosition(ccp(120,self.cellHeght/2))
			cell:addChild(unlockIcon,3)
			local unlockDesc=GetTTFLabelWrap(getlocal("rpshop_rankLimit",{getlocal("military_rank_"..cellData.rank)}),28,CCSizeMake(G_VisibleSizeWidth-260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			unlockDesc:setColor(G_ColorRed)
			unlockDesc:setPosition(ccp((G_VisibleSizeWidth-60)/2+40,self.cellHeght/2))
			cell:addChild(unlockDesc,3)
			-- local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),function ()end)
			-- titleBg:setContentSize(CCSizeMake(titleBg:getContentSize().width,unlockDesc:getContentSize().height+10))
			-- titleBg:setScaleX((G_VisibleSizeWidth-60)/titleBg:getContentSize().width)
			-- titleBg:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
			-- cell:addChild(titleBg,2)
		end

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

function rpShopDialogTabSB:refresh(itemVo)
	if(itemVo)then
		if(itemVo.type=="i")then
			for k,v in pairs(self.data) do
				if(v.id==itemVo.id)then
					v.curTime=itemVo.buyNum
					self.limitTb[v.id]:setString("("..v.curTime.."/"..v.maxTime..")")
					if(v.curTime>=v.maxTime)then
						local buyItem=self.buyItemTb[v.id]
						local lb=tolua.cast(buyItem:getChildByTag(518),"CCLabelTTF")
						lb:setString(getlocal("soldOut"))
						buyItem:setEnabled(false)
					end
					break
				end
			end
		end
	else
		self:initWithData(rpShopVoApi:getSbItemList())
		if self.tv then
			local recordPoint=self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
		end
	end
end

function rpShopDialogTabSB:buyItem(index)
	local cellData=self.data[index]
	if(cellData.curTime<cellData.maxTime and rpShopVoApi:getPersonalBuy(cellData.id)<rpShopVoApi:getPersonalMaxBuy(cellData.id))then
		local function callback()
			local canBuyLb=tolua.cast(self.buyLbTb[cellData.id],"CCLabelTTF")
			canBuyLb:setString(getlocal("activity_vipRight_can_buy",{rpShopVoApi:getPersonalMaxBuy(cellData.id) - rpShopVoApi:getPersonalBuy(cellData.id)}))
			self.parent.rpOwnLb:setString(tostring(FormatNumber(playerVoApi:getRpCoin())))
			self:refresh()
		end
		rpShopVoApi:buyItem(cellData.id,callback)
	end
end

function rpShopDialogTabSB:dispose()
	self.data=nil
	self.limitTb=nil
	self.buyItemTb=nil
	self.buyLbTb=nil
end